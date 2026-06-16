# Psychological-safety ABM — RMET × Agreeableness × Voice-vs-Face

En enkel agentbaserad modell (ABM) som testar idén att grupper med **hög
Reading-the-Mind-in-the-Eyes-förmåga (RMET) men modest agreeableness** blir mer
kollektivt intelligenta — även när **psychological safety** är låg — och att
**situationens allvar (severity)** förskjuter avvägningen mellan *voice* och
*keep face* mot voice.

Forskningsläget bakom modellen sammanfattas i [`LITTERATUR.md`](LITTERATUR.md).
Kortversion: delmekanismerna är väletablerade var för sig (RMET→kollektiv
intelligens; agreeableness dämpar voice; safety→voice; severity→voice), men
kombinationen i en ABM verkar inte ha gjorts tidigare.

## Kör

```bash
pip install numpy matplotlib pandas
python3 abm.py            # kör alla experiment, sparar figures/results.png
python3 abm.py --demo     # snabb sanity-check av fyra arketyp-grupper
```

> Obs: byggd i Python eftersom R inte fanns i utvecklingsmiljön. Modellkärnan är
> ren numpy och lätt att porta till R vid behov.

## Modellen i korthet

Varje **agent** har två drag: `rmet` (theory of mind) och `agree` (agreeableness).
Gruppen verkar i en **kontext** med `psychological safety` och `severity`.

Per uppgift finns en konventionell **ankare** (a = 0, det "trygga" att säga) och en
**sanning** T som ligger på avstånd `truth_distance` från ankaren. Varje agent får
en brusig privat signal `s = T + brus`. De som ser sanningen måste alltså
**dissentera** från konventionen för att bidra — och det är ansiktshotande.

1. **Voice-beslut** (logistisk): sannolikheten att rösta fram sin signal ökar med
   safety och severity, minskar med agreeableness (mest när allvaret är lågt) och
   med ansiktskostnaden för dissens när det är otryggt. RMET gör voice taktfullare
   (sänker ansiktskostnaden).
2. **Integration**: gruppens skattning rör sig från ankaren mot de framröstade
   signalerna i proportion till en *integrationskapacitet* som växer med medel-RMET
   och **degraderas av relationskonflikt vid mycket låg agreeableness**.
3. **Kollektiv intelligens** = accuracy `exp(-fel²/2τ²)`, snittat över uppgifter.

Detta ger ett **inverterat U** i agreeableness: för hög ⇒ ingen dissens röstas
fram; för låg ⇒ konflikt förstör integrationen; **modest** är optimalt.

## Resultat (figures/results.png)

![resultat](figures/results.png)

1. **Heatmap** (låg safety, måttligt allvar): CI är högst i hörnet **hög RMET +
   modest/låg agreeableness**.
2. **CI vs psychological safety**: arketypen *hög RMET / modest agree* ligger högst
   och relativt platt — den är **kollektivt intelligent även vid låg safety**.
   *Hög RMET / hög agree* är mer beroende av att safety är hög.
3. **CI vs severity** (låg safety): allvaret lyfter alla grupper — severity kan
   **kompensera för låg psychological safety** (särskilt för hög-RMET-grupper).
4. **Inverterat U**: vid hög RMET och låg safety toppar CI vid **modest
   agreeableness (≈ 0.27)**.

Exempel (CI ∈ [0,1], från `python3 abm.py`):

| Arketyp | CI @ safety=0.2 | CI @ safety=0.9 |
|---|---|---|
| Hög RMET / modest agree | **0.72** | 0.90 |
| Hög RMET / hög agree | 0.62 | 0.89 |
| Låg RMET / modest agree | 0.46 | 0.62 |
| Låg RMET / hög agree | 0.42 | 0.62 |

## Anpassa

Alla antaganden ligger i dataklassen `Params` (koefficienter för voice-beslutet,
informationsstruktur, integrations- och konfliktparametrar). Ändra dem och kör om
för att utforska känslighet. Modellen är medvetet *enkel och genomskinlig* — tänkt
som en startpunkt att bygga vidare på (t.ex. dynamisk safety som uppdateras av
gruppens reaktioner, heterogena ankaren, eller turtagning à la Woolley 2010).
