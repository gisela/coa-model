# COA-modellen – interaktiv demonstration

En beräkningsmodell av kreativitet i COA-generering: separerad vs. integrerad
planeringsprocess ("what" och "how" i ledningsmetoder). Byggd i R/Shiny,
designad för att köras helt i webbläsaren via shinylive/webR – ingen server
behövs.

## Köra lokalt (RStudio)

Öppna `app/app.R` och tryck **Run App**. Kräver paketen `shiny`, `ggplot2`,
`dplyr`, `tidyr`.

## Deploya gratis på GitHub Pages (shinylive)

1. Skapa ett GitHub-repo (t.ex. `coa-model`) och lägg in den här mappen.
2. I R, från repots rot:

   ```r
   install.packages("shinylive")
   shinylive::export("app", "docs")
   ```

3. Committa och pusha allt (inklusive `docs/`).
4. På GitHub: **Settings → Pages → Source: Deploy from a branch →
   Branch: main, mapp: /docs → Save.**
5. Efter någon minut ligger appen på
   `https://<användarnamn>.github.io/coa-model/`.

Förbehåll: första sidladdningen tar 10–20 sekunder (webR laddas ner i
besökarens webbläsare). Paketen ovan finns alla för webR.

Testa lokalt innan push med:

```r
httpuv::runStaticServer("docs")
```

## Alternativ: shinyapps.io

Klassisk gratisdeploy direkt från RStudio (5 appar, 25 aktiva timmar/månad):

```r
install.packages("rsconnect")
# konfigurera konto enligt shinyapps.io:s instruktioner, sedan:
rsconnect::deployApp("app")
```

## Teckenkodning (å/ä/ö)

Alla filer är UTF-8. Om RStudio visar trasiga tecken: **File → Reopen with
Encoding → UTF-8**, och sätt UTF-8 som standard under
**Tools → Global Options → Code → Saving → Default text encoding**.
