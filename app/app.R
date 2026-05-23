# app.R — arbeidsmarkedstiltak-app
#
# Minimal Shinylive-starter. Leser hovedgruppe-aggregater for begge målgrupper
# og viser én bar chart per målgruppe. Bygges ut iterativt med flere tabs.
#
# Kjør lokalt: shiny::runApp("app")
# Bygg Shinylive (fra repo-rot): quarto render

library(shiny)
library(ggplot2)

data_dir <- file.path("..", "data", "clean", "parsed")
if (!dir.exists(data_dir)) data_dir <- file.path("data", "clean", "parsed")

arbeidssokere <- read.csv(
  file.path(data_dir, "2026-05-11_arbeidssokere_hovedgruppe_mars2026.csv"),
  stringsAsFactors = FALSE
)

ui <- fluidPage(
  titlePanel("Arbeidsmarkedstiltak — mars 2026"),
  tags$p(
    "Statistikk over deltakelse i NAVs arbeidsmarkedstiltak.",
    tags$br(),
    tags$small("Kilde: NAV TILT. Oppdateres månedlig.")
  ),
  tabsetPanel(
    id = "tabs",
    tabPanel(
      "Oversikt",
      br(),
      selectInput(
        "maalgruppe",
        "Målgruppe:",
        choices = c("Ordinære arbeidssøkere" = "Arbeidssøkere"),
        selected = "Arbeidssøkere"
      ),
      plotOutput("hovedgruppe_plot", height = "400px"),
      br(),
      tableOutput("hovedgruppe_table")
    ),
    tabPanel("Tiltakstype", br(), p("Drill-down kommer.")),
    tabPanel("Sammenlign", br(), p("Sammenligning kommer."))
  ),
  hr(),
  tags$footer(
    tags$small(
      "Data: ", tags$a(href = "https://www.nav.no", "NAV TILT"),
      " · Effektestimater: von Simson (2023) · ",
      tags$a(href = "https://github.com/eal024/arbeidsmarkedstiltak-app", "Kildekode")
    )
  )
)

server <- function(input, output, session) {
  filtered <- reactive({
    arbeidssokere[arbeidssokere$malgruppe == input$maalgruppe, ]
  })

  output$hovedgruppe_plot <- renderPlot({
    df <- filtered()
    df <- df[order(-df$antall), ]
    df$hovedgruppe <- factor(df$hovedgruppe, levels = rev(df$hovedgruppe))
    ggplot(df, aes(x = hovedgruppe, y = antall)) +
      geom_col(fill = "#1a6b4a") +
      geom_text(aes(label = format(antall, big.mark = " ")),
                hjust = -0.1, size = 4) +
      coord_flip() +
      scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
      labs(x = NULL, y = "Antall deltakere", title = NULL) +
      theme_minimal(base_size = 14) +
      theme(
        panel.grid.major.y = element_blank(),
        panel.grid.minor = element_blank(),
        plot.background = element_rect(fill = "#fdfdfd", colour = NA)
      )
  })

  output$hovedgruppe_table <- renderTable({
    df <- filtered()
    df <- df[order(-df$antall), c("hovedgruppe", "antall")]
    names(df) <- c("Hovedgruppe", "Antall")
    df
  })
}

shinyApp(ui = ui, server = server)
