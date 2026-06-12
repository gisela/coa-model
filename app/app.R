# ==============================================================================
# COA-MODELLEN -- interaktiv demonstration (Shiny)
# Kreativitet i COA-generering: separerad vs. integrerad planeringsprocess
#
# Deploy gratis pa GitHub Pages via shinylive:
#   install.packages("shinylive")
#   shinylive::export("app/", "docs/")
#   -> pusha, sla pa Pages for /docs i repo-installningarna
# ==============================================================================

library(shiny)
library(ggplot2)
library(dplyr)

# ------------------------------------------------------------------------------
# MODELLKÄRNAN (identisk med coa_modell.Rmd)
# ------------------------------------------------------------------------------

default_params <- function() {
  list(
    delta_shift   = 2.0,
    sigma_E_low   = 0.6,
    sigma_E_high  = 2.2,
    w_tolerance   = 1.0,
    T_low_pressure  = 20,
    T_high_pressure = 8,
    T_what          = 6,
    c_coa           = 2,
    sigma_narrow  = 0.5,
    sigma_broad   = 2.0,
    phi_fixation  = 0.4,
    sd_pred_S     = 1.0,
    sd_pred_I     = 2.0,
    theta_base    = 1.5,
    beta_general  = 0.6,
    variety_ref   = 2.0,
    m_base        = 0.5,
    m_coverage    = 0.4,
    cover_margin  = 0.5
  )
}

match_score <- function(position, demand, w) {
  exp(-((position - demand)^2) / (2 * w^2))
}

generate_coas <- function(condition, T_budget, p) {
  if (condition == "integrated") {
    n_coa <- 1
    coas  <- rnorm(1, mean = 0, sd = p$sigma_narrow)
    time_used <- p$c_coa
  } else {
    time_left <- T_budget - p$T_what
    n_coa     <- max(1, floor(time_left / p$c_coa))
    coas      <- numeric(n_coa)
    coas[1] <- rnorm(1, mean = 0, sd = p$sigma_broad)
    if (n_coa > 1) {
      for (k in 2:n_coa) {
        mu_k <- p$phi_fixation * coas[1]
        sd_k <- p$sigma_broad * (1 - p$phi_fixation)
        coas[k] <- rnorm(1, mean = mu_k, sd = sd_k)
      }
    }
    time_used <- p$T_what + n_coa * p$c_coa
  }
  list(coas = coas, n_coa = n_coa, time_used = time_used)
}

select_coa <- function(coas, d_center, sd_pred) {
  prediction <- rnorm(1, mean = d_center, sd = sd_pred)
  coas[which.min(abs(coas - prediction))]
}

run_participant <- function(condition, pressure, complexity, alpha, p,
                            adapt_general = TRUE, adapt_specific = TRUE) {

  T_budget <- if (pressure == "high") p$T_high_pressure else p$T_low_pressure
  sigma_E  <- if (complexity == "high") p$sigma_E_high else p$sigma_E_low
  d_center <- alpha * p$delta_shift

  gen  <- generate_coas(condition, T_budget, p)
  coas <- gen$coas

  fluency     <- gen$n_coa
  variety     <- if (gen$n_coa > 1) sd(coas) else 0
  originality <- mean(abs(coas))

  sd_pred <- if (condition == "separated") p$sd_pred_S else p$sd_pred_I
  chosen  <- select_coa(coas, d_center, sd_pred)

  realized1 <- rnorm(1, mean = d_center, sd = sigma_E)
  perf1     <- match_score(chosen, realized1, p$w_tolerance)

  realized2 <- rnorm(1, mean = d_center, sd = sigma_E)

  theta <- p$theta_base
  if (adapt_general) {
    flex_state <- min(variety / p$variety_ref, 1)
    theta <- p$theta_base * (1 - p$beta_general * flex_state)
  }
  replanned <- abs(chosen - realized2) > theta

  covered <- (realized2 >= min(coas) - p$cover_margin) &&
             (realized2 <= max(coas) + p$cover_margin)
  move_frac <- p$m_base + if (adapt_specific && covered) p$m_coverage else 0

  position_final <- if (replanned) chosen + move_frac * (realized2 - chosen) else chosen
  perf2 <- match_score(position_final, realized2, p$w_tolerance)

  data.frame(condition, pressure, complexity, alpha,
             fluency, variety, originality,
             planning_time = gen$time_used,
             perf1, perf2,
             performance = (perf1 + perf2) / 2,
             replanned, covered)
}

run_design <- function(n_per_cell, alpha, p, adapt_general, adapt_specific) {
  design <- expand.grid(
    condition  = c("separated", "integrated"),
    pressure   = c("low", "high"),
    complexity = c("low", "high"),
    rep        = seq_len(n_per_cell),
    stringsAsFactors = FALSE
  )
  out <- vector("list", nrow(design))
  for (i in seq_len(nrow(design))) {
    out[[i]] <- run_participant(design$condition[i], design$pressure[i],
                                design$complexity[i], alpha, p,
                                adapt_general, adapt_specific)
  }
  do.call(rbind, out)
}

# ------------------------------------------------------------------------------
# UI
# ------------------------------------------------------------------------------

ui <- fluidPage(
  tags$head(tags$style(HTML("
    body { max-width: 1000px; margin: auto; font-size: 15px; }
    h1 { font-size: 26px; margin-top: 24px; }
    h2 { font-size: 20px; margin-top: 32px; border-bottom: 1px solid #ddd;
         padding-bottom: 4px; }
    .lead { font-size: 16px; color: #333; }
    .panel-box { background: #f7f7f9; border-radius: 8px; padding: 16px 20px;
                 margin-bottom: 12px; }
    .lesson { background: #eef4fa; border-left: 4px solid steelblue;
              padding: 10px 14px; margin: 10px 0; border-radius: 0 6px 6px 0; }
    table.param { border-collapse: collapse; width: 100%; }
    table.param th, table.param td { border: 1px solid #ddd; padding: 6px 10px;
                                     text-align: left; }
    table.param th { background: #f0f0f0; }
  "))),

  titlePanel("Lönar det sig att skilja \u201dwhat\u201d från \u201dhow\u201d?"),

  p(class = "lead",
    "En beräkningsmodell av kreativitet i COA-generering. Två planeringslogiker
     möter samma osäkra miljö: en ", strong("integrerad"), " (igenkänning ger
     snabbt en lösning nära det konventionella \u2013 RPD-logik) och en ",
    strong("separerad"), " (en målbildsfas köper bredare sökning och bättre
     prediktion, men kostar tid). Dra i reglagen och se när respektive logik
     vinner \u2013 och varför."),

  # ---------------- DEMONSTRATION ----------------
  fluidRow(
    column(4,
      div(class = "panel-box",
        h4("Miljön"),
        sliderInput("alpha", "Motståndare (\u03b1): 0 = brand, 1 = fiende som
                     exploaterar förutsägbarhet", 0, 1, 0, step = 0.1),
        h4("Planeringsprocessen"),
        sliderInput("phi", "Designfixering (\u03c6): hur hårt senare idéer
                     fastnar vid den första", 0, 0.9, 0.4, step = 0.05),
        sliderInput("T_what", "Målbildsfasens kostnad (tidsenheter)",
                    2, 12, 6, step = 1),
        h4("Anpassning vid kravdrift"),
        checkboxInput("gen_flex", "Generell flexibilitet (sökandet i sig
                       sänker tröskeln att överge planen)", TRUE),
        checkboxInput("spec_cov", "Specifik täckning (utforskad terräng är
                       billig att flytta in i)", TRUE),
        sliderInput("n_cell", "Simulerade deltagare per cell",
                    100, 800, 300, step = 100)
      )
    ),
    column(8,
      plotOutput("plot_positions", height = "260px"),
      plotOutput("plot_crossover", height = "300px")
    )
  ),

  fluidRow(
    column(6, plotOutput("plot_decomp", height = "280px")),
    column(6, plotOutput("plot_creativity", height = "280px"))
  ),

  # ---------------- FÖRKLARING ----------------
  h2("Så fungerar modellen"),
  p("Lösningsrymden är en tallinje. Position 0 är den konventionella lösningen
     \u2013 det folk oftast och först gör (\u201dalla bilar till branden\u201d).
     Det är beteendefördelningens modus, inte nödvändigtvis optimum. Scenariots
     faktiska krav dras ur en separat kravfördelning: dess bredd är miljöns
     komplexitet, och \u03b1 förskjuter dess centrum bort från konventionen
     \u2013 en motståndare förbereder sig just där den förutsägbara planen
     slår. En plan vinner i proportion till hur nära den prickar kravet
     (fuzzy matchning), inte genom att överträffa en svårighetströskel. Det är
     vad som gör att det kan löna sig att vara annorlunda \u2013 utan den
     mekanismen kan kreativitet inte spela roll i någon modell."),
  p("Den integrerade agenten känner igen situationen och producerar en lösning
     nära konventionen, snabbt (Klein; Thunholm). Den separerade agenten betalar
     en fast tidskostnad för målbildsfasen, som köper två saker: bredare
     sampling i lösningsrymden (abstrakt mål = vidgad acceptansregion; Ward)
     och bättre prediktion av var kravet landar (\u2248 situationsmedvetenhet).
     Resten av tiden genererar den COAs, där designfixering drar senare idéer
     mot den första. Kreativitetsmåtten beräknas i stället för expertbedöms:
     fluency = antal COAs, variety = portföljens spridning, originalitet =
     avstånd från konventionen \u2013 CAT-logikens relativa bedömning,
     formaliserad."),
  p("Exekveringen är tvåstegad: kravet realiseras, och driftar sedan mitt i
     scenariot (\u201dden andra branden\u201d). Då kan agenten anpassa sig via
     två separata kanaler: en ", em("generell"), " (att ha sökt brett inducerar
     ett tillstånd av kognitiv flexibilitet \u2013 man inser att rymden är stor
     och släpper en fallerande plan tidigare, oavsett var driften landar) och
     en ", em("specifik"), " (landar driften i terräng man redan utforskat är
     omställningen billig \u2013 man har redan tänkt den tanken). Kanalerna kan
     stängas av var för sig i reglagen ovan, vilket är modellens
     Eisenhower-test: plans are nothing, planning is everything \u2013
     kvantifierat."),

  h2("Vad simuleringen lär oss (som intuitionen inte ger gratis)"),
  div(class = "lesson", strong("1. Gränsvillkoret."), " I en förutsägbar och
      likgiltig miljö med gott om tid är separation exakt värdelös \u2013 lika
      prestation, högre tidskostnad. Separationens värde är villkorat, inte
      generellt. Det preciserar när doktrinens rekommendation bör gälla."),
  div(class = "lesson", strong("2. Värdet sitter i anpassningen."), " Större
      delen av separationens fördel uppstår efter kravdriften (fas 2), inte i
      den först valda planens kvalitet. Planeringens produkt är beredskap minst
      lika mycket som plan."),
  div(class = "lesson", strong("3. Variety är en mediator."), " Inom det
      separerade villkoret predicerar portföljens spridning prestationen efter
      drift, kontrollerat för den valda planens kvalitet. Testbar hypotes för
      experimentet: replaneringskvalitet ~ COA-variety."),
  div(class = "lesson", strong("4. Motståndaren gör halva jobbet."), " Vid
      \u03b1 = 0 (brand) är konventionen ofta rationell; när \u03b1 ökar
      straffas den brant medan breda portföljer står emot. Hur mycket av
      argumentet för separation som vilar på adversarialitet \u2013 det
      mikrovärldar utan tänkande motståndare inte kan visa \u2013 blir en
      kvantitativ fråga."),

  h2("Parametrarna och vad de påstår"),
  HTML("<table class='param'>
    <tr><th>Parameter</th><th>Teoretiskt påstående</th><th>Koppling till experimentet</th></tr>
    <tr><td>\u03c3<sub>broad</sub> vs \u03c3<sub>narrow</sub></td>
        <td>Abstraktion vidgar sökningen (Ward; Welling)</td>
        <td>Manipulationen S vs I</td></tr>
    <tr><td>\u03c6 (fixering)</td>
        <td>Designfixering: idéer fastnar vid första idén</td>
        <td>Hur olika är COAs inom deltagare? (jfr Andersson m.fl. 2020)</td></tr>
    <tr><td>T<sub>what</sub>, c<sub>coa</sub></td>
        <td>Faserna kostar tid</td>
        <td>X- och Y-minuterna i designen</td></tr>
    <tr><td>sd<sub>pred</sub></td>
        <td>Målbildsfasen köper prediktion av kravet</td>
        <td>SA-måttet: målbildens likhet med faktiskt slutläge</td></tr>
    <tr><td>w (tolerans)</td>
        <td>Pricka kravet (fuzzy), inte överträffa en tröskel</td>
        <td>Process gains-måttet</td></tr>
    <tr><td>\u03c3<sub>E</sub></td>
        <td>Miljöns komplexitet = kravets oförutsägbarhet</td>
        <td>Komplexitetsmanipulationen (H/L)</td></tr>
    <tr><td>\u03b1</td>
        <td>Motståndare exploaterar förutsägbarhet</td>
        <td>Finns ej i C3Fire \u2013 modellens brygga till det militära</td></tr>
    <tr><td>\u03b2<sub>general</sub></td>
        <td>Tillståndsinducerad kognitiv flexibilitet av sökande</td>
        <td>Replaneringsbeteende under exekvering</td></tr>
    <tr><td>m<sub>coverage</sub></td>
        <td>Utforskad terräng är billig att flytta in i</td>
        <td>Replaneringskvalitet ~ portföljens spann</td></tr>
  </table>"),

  p(style = "margin-top: 24px; color: #666;",
    "Modell och kod: Bäcklander, Spak & Andersson (in prep). Byggd i R/Shiny;
     körs helt i webbläsaren via shinylive/webR. Parametervärden är teoretiskt
     motiverade utgångspunkter, inte kalibrerade skattningar \u2013 dra i dem.")
)

# ------------------------------------------------------------------------------
# SERVER
# ------------------------------------------------------------------------------

server <- function(input, output, session) {

  params <- reactive({
    p <- default_params()
    p$phi_fixation <- input$phi
    p$T_what       <- input$T_what
    p
  })

  sim <- reactive({
    set.seed(2026)
    run_design(n_per_cell = input$n_cell, alpha = input$alpha, p = params(),
               adapt_general = input$gen_flex, adapt_specific = input$spec_cov)
  })

  output$plot_positions <- renderPlot({
    set.seed(7)
    p <- params()
    portfolios <- bind_rows(
      lapply(1:300, function(i)
        data.frame(condition = "separated",
                   position = generate_coas("separated", p$T_low_pressure, p)$coas)),
      lapply(1:300, function(i)
        data.frame(condition = "integrated",
                   position = generate_coas("integrated", p$T_low_pressure, p)$coas))
    )
    d_center <- input$alpha * p$delta_shift
    demand <- bind_rows(
      data.frame(x = seq(-7, 7, 0.05)) |>
        mutate(d = dnorm(x, d_center, p$sigma_E_low),  vilken = "krav, låg komplexitet"),
      data.frame(x = seq(-7, 7, 0.05)) |>
        mutate(d = dnorm(x, d_center, p$sigma_E_high), vilken = "krav, hög komplexitet")
    )
    ggplot() +
      geom_density(data = portfolios,
                   aes(x = position, fill = condition), alpha = 0.45, colour = NA) +
      geom_line(data = demand, aes(x = x, y = d, linetype = vilken), linewidth = 0.8) +
      geom_vline(xintercept = 0, linetype = "dotted") +
      labs(x = "Position i lösningsrymden (0 = konventionell lösning)", y = NULL,
           fill = NULL, linetype = NULL,
           title = "Var planerna landar \u2013 och var kraven gör det") +
      theme_minimal(base_size = 13) +
      theme(legend.position = "bottom", axis.text.y = element_blank())
  })

  output$plot_crossover <- renderPlot({
    sim() |>
      group_by(condition, pressure, complexity) |>
      summarise(performance = mean(performance), .groups = "drop") |>
      mutate(pressure = factor(pressure, c("low", "high"),
                               c("låg tidspress", "hög tidspress")),
             complexity = factor(complexity, c("low", "high"),
                                 c("låg komplexitet", "hög komplexitet"))) |>
      ggplot(aes(pressure, performance, colour = condition, group = condition)) +
      geom_point(size = 3) + geom_line(linewidth = 1) +
      facet_wrap(~ complexity) +
      labs(x = NULL, y = "Prestation (matchning, 0\u20131)", colour = NULL,
           title = "När lönar sig separation?") +
      theme_minimal(base_size = 13) + theme(legend.position = "bottom")
  })

  output$plot_decomp <- renderPlot({
    p <- params()
    set.seed(11)
    combos <- list(c(FALSE, FALSE), c(TRUE, FALSE), c(FALSE, TRUE), c(TRUE, TRUE))
    decomp <- bind_rows(lapply(combos, function(m) {
      r <- run_design(n_per_cell = max(200, input$n_cell %/% 2),
                      alpha = input$alpha, p = p,
                      adapt_general = m[1], adapt_specific = m[2])
      r |>
        filter(condition == "separated", pressure == "low", complexity == "high") |>
        summarise(perf2 = mean(perf2)) |>
        mutate(label = case_when(
          !m[1] & !m[2] ~ "ingen",
          m[1] & !m[2]  ~ "generell",
          !m[1] & m[2]  ~ "specifik",
          TRUE          ~ "båda"))
    })) |>
      mutate(label = factor(label, c("ingen", "generell", "specifik", "båda")))
    ggplot(decomp, aes(label, perf2)) +
      geom_col(fill = "steelblue") +
      geom_text(aes(label = round(perf2, 2)), vjust = -0.4, size = 4) +
      labs(x = "Aktiva anpassningskanaler",
           y = "Prestation efter kravdrift",
           title = "Eisenhower-testet: planen vs. processen",
           subtitle = "Separerad, låg press, hög komplexitet") +
      theme_minimal(base_size = 13)
  })

  output$plot_creativity <- renderPlot({
    sim() |>
      filter(pressure == "low") |>
      group_by(condition) |>
      summarise(Fluency = mean(fluency), Variety = mean(variety),
                Originalitet = mean(originality), .groups = "drop") |>
      tidyr::pivot_longer(-condition, names_to = "mått", values_to = "värde") |>
      ggplot(aes(mått, värde, fill = condition)) +
      geom_col(position = "dodge") +
      labs(x = NULL, y = "Medelvärde", fill = NULL,
           title = "Kreativitetsmåtten (låg tidspress)",
           subtitle = "Beräknade, inte expertbedömda") +
      theme_minimal(base_size = 13) + theme(legend.position = "bottom")
  })
}

shinyApp(ui, server)
