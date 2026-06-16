# Forskningslage: RMET, agreeableness, psychological safety och voice

> Kort litteraturgenomgang kopplad till idén:
> *"Personer med god Reading the Mind in the Eyes-formaga men bara modest
> agreeableness skapar mer kollektivt intelligenta grupper aven nar
> psychological safety ar ganska lag. Situationens allvar inskarper vikten av
> voice relativt att keep face."*

## Sammanfattande svar: har detta beforskats förut?

**Delmekanismerna ar val beforskade var for sig, men den specifika kombinationen
– och i synnerhet som agentbaserad modell – verkar inte finnas publicerad.**

| Delpastaaende i idén | Forskningsstod | Status |
|---|---|---|
| RMET / theory of mind → kollektiv intelligens | Starkt (Woolley 2010; Engel 2014) | Etablerat |
| Hog agreeableness daempar *voice* (men gynnar samarbete) | Starkt (LePine & Van Dyne 2001) | Etablerat |
| "Modest" snarare an hog/lag agreeableness ar optimalt i grupp | Indirekt/blandat (Bradley 2013; Bai 2024; Lee 2020) | Plausibelt, ej direkt testat |
| Psychological safety → voice | Mycket starkt (Edmondson 1999; Frazier 2017) | Etablerat |
| Severity/allvar (perceived impact) → voice, overrider face | Kvalitativt + SEM (Schwappach 2014; Lee 2023) | Stod finns |
| **Allt ovan i EN ABM av kollektiv intelligens** | Narmast: Lim 2022 (agreeableness × uncertainty) | **Lucka – ej gjort** |

Den narmaste foregangaren ar en ABM som visar att agreeablenessens effekt pa
teamprestation *modereras av uppgiftens osakerhet* – men den inkluderar varken
RMET, psychological safety eller voice-vs-face. Din idé fyller alltsa en reell
lucka.

---

## 1. RMET / theory of mind → kollektiv intelligens

Woolley m.fl. (2010, *Science*) visade att gruppers prestation over vitt skilda
uppgifter laddar pa **en gemensam faktor – kollektiv intelligens (c)**. Tre saker
predicerade c: jamn fordelning av talartid, andel kvinnor, och framfor allt
medlemmarnas **sociala kanslighet uppmatt med Reading the Mind in the Eyes-testet
(RMET)**.

Engel, Woolley m.fl. (2014) replikerade detta och visade att **RMET predicerar
kollektiv intelligens lika bra online (endast text) som ansikte-mot-ansikte** –
RMET fangar en djupare formaga att "lasa mellan raderna", inte bara att tolka
ansiktsuttryck.
[Reading the Mind in the Eyes or Reading between the Lines?](https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0115212)
(Engel et al., 2014, PLOS ONE).

> **I modellen:** RMET driver gruppens *integrationskapacitet* (`integration_capacity`)
> – formagan att vaga och ta till sig framroustad, avvikande information i stallet
> for att fastna vid den bekvama konventionen.

## 2. Agreeableness: dubbeleggad for voice

LePine & Van Dyne (2001) ar den centrala referensen: agreeableness korrelerar
**positivt med samarbetsbeteende men negativt med voice** (konstruktiv,
forandringsinriktad kommunikation). Hogt tillmotesgaaende personer undviker att
"rocka baaten".
[Voice and cooperative behavior as contrasting forms of contextual performance](https://consensus.app/papers/details/ea7ff2c31f4d58e997dc16a11ed27aae/)
(LePine & Van Dyne, 2001, JAP).

Samtidigt gynnar agreeableness teamprestation via kommunikation och sammanhallning
– men *bara ansikte-mot-ansikte*
([Bradley et al., 2013, Small Group Research](https://consensus.app/papers/details/88837fe9e657570583e4e1a03060d6a1/)).
Och kreativitetsforskning pekar at andra hallet: grupper med **laag agreeableness**
(och hog neuroticism) blev mer kreativa, delvis via mer balanserad talartid
([Bai et al., 2024](https://consensus.app/papers/details/1e2e6b81b7655ca29c5ad6ce2a944fb6/)).
Men *spridning* i agreeableness oekar relationskonflikt och saenker kreativitet
([Lee et al., 2020](https://consensus.app/papers/details/3df2af538e5756d99b1dff6f843b728a/)).

Detta motiverar ett **inverterat U**: for hog agreeableness → ingen dissens roestas
fram; for laag → relationskonflikt forstoer integrationen. **Modest ar optimalt.**

> **I modellen:** `b_agree` daempar voice (mest nar allvaret ar laagt), medan en
> konfliktterm i `integration_capacity` straffar *mycket* laag agreeableness.
> Resultatet ar en topp vid modest agreeableness (panel 4, topp ≈ 0.27).

## 3. Psychological safety → voice

Edmondson (1999) introducerade psychological safety som tron att det ar tryggt att
ta mellanmaenskliga risker; det ar den starkaste enskilda prediktorn for voice/
speaking-up (meta-analys: Frazier et al., 2017). Inom varden ar lankarna
val dokumenterade
([Lee et al., 2021, inclusive leadership → PS → voice](https://consensus.app/papers/details/139adfea06b450d89fad0d3eb1f300ba/);
[O'Donovan et al., 2021](https://consensus.app/papers/details/3ba081b80713523582bad8f77ea6ca18/);
oversikt: [Morrison, 2011](https://consensus.app/papers/details/4a2f77291e985834bd35663ae610ac4c/)).

> **I modellen:** `b_safety` hoejer voice-sannolikheten och daempar ansiktskostnaden.

## 4. Severity / allvar inskarper voice relativt face

Schwappach & Gehring (2014) visade kvalitativt att vaardpersonal vager risknivaan
mot kostnaden att saega ifraan – **risken for patienten "raettfaerdigar" kostnaden
att tala**.
[Trade-offs between voice and silence](https://consensus.app/papers/details/4d3e7b30235f5a20ad7f6247626dc101/).
Lee et al. (2023) fann i en SEM-modell att **perceived impact predicerar voice
*starkare* an psychological safety goer**, medan safety framfoer allt daempar
*silence*.
[Voice, silence, perceived impact, psychological safety, and burnout](https://consensus.app/papers/details/333d615fb96b540bbcbf1ddff470a3f8/).

Detta ger severity en distinkt roll: den kan **kompensera for laag psychological
safety** genom att goera uppgiften viktigare an ansiktsforlusten.

> **I modellen:** `b_severity` hoejer voice direkt, och termen `-b_agree·agree·(1-sev)`
> goer att hoegt allvar *loeser upp* agreeablenessens daempning. Panel 3 visar hur
> severity lyfter CI aeven nar safety ar laag (0.2).

## 5. Narmaste foregaangaren bland ABM:er

Lim et al. (2022, *Collective Intelligence*), **"Kill chaos with kindness"**, ar den
mest narliggande: en agentbaserad modell (+ genetisk algoritm) som visar att
**sambandet mellan teamprestation och agreeableness modereras av uppgiftens
osaekerhet**, validerat mot 3 698 individer i 593 team.
[Kill chaos with kindness](https://consensus.app/papers/details/4241db3ad83d5d0787164a5d5c315e0d/).

Skillnaden mot din idé: Lim et al. modellerar inte RMET/theory of mind, inte
psychological safety, och inte voice-vs-face/severity. Daer finns alltsaa utrymme
foer ett originellt bidrag.

---

## Referenser (urval)

- Woolley, A. W., Chabris, C. F., Pentland, A., Hashmi, N., & Malone, T. W. (2010).
  Evidence for a Collective Intelligence Factor in the Performance of Human Groups.
  *Science, 330*(6004), 686–688.
- Engel, D., Woolley, A. W., Jing, L. X., Chabris, C. F., & Malone, T. W. (2014).
  Reading the Mind in the Eyes or Reading between the Lines? *PLOS ONE, 9*(12), e115212.
- LePine, J. A., & Van Dyne, L. (2001). Voice and cooperative behavior as contrasting
  forms of contextual performance. *Journal of Applied Psychology, 86*(2), 326–336.
- Bradley, B. H., et al. (2013). Team Players and Collective Performance.
  *Small Group Research, 44*(6).
- Bai, Y., et al. (2024). Rise above prejudice against personality...
  *Thinking Skills and Creativity.*
- Lee, S. T. H., et al. (2020). Does diversity in team members' agreeableness benefit
  creative teams? *Journal of Research in Personality.*
- Lim, S. L., et al. (2022). Kill chaos with kindness: Agreeableness improves team
  performance under uncertainty. *Collective Intelligence, 1*(1).
- Edmondson, A. (1999). Psychological Safety and Learning Behavior in Work Teams.
  *Administrative Science Quarterly, 44*(2), 350–383.
- Frazier, M. L., et al. (2017). Psychological Safety: A Meta-Analytic Review.
  *Personnel Psychology, 70*(1).
- Morrison, E. W. (2011). Employee Voice Behavior. *Academy of Management Annals, 5*(1).
- Schwappach, D. L. B., & Gehring, K. (2014). Trade-offs between voice and silence.
  *BMC Health Services Research, 14*, 303.
- Lee, S. E., et al. (2023). Voice, silence, perceived impact, psychological safety,
  and burnout among nurses. *International Journal of Nursing Studies.*
