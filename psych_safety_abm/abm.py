"""
================================================================================
 Psychological-safety ABM:  RMET x Agreeableness x Voice-vs-Face
--------------------------------------------------------------------------------
 En enkel agentbaserad modell (ABM) av kollektiv intelligens i smagrupper.

 Hypotes (anvandarens):
   Personer med god "Reading the Mind in the Eyes" (RMET / theory of mind) men
   bara MODEST agreeableness skapar mer kollektivt intelligenta grupper aven nar
   psychological safety ar ganska lag. Situationens allvar (severity) inskarper
   vikten av VOICE relativt att KEEP FACE.

 Mekanismer (forankrade i litteraturen -- se LITTERATUR.md):
   1. RMET har TVA roller:
        (a) integration: hog-RMET-grupper vager och integrerar andras (avvikande)
            information battre  -> grupp-skattningen ror sig fran den bekvama
            "ankaren" mot sanningen.                       [Woolley 2010; Engel 2014]
        (b) taktfull voice: hog-RMET-individer kan framfora avvikande asikter med
            lagre upplevd ansiktsrisk.
   2. AGREEABLENESS ar dubbeleggad:
        - hog agreeableness -> haller harmoni, undertrycker dissens (voice).
                                                           [LePine & Van Dyne 2001]
        - mycket LAG agreeableness -> relationskonflikt som forstor integrationen.
                                                           [Bradley 2013; Lee 2020]
        => optimum vid MODEST agreeableness (inverterat U).
   3. PSYCHOLOGICAL SAFETY hojer sannolikheten for voice.   [Edmondson; Frazier 2017]
   4. SEVERITY (allvar/stakes) hojer voice genom "perceived impact / felt
      obligation" och far uppgiften att vaga tyngre an ansiktsforlust.
                                                  [Schwappach 2014; Lee 2023]

 Informationsstruktur (en "hidden-profile"-liknande uppsattning):
   - Gruppen har en konventionell ANKARE a = 0 (det "trygga" att saga).
   - SANNINGEN T ligger pa avstand `truth_distance` fran ankaren.
   - Varje agent har en brusig privat signal s_i = T + brus -> de som ser
     sanningen maste DISSENTERA fran ankaren for att bidra. Att rosta fram en
     signal langt fran ankaren ar ansiktshotande (face cost).
   - Tystnad censurerar darfor just de mest informativa (avvikande) signalerna.

 Kor:
     python3 abm.py            # kor alla experiment, sparar figurer i figures/
     python3 abm.py --demo     # snabb sanity-check av en enda grupp

 Beroenden: numpy, matplotlib, pandas
================================================================================
"""

from __future__ import annotations

import argparse
from dataclasses import dataclass, replace

import numpy as np


# ------------------------------------------------------------------------------
# Parametrar
# ------------------------------------------------------------------------------
@dataclass(frozen=True)
class Params:
    # Grupp / uppgifter ------------------------------------------------------
    n_agents: int = 6
    n_tasks: int = 600          # antal beslutsuppgifter per grupp (medelvarde over)

    # Voice-beslutet (logistisk modell, se voice_probability) ----------------
    b0: float = -0.4            # intercept (baslinje-bojelse att tala)
    b_safety: float = 2.2       # psychological safety -> voice
    b_severity: float = 2.6     # severity -> voice (overrider face)
    b_agree: float = 2.8        # agreeableness undertrycker voice (mest nar severity lag)
    b_face: float = 1.9         # ansiktskostnad for att rosta fram dissens nar otryggt
    k_rmet: float = 0.6         # RMET sanker den upplevda ansiktskostnaden (taktfull voice)

    # Informationsstruktur ---------------------------------------------------
    truth_distance: float = 1.5  # hur langt sanningen ligger fran konventionen
    signal_noise: float = 1.0    # brus i individens privata signal

    # Integration (lyssna/vag) -----------------------------------------------
    g_floor: float = 0.10        # minsta integration aven vid noll RMET
    a_star: float = 0.35         # under denna agreeableness borjar relationskonflikt
    conflict_strength: float = 6.0  # hur hart laag agreeableness forstor integration

    # Poangsattning ----------------------------------------------------------
    tau: float = 1.0             # skala for accuracy-karnan (mindre = stramare krav)

    # Spridning av drag inom gruppen -----------------------------------------
    trait_sd: float = 0.10


# ------------------------------------------------------------------------------
# Hjalpfunktioner
# ------------------------------------------------------------------------------
def sigmoid(x: np.ndarray) -> np.ndarray:
    return 1.0 / (1.0 + np.exp(-x))


def draw_traits(rng, mu, n, sd):
    """Dra n individuella drag runt gruppmedelvardet mu, klippt till [0, 1]."""
    return np.clip(rng.normal(mu, sd, size=n), 0.0, 1.0)


def voice_probability(diss, rmet, agree, ps, sev, p: Params):
    """
    Sannolikhet att agenten roster fram sin signal.

    diss : |signal - ankare|  (hur ansiktshotande / avvikande bidraget ar)
    rmet : theory-of-mind-formaga  [0,1]
    agree: agreeableness           [0,1]
    ps   : psychological safety    [0,1]  (grupp-niva)
    sev  : severity / allvar       [0,1]  (situations-niva)
    """
    lin = (
        p.b0
        + p.b_safety * ps
        + p.b_severity * sev
        # agreeableness undertrycker voice -- men allvaret loser delvis upp det:
        - p.b_agree * agree * (1.0 - sev)
        # ansiktskostnaden for dissens biter nar det ar otryggt; RMET mildrar den:
        - p.b_face * diss * (1.0 - ps) * (1.0 - p.k_rmet * rmet)
    )
    return sigmoid(lin)


def integration_capacity(rmet, agree, p: Params):
    """
    Gruppens formaga att integrera framroustad (avvikande) information.
      - vaxer med medel-RMET (battre vag/lyssna)
      - degraderas av relationskonflikt nar medel-agreeableness ar mycket lag
    Returnerar g_eff in (0, 1].
    """
    g = p.g_floor + (1.0 - p.g_floor) * rmet.mean()
    deficit = max(0.0, p.a_star - agree.mean())
    conflict = p.conflict_strength * deficit ** 2
    return g * np.exp(-conflict)


# ------------------------------------------------------------------------------
# Karnsimulering: en grupp over n_tasks uppgifter
# ------------------------------------------------------------------------------
def simulate_group(mu_rmet, mu_agree, ps, sev, p: Params, rng):
    """
    Simulera en grupp (definierad av medel-RMET och medel-agreeableness) i en
    kontext (ps, sev). Returnerar dict med kollektiv intelligens (CI) m.m.
    """
    n = p.n_agents
    rmet = draw_traits(rng, mu_rmet, n, p.trait_sd)
    agree = draw_traits(rng, mu_agree, n, p.trait_sd)

    g_eff = integration_capacity(rmet, agree, p)

    # Sanningens tecken slumpas per uppgift sa att inga riktnings-artefakter uppstar.
    signs = rng.choice([-1.0, 1.0], size=p.n_tasks)
    truth = signs * p.truth_distance                          # (T,)

    # Privata signaler: s_{t,i} = T_t + brus
    noise = rng.normal(0.0, p.signal_noise, size=(p.n_tasks, n))
    signals = truth[:, None] + noise                          # (T, n)

    diss = np.abs(signals)                                    # avvikelse fran ankare a=0
    p_voice = voice_probability(diss, rmet[None, :], agree[None, :], ps, sev, p)
    voiced = rng.random(size=(p.n_tasks, n)) < p_voice        # (T, n) bool

    # Gruppens "raa" skattning = medel av framroustade signaler (annars ankaren 0).
    n_voiced = voiced.sum(axis=1)
    sum_voiced = np.where(voiced, signals, 0.0).sum(axis=1)
    raw = np.where(n_voiced > 0, sum_voiced / np.maximum(n_voiced, 1), 0.0)

    # Integration: skattningen ror sig fran ankaren (0) mot den raa datan.
    est = g_eff * raw
    err = np.abs(est - truth)
    score = np.exp(-(err ** 2) / (2.0 * p.tau ** 2))          # accuracy in (0,1]

    return {
        "ci": float(score.mean()),
        "frac_voiced": float(voiced.mean()),
        "g_eff": float(g_eff),
        "mean_n_voiced": float(n_voiced.mean()),
    }


def ci_grid(mu_rmet_vals, mu_agree_vals, ps, sev, p, seed=0, reps=6):
    """CI som funktion av (mu_rmet, mu_agree) -- medel over `reps` slumpgrupper."""
    out = np.zeros((len(mu_agree_vals), len(mu_rmet_vals)))
    for j, mr in enumerate(mu_rmet_vals):
        for i, ma in enumerate(mu_agree_vals):
            rng = np.random.default_rng(seed + 1000 * i + j)
            out[i, j] = np.mean(
                [simulate_group(mr, ma, ps, sev, p, rng)["ci"] for _ in range(reps)]
            )
    return out


# ------------------------------------------------------------------------------
# Experiment + figurer
# ------------------------------------------------------------------------------
ARCHETYPES = {
    "Hog RMET / modest agree": dict(mu_rmet=0.80, mu_agree=0.40),
    "Hog RMET / hog agree":    dict(mu_rmet=0.80, mu_agree=0.85),
    "Lag RMET / modest agree": dict(mu_rmet=0.30, mu_agree=0.40),
    "Lag RMET / hog agree":    dict(mu_rmet=0.30, mu_agree=0.85),
}


def sweep_over(var_vals, archetypes, fixed, p, seed=0, reps=8):
    """Kor varje arketyp over ett intervall av en kontext-variabel ('ps' el 'sev')."""
    var = "ps" if "ps" not in fixed else "sev"
    res = {name: [] for name in archetypes}
    for name, traits in archetypes.items():
        for v in var_vals:
            ctx = {**fixed, var: v}
            rng = np.random.default_rng(seed + hash(name) % 9973)
            ci = np.mean(
                [simulate_group(traits["mu_rmet"], traits["mu_agree"],
                                ps=ctx["ps"], sev=ctx["sev"], p=p, rng=rng)["ci"]
                 for _ in range(reps)]
            )
            res[name].append(ci)
    return res


def run_experiments(p: Params, outdir: str = "figures"):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    rmet_vals = np.linspace(0.05, 0.95, 25)
    agree_vals = np.linspace(0.05, 0.95, 25)
    ps_vals = np.linspace(0.0, 1.0, 21)
    sev_vals = np.linspace(0.0, 1.0, 21)

    # (1) Heatmap: RMET x Agreeableness vid LAG safety, MATTLIGT allvar -------
    grid = ci_grid(rmet_vals, agree_vals, ps=0.2, sev=0.3, p=p)

    # (2) CI vs psychological safety, per arketyp (mattligt allvar) -----------
    sweep_ps = sweep_over(ps_vals, ARCHETYPES, fixed={"sev": 0.4}, p=p)

    # (3) CI vs severity, per arketyp (LAG safety) ----------------------------
    sweep_sev = sweep_over(sev_vals, ARCHETYPES, fixed={"ps": 0.2}, p=p)

    # (4) Inverterat-U: CI vs agreeableness vid hog RMET, lag safety ----------
    u_ci = [np.mean([simulate_group(0.80, a, ps=0.2, sev=0.3, p=p,
                                     rng=np.random.default_rng(700 + k))["ci"]
                     for k in range(12)]) for a in agree_vals]

    # ---- Plotta i en 2x2-figur --------------------------------------------
    fig, ax = plt.subplots(2, 2, figsize=(13, 11))

    im = ax[0, 0].imshow(grid, origin="lower", aspect="auto", cmap="viridis",
                         extent=[rmet_vals[0], rmet_vals[-1],
                                 agree_vals[0], agree_vals[-1]], vmin=0, vmax=1)
    ax[0, 0].set_title("(1) Kollektiv intelligens\n(lag safety=0.2, mattligt allvar=0.3)")
    ax[0, 0].set_xlabel("Medel-RMET (theory of mind)")
    ax[0, 0].set_ylabel("Medel-agreeableness")
    ax[0, 0].axhline(0.40, color="white", ls="--", lw=1, alpha=0.7)
    ax[0, 0].text(0.5, 0.42, "modest", color="white", fontsize=8)
    fig.colorbar(im, ax=ax[0, 0], label="CI (accuracy)")

    for name, ys in sweep_ps.items():
        ax[0, 1].plot(ps_vals, ys, marker="o", ms=3, label=name)
    ax[0, 1].set_title("(2) CI vs psychological safety\n(mattligt allvar=0.4)")
    ax[0, 1].set_xlabel("Psychological safety")
    ax[0, 1].set_ylabel("CI (accuracy)")
    ax[0, 1].set_ylim(0, 1)
    ax[0, 1].legend(fontsize=8)
    ax[0, 1].grid(alpha=0.3)

    for name, ys in sweep_sev.items():
        ax[1, 0].plot(sev_vals, ys, marker="o", ms=3, label=name)
    ax[1, 0].set_title("(3) CI vs severity / allvar\n(LAG safety=0.2)")
    ax[1, 0].set_xlabel("Severity (situationens allvar)")
    ax[1, 0].set_ylabel("CI (accuracy)")
    ax[1, 0].set_ylim(0, 1)
    ax[1, 0].legend(fontsize=8)
    ax[1, 0].grid(alpha=0.3)

    ax[1, 1].plot(agree_vals, u_ci, marker="o", ms=3, color="crimson")
    peak = agree_vals[int(np.argmax(u_ci))]
    ax[1, 1].axvline(peak, color="gray", ls="--", lw=1)
    ax[1, 1].set_title(f"(4) Inverterat U i agreeableness\n(hog RMET=0.8, lag safety=0.2)  topp≈{peak:.2f}")
    ax[1, 1].set_xlabel("Medel-agreeableness")
    ax[1, 1].set_ylabel("CI (accuracy)")
    ax[1, 1].set_ylim(0, 1)
    ax[1, 1].grid(alpha=0.3)

    fig.suptitle("Psychological-safety ABM:  RMET x Agreeableness x Voice-vs-Face",
                 fontsize=14, y=0.99)
    fig.tight_layout(rect=[0, 0, 1, 0.97])
    path = f"{outdir}/results.png"
    fig.savefig(path, dpi=130)
    print(f"Sparade figur: {path}")

    # ---- Skriv ut en kort sammanfattning ----------------------------------
    print("\n=== Sammanfattning (CI = accuracy in [0,1]) ===")
    print(f"{'Arketyp':28s} {'CI@safety=0.2':>14s} {'CI@safety=0.9':>14s}")
    for name in ARCHETYPES:
        lo = sweep_ps[name][int(np.argmin(np.abs(ps_vals - 0.2)))]
        hi = sweep_ps[name][int(np.argmin(np.abs(ps_vals - 0.9)))]
        print(f"{name:28s} {lo:14.3f} {hi:14.3f}")
    print(f"\nInverterat-U topp (agreeableness) vid hog RMET / lag safety: {peak:.2f}")
    return path


def demo(p: Params):
    rng = np.random.default_rng(1)
    print("Demo -- enstaka grupper (lag safety=0.2, hogt allvar=0.8):")
    for name, t in ARCHETYPES.items():
        r = simulate_group(t["mu_rmet"], t["mu_agree"], ps=0.2, sev=0.8, p=p, rng=rng)
        print(f"  {name:28s} CI={r['ci']:.3f}  voiced={r['frac_voiced']:.2f}  "
              f"g_eff={r['g_eff']:.2f}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description="Psychological-safety ABM")
    ap.add_argument("--demo", action="store_true", help="snabb sanity-check")
    ap.add_argument("--outdir", default="figures")
    args = ap.parse_args()

    params = Params()
    if args.demo:
        demo(params)
    else:
        run_experiments(params, outdir=args.outdir)
