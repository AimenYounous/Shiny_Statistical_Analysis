
# ============================================================
# DATALAB PRO - Application d'analyse statistique avec Shiny
# Importation, exploration, statistiques, visualisation et export
# ============================================================

# 1. Packages ------------------------------------------------

packages <- c("shiny", "readxl", "DT", "ggplot2", "dplyr")

for (p in packages) {
  if (!requireNamespace(p, quietly = TRUE)) {
    install.packages(p)
  }
}

library(shiny)
library(readxl)
library(DT)
library(ggplot2)
<<<<<<< HEAD
library(dplyr)
=======
library(httr2)
source("ai_consultant.R", encoding = "UTF-8")
>>>>>>> e1e67a59ae158d772e847973e275875648eb6222

# 2. Fonctions utilitaires ------------------------------------

calculer_type <- function(x) {
  if (is.numeric(x)) {
    return("Numerique")
  }
  if (inherits(x, "Date")) {
    return("Date")
  }
  return("Categorielle")
}

resumer_variable <- function(x, nom) {
  type <- calculer_type(x)
  
  if (type == "Numerique") {
    return(data.frame(
      Variable = nom,
      Type = type,
      Valeurs = sum(!is.na(x)),
      Manquantes = sum(is.na(x)),
      Moyenne = round(mean(x, na.rm = TRUE), 3),
      Mediane = round(median(x, na.rm = TRUE), 3),
      Minimum = suppressWarnings(min(x, na.rm = TRUE)),
      Maximum = suppressWarnings(max(x, na.rm = TRUE))
    ))
  }
  
  data.frame(
    Variable = nom,
    Type = type,
    Valeurs = sum(!is.na(x)),
    Manquantes = sum(is.na(x)),
    Moyenne = NA,
    Mediane = NA,
    Minimum = NA,
    Maximum = NA
  )
}

# 3. Interface utilisateur ------------------------------------

ui <- fluidPage(
  tags$head(
    tags$title("DataLab Pro"),
    tags$style(HTML("
      body {
        background: #f4f6fa;
        color: #202938;
        font-family: 'Segoe UI', sans-serif;
      }
      .navbar {
        background: #17243a !important;
        border: none;
        border-radius: 0;
      }
      .navbar-default .navbar-brand,
      .navbar-default .navbar-nav > li > a {
        color: white !important;
        font-weight: 600;
      }
      .navbar-default .navbar-nav > .active > a {
        background: #29466d !important;
        color: white !important;
      }
      .main-title {
        font-size: 28px;
        font-weight: 700;
        color: #17243a;
        margin-bottom: 8px;
      }
      .subtitle {
        color: #64748b;
        margin-bottom: 25px;
      }
      .panel {
        border: none;
        border-radius: 12px;
        box-shadow: 0 3px 14px rgba(20,40,70,0.07);
        padding: 12px;
      }
      .stat-card {
        background: white;
        border-radius: 12px;
        padding: 20px;
        margin-bottom: 15px;
        box-shadow: 0 3px 14px rgba(20,40,70,0.07);
        min-height: 110px;
      }
      .stat-number {
        font-size: 27px;
        font-weight: 700;
        color: #2563eb;
      }
      .stat-label {
        color: #64748b;
        font-size: 14px;
      }
      .btn-primary {
        background: #2563eb;
        border: none;
      }
      .section-title {
        font-size: 20px;
        font-weight: 700;
        margin-bottom: 15px;
        color: #17243a;
      }
    "))
  ),
  
  navbarPage(
    title = "DataLab Pro",
    id = "navigation",
    collapsible = TRUE,
    
    # PAGE 1 : ACCUEIL
    tabPanel(
      "Accueil",
      br(),
      div(class = "main-title", "Application d'analyse statistique"),
      div(
        class = "subtitle",
        "Importez vos données, explorez-les et réalisez vos analyses."
      ),
      
      fluidRow(
        column(
          4,
          div(
            class = "stat-card",
            div(class = "stat-number", "01"),
            div(class = "stat-label", "Importer un fichier CSV ou Excel")
          )
        ),
        column(
          4,
          div(
            class = "stat-card",
            div(class = "stat-number", "02"),
            div(class = "stat-label", "Explorer et comprendre les données")
          )
        ),
        column(
          4,
          div(
            class = "stat-card",
            div(class = "stat-number", "03"),
            div(class = "stat-label", "Analyser et visualiser les résultats")
          )
        )
      ),
      
      div(
        class = "panel",
        h3("Bienvenue dans DataLab Pro"),
        p(
          "Cette application permet de travailler avec différents jeux de données ",
          "sans imposer de fichier prédéfini."
        ),
        p("Commencez par importer un fichier dans la page Importation.")
      )
    ),
    
    # PAGE 2 : IMPORTATION
    tabPanel(
      "Importation",
      br(),
      h3(class = "section-title", "Importer vos données"),
      
      fluidRow(
        column(
          6,
          fileInput(
            "fichier",
            "Choisir un fichier CSV ou Excel",
            accept = c(".csv", ".xlsx", ".xls")
          )
        ),
        column(
          6,
          uiOutput("choix_feuille")
        )
      ),
<<<<<<< HEAD
      
      checkboxInput(
        "entetes",
        "La première ligne contient les noms des colonnes",
        TRUE
      ),
      
      radioButtons(
        "separateur",
        "Séparateur CSV",
        choices = c(
          "Virgule" = ",",
          "Point-virgule" = ";",
          "Tabulation" = "\t"
        ),
        selected = ";",
        inline = TRUE
      ),
      
      actionButton(
        "charger",
        "Charger les données",
        class = "btn-primary"
      ),
      
      br(),
      br(),
      uiOutput("etat_import")
    ),
    
    # PAGE 3 : DASHBOARD
    tabPanel(
      "Dashboard",
      br(),
      h3(class = "section-title", "Vue générale"),
      
      fluidRow(
        column(3, div(class = "stat-card",
                      div(class = "stat-label", "Lignes"),
                      div(class = "stat-number", textOutput("nb_lignes")))),
        column(3, div(class = "stat-card",
                      div(class = "stat-label", "Colonnes"),
                      div(class = "stat-number", textOutput("nb_colonnes")))),
        column(3, div(class = "stat-card",
                      div(class = "stat-label", "Valeurs manquantes"),
                      div(class = "stat-number", textOutput("nb_manquantes")))),
        column(3, div(class = "stat-card",
                      div(class = "stat-label", "Mémoire approximative"),
                      div(class = "stat-number", textOutput("taille_donnees")))
        )
      ),
      
      div(class = "panel",
          h4("Aperçu des données"),
          DTOutput("dashboard_table"))
    ),
    
    # PAGE 4 : EXPLORATION
    tabPanel(
      "Exploration",
      br(),
      h3(class = "section-title", "Exploration des données"),
      div(class = "panel",
          h4("Structure du dataset"),
          verbatimTextOutput("structure")),
      br(),
      div(class = "panel",
          h4("Résumé statistique"),
          DTOutput("resume")),
      br(),
      div(class = "panel",
          h4("Données complètes"),
          DTOutput("table_complete"))
    ),
    
    # PAGE 5 : STATISTIQUES
    tabPanel(
      "Statistiques",
      br(),
      h3(class = "section-title", "Analyse statistique"),
      
      selectInput("variable_stats", "Variable numérique", choices = NULL),
      
      fluidRow(
        column(3, div(class = "stat-card",
                      div(class = "stat-label", "Moyenne"),
                      div(class = "stat-number", textOutput("moyenne")))),
        column(3, div(class = "stat-card",
                      div(class = "stat-label", "Médiane"),
                      div(class = "stat-number", textOutput("mediane")))),
        column(3, div(class = "stat-card",
                      div(class = "stat-label", "Écart-type"),
                      div(class = "stat-number", textOutput("ecart_type")))),
        column(3, div(class = "stat-card",
                      div(class = "stat-label", "Variance"),
                      div(class = "stat-number", textOutput("variance")))
        )
      ),
      
      div(class = "panel",
          h4("Distribution statistique"),
          plotOutput("histogramme", height = "350px"))
    ),
    
    # PAGE 6 : VISUALISATIONS
    tabPanel(
      "Visualisations",
      br(),
      h3(class = "section-title", "Créer des graphiques"),
      
      selectInput("variable_graph", "Variable à visualiser", choices = NULL),
      
      radioButtons(
        "type_graph",
        "Type de graphique",
        choices = c(
          "Histogramme" = "hist",
          "Diagramme en barres" = "bar",
          "Boîte à moustaches" = "box"
        ),
        inline = TRUE
      ),
      
      div(class = "panel",
          plotOutput("graphique", height = "450px"))
    ),
    
    # PAGE 7 : RELATIONS
    tabPanel(
      "Relations",
      br(),
      h3(class = "section-title", "Étudier les relations"),
      
      selectInput("var_x", "Variable X", choices = NULL),
      selectInput("var_y", "Variable Y", choices = NULL),
      
      div(class = "panel",
          h4("Nuage de points"),
          plotOutput("relation", height = "420px")),
      div(class = "panel",
          h4("Corrélation de Pearson"),
          verbatimTextOutput("correlation"))
    ),
    
    # PAGE 8 : EXPORTATION
    tabPanel(
      "Exportation",
      br(),
      h3(class = "section-title", "Exporter les résultats"),
      
      div(
        class = "panel",
        p("Téléchargez les données importées au format CSV."),
        downloadButton("export_csv", "Exporter CSV", class = "btn-primary"),
        br(),
        br(),
        p("Téléchargez le résumé statistique."),
        downloadButton("export_resume", "Exporter le résumé", class = "btn-primary")
      )
=======
      plotOutput("regression_plot", height = "380px")
    )
  ),
  
  # ------------------------- 6. CONSULTANT IA -------------------------
  tabPanel(
    "Consultant IA",
    ai_consultant_ui("ai")
  ),
  
  
  # ------------------------- 7. EXPORTATION -------------------------
  tabPanel(
    "Exportation",
    fluidPage(
      h2("Exporter les resultats", class = "page-title"),
      p("Telechargez les donnees actuellement utilisees dans l'application."),
      downloadButton("download_csv", "Telecharger les donnees (CSV)",
                     class = "btn-primary"),
      br(), br(),
      p("Vous pouvez egalement exporter le graphique actuellement affiche."),
      downloadButton("download_plot", "Telecharger le graphique (PNG)",
                     class = "btn-primary")
>>>>>>> e1e67a59ae158d772e847973e275875648eb6222
    )
  )
)

# 4. Serveur ---------------------------------------------------

server <- function(input, output, session) {
  
  # Stockage des données importées
  donnees <- reactiveVal(NULL)
  
  # Lecture des feuilles Excel
  output$choix_feuille <- renderUI({
    req(input$fichier)
    
    extension <- tools::file_ext(input$fichier$name)
    
    if (tolower(extension) %in% c("xlsx", "xls")) {
      feuilles <- tryCatch(
        readxl::excel_sheets(input$fichier$datapath),
        error = function(e) character(0)
      )
      
      if (length(feuilles) > 0) {
        selectInput("feuille", "Feuille Excel", choices = feuilles)
      } else {
        helpText("Impossible de lire les feuilles du fichier.")
      }
    } else {
      helpText("Fichier CSV sélectionné.")
    }
  })
  
  # Chargement du fichier
  observeEvent(input$charger, {
    req(input$fichier)
    
    extension <- tolower(tools::file_ext(input$fichier$name))
    
    resultat <- tryCatch({
      
      if (extension == "csv") {
        read.csv(
          input$fichier$datapath,
          header = input$entetes,
          sep = input$separateur,
          stringsAsFactors = FALSE,
          check.names = FALSE
        )
      } else if (extension %in% c("xlsx", "xls")) {
        readxl::read_excel(
          input$fichier$datapath,
          sheet = input$feuille,
          col_names = input$entetes
        ) |> as.data.frame()
      } else {
        stop("Format non supporté.")
      }
      
    }, error = function(e) {
      showNotification(
        paste("Erreur :", e$message),
        type = "error",
        duration = 8
      )
      NULL
    })
    
<<<<<<< HEAD
    if (!is.null(resultat)) {
      resultat <- as.data.frame(resultat)
      donnees(resultat)
=======
    if (!is.null(loaded)) {
      loaded <- as.data.frame(loaded, check.names = TRUE)
      if (ncol(loaded) == 0) {
        showNotification("Le fichier ne contient aucune colonne.",
                         type = "error")
      } else {
        names(loaded) <- make.unique(names(loaded))
        loaded <- convert_numeric_columns(loaded)
        rv$data <- loaded
        rv$source <- input$file$name
        showNotification("Fichier importe avec succes.",
                         type = "message")
      }
    }
  }, ignoreInit = TRUE)
  
  # Retour aux donnees de demonstration.
  observeEvent(input$reset_demo, {
    rv$data <- make_demo_data()
    rv$source <- "Donnees de demonstration"
    showNotification("Les donnees de demonstration sont rechargees.")
  })
  
  # Reactive : donnees courantes.
  data_current <- reactive({
    req(rv$data)
    as.data.frame(rv$data)
  })
  
  # Colonnes numeriques et qualitatives, recalculees a chaque import.
  numeric_cols <- reactive({
    d <- data_current()
    names(d)[vapply(d, is.numeric, logical(1))]
  })
  
  categorical_cols <- reactive({
    d <- data_current()
    names(d)[vapply(d, function(x) {
      is.character(x) || is.factor(x) || is.logical(x)
    }, logical(1))]
  })
  
  # Module Consultant IA (utilise les donnees courantes de l'application)
  ai_consultant_server("ai", data = data_current, source_name = reactive(rv$source))
  
  # ---------------- DASHBOARD ----------------
  
  output$card_rows <- renderUI({
    d <- data_current()
    div(class = "stat-card",
        div(class = "stat-label", "Nombre de lignes"),
        div(class = "stat-number", format(nrow(d), big.mark = " ")))
  })
  
  output$card_cols <- renderUI({
    d <- data_current()
    div(class = "stat-card",
        div(class = "stat-label", "Nombre de colonnes"),
        div(class = "stat-number", ncol(d)))
  })
  
  output$card_numeric <- renderUI({
    div(class = "stat-card",
        div(class = "stat-label", "Variables numeriques"),
        div(class = "stat-number", length(numeric_cols())))
  })
  
  output$card_missing <- renderUI({
    d <- data_current()
    missing <- sum(is.na(d))
    div(class = "stat-card",
        div(class = "stat-label", "Valeurs manquantes"),
        div(class = "stat-number", format(missing, big.mark = " ")))
  })
  
  output$dashboard_preview <- renderDT({
    datatable(head(data_current(), 8), options = list(
      scrollX = TRUE, pageLength = 5, dom = "tip"
    ), rownames = FALSE)
  })
  
  output$type_plot <- renderPlot({
    d <- data_current()
    types <- vapply(d, function(x) {
      if (is.numeric(x)) "Numerique" else "Qualitative / autre"
    }, character(1))
    counts <- as.data.frame(table(types))
    ggplot(counts, aes(x = types, y = Freq, fill = types)) +
      geom_col(width = 0.6, show.legend = FALSE) +
      geom_text(aes(label = Freq), vjust = -0.4, size = 5) +
      labs(x = NULL, y = "Nombre de colonnes") +
      theme_minimal(base_size = 13)
  })
  
  output$data_source <- renderText({
    paste("Fichier utilise :", rv$source,
          "\nDimensions :", nrow(data_current()), "lignes x",
          ncol(data_current()), "colonnes")
  })
  
  # ---------------- EXPLORATION ----------------
  
  output$data_table <- renderDT({
    datatable(data_current(), filter = "top",
              options = list(pageLength = 10, scrollX = TRUE),
              rownames = FALSE)
  })
  
  output$structure_text <- renderPrint({
    str(data_current())
  })
  
  output$summary_table <- renderDT({
    d <- data_current()
    info <- data.frame(
      Variable = names(d),
      Type = vapply(d, function(x) paste(class(x), collapse = "/"),
                    character(1)),
      Valeurs_manquantes = vapply(d, function(x) sum(is.na(x)), integer(1)),
      Valeurs_distinctes = vapply(d, function(x) length(unique(x[!is.na(x)])),
                                  integer(1)),
      row.names = NULL
    )
    datatable(info, options = list(dom = "tip", pageLength = 10),
              rownames = FALSE)
  })
  
  # ---------------- ANALYSE STATISTIQUE ----------------
  
  output$numeric_select_ui <- renderUI({
    cols <- numeric_cols()
    if (!length(cols)) {
      return(helpText("Aucune variable numerique disponible dans ce fichier."))
    }
    selectInput("stat_var", "Variable numerique", choices = cols,
                selected = cols[1])
  })
  
  output$descriptive_table <- renderDT({
    req(input$stat_var)
    d <- data_current()
    req(input$stat_var %in% names(d))
    x <- safe_numeric(d[[input$stat_var]])
    validate(need(length(x) > 0, "Cette variable ne contient aucune valeur numerique exploitable."))
    
    result <- data.frame(
      Indicateur = c("Nombre de valeurs", "Moyenne", "Mediane",
                     "Ecart-type", "Minimum", "Maximum",
                     "Premier quartile", "Troisieme quartile"),
      Valeur = c(length(x), mean(x), median(x), sd(x),
                 min(x), max(x), unname(quantile(x, 0.25)),
                 unname(quantile(x, 0.75)))
    )
    datatable(result, options = list(dom = "t"), rownames = FALSE)
  })
  
  output$categorical_select_ui <- renderUI({
    cols <- categorical_cols()
    if (!length(cols)) {
      return(helpText("Aucune variable qualitative disponible."))
    }
    selectInput("cat_var", "Variable qualitative", choices = cols,
                selected = cols[1])
  })
  
  output$frequency_table <- renderDT({
    req(input$cat_var)
    d <- data_current()
    req(input$cat_var %in% names(d))
    values <- as.character(d[[input$cat_var]])
    values[is.na(values)] <- "(Manquant)"
    freq <- as.data.frame(sort(table(values), decreasing = TRUE))
    names(freq) <- c("Modalite", "Effectif")
    freq$Pourcentage <- round(100 * freq$Effectif / sum(freq$Effectif), 2)
    datatable(freq, options = list(pageLength = 10), rownames = FALSE)
  })
  
  # ---------------- VISUALISATION ----------------
  
  output$x_select_ui <- renderUI({
    d <- data_current()
    selectInput("x_var", "Variable X", choices = names(d),
                selected = names(d)[1])
  })
  
  output$y_select_ui <- renderUI({
    d <- data_current()
    nums <- numeric_cols()
    choices <- c("Aucune" = "", nums)
    selectInput("y_var", "Variable Y (si necessaire)", choices = choices,
                selected = if (length(nums)) nums[1] else "")
  })
  
  output$main_plot <- renderPlot({
    d <- data_current()
    req(input$x_var)
    validate(need(input$x_var %in% names(d), "Selectionnez une variable X."))
    
    x <- input$x_var
    y <- input$y_var
    type <- input$chart_type
    
    if (type == "hist") {
      validate(need(is.numeric(d[[x]]),
                    "Pour un histogramme, choisissez une variable numerique en X."))
      ggplot(d, aes(x = .data[[x]])) +
        geom_histogram(bins = 30, fill = "#2878bd", color = "white") +
        labs(x = x, y = "Effectif", title = paste("Distribution de", x)) +
        theme_minimal(base_size = 13)
>>>>>>> e1e67a59ae158d772e847973e275875648eb6222
      
      showNotification(
        "Données importées avec succès.",
        type = "message"
      )
    }
  })
  
  # Etat de l'importation
  output$etat_import <- renderUI({
    if (is.null(donnees())) {
      return(tags$p("Aucun dataset chargé.", style = "color:#64748b;"))
    }
    
    tags$div(
      class = "alert alert-success",
      paste(
        "Dataset chargé :",
        nrow(donnees()), "lignes et",
        ncol(donnees()), "colonnes."
      )
    )
  })
  
  # Mise à jour des variables disponibles
  observe({
    df <- donnees()
    req(df)
    
    numeriques <- names(df)[vapply(df, is.numeric, logical(1))]
    toutes <- names(df)
    
    updateSelectInput(
      session, "variable_stats",
      choices = numeriques
    )
    
    updateSelectInput(
      session, "variable_graph",
      choices = toutes
    )
    
    updateSelectInput(
      session, "var_x",
      choices = numeriques
    )
    
    updateSelectInput(
      session, "var_y",
      choices = numeriques
    )
  })
  
  # Dashboard
  output$nb_lignes <- renderText({
    req(donnees())
    nrow(donnees())
  })
  
  output$nb_colonnes <- renderText({
    req(donnees())
    ncol(donnees())
  })
  
  output$nb_manquantes <- renderText({
    req(donnees())
    sum(is.na(donnees()))
  })
  
  output$taille_donnees <- renderText({
    req(donnees())
    paste(round(as.numeric(object.size(donnees())) / 1024, 1), "Ko")
  })
  
  output$dashboard_table <- renderDT({
    req(donnees())
    datatable(
      head(donnees(), 10),
      options = list(scrollX = TRUE, pageLength = 5)
    )
  })
  
  # Exploration
  output$structure <- renderPrint({
    req(donnees())
    str(donnees())
  })
  
  output$resume <- renderDT({
    req(donnees())
    df <- donnees()
    
    resultat <- do.call(
      rbind,
      lapply(names(df), function(nom) {
        resumer_variable(df[[nom]], nom)
      })
    )
    
    datatable(resultat, options = list(scrollX = TRUE))
  })
  
  output$table_complete <- renderDT({
    req(donnees())
    datatable(
      donnees(),
      filter = "top",
      options = list(
        scrollX = TRUE,
        pageLength = 10
      )
    )
  })
  
  # Statistiques descriptives
  variable_numerique <- reactive({
    req(donnees(), input$variable_stats)
    x <- donnees()[[input$variable_stats]]
    req(is.numeric(x))
    x <- x[is.finite(x)]
    req(length(x) > 0)
    x
  })
  
  output$moyenne <- renderText({
    round(mean(variable_numerique()), 3)
  })
  
  output$mediane <- renderText({
    round(median(variable_numerique()), 3)
  })
  
  output$ecart_type <- renderText({
    x <- variable_numerique()
    if (length(x) > 1) {
      round(sd(x), 3)
    } else {
      "N/A"
    }
  })
  
  output$variance <- renderText({
    x <- variable_numerique()
    if (length(x) > 1) {
      round(var(x), 3)
    } else {
      "N/A"
    }
  })
  
  output$histogramme <- renderPlot({
    x <- variable_numerique()
    
    ggplot(data.frame(valeur = x), aes(x = valeur)) +
      geom_histogram(
        bins = 30,
        fill = "#2563eb",
        color = "white"
      ) +
      labs(
        title = paste("Distribution de", input$variable_stats),
        x = input$variable_stats,
        y = "Fréquence"
      ) +
      theme_minimal(base_size = 14)
  })
  
  # Visualisations
  output$graphique <- renderPlot({
    req(donnees(), input$variable_graph)
    
    df <- donnees()
    nom <- input$variable_graph
    x <- df[[nom]]
    
    if (input$type_graph == "hist") {
      validate(need(is.numeric(x), "Choisissez une variable numérique."))
      
      ggplot(df, aes(x = .data[[nom]])) +
        geom_histogram(
          bins = 30,
          fill = "#2563eb",
          color = "white"
        ) +
        labs(x = nom, y = "Fréquence") +
        theme_minimal(base_size = 14)
      
    } else if (input$type_graph == "bar") {
      df$variable_temporaire <- as.character(x)
      
      ggplot(df, aes(x = variable_temporaire)) +
        geom_bar(fill = "#0f766e") +
        labs(x = nom, y = "Effectif") +
        theme_minimal(base_size = 14) +
        theme(axis.text.x = element_text(angle = 45, hjust = 1))
      
    } else {
      validate(need(is.numeric(x), "Choisissez une variable numérique."))
      
      ggplot(df, aes(y = .data[[nom]])) +
        geom_boxplot(fill = "#0f766e") +
        labs(y = nom) +
        theme_minimal(base_size = 14)
    }
  })
  
  # Analyse des relations
  output$relation <- renderPlot({
    req(donnees(), input$var_x, input$var_y)
    
    df <- donnees()
    
    ggplot(
      df,
      aes(
        x = .data[[input$var_x]],
        y = .data[[input$var_y]]
      )
    ) +
      geom_point(color = "#2563eb", alpha = 0.7) +
      geom_smooth(method = "lm", se = TRUE, color = "#dc2626") +
      labs(
        x = input$var_x,
        y = input$var_y
      ) +
      theme_minimal(base_size = 14)
  })
  
  output$correlation <- renderPrint({
    req(donnees(), input$var_x, input$var_y)
    
    df <- donnees()
    x <- df[[input$var_x]]
    y <- df[[input$var_y]]
    
    valide <- complete.cases(x, y) & is.finite(x) & is.finite(y)
    
    validate(
      need(sum(valide) >= 2, "Pas assez de données pour calculer la corrélation."),
      need(sd(x[valide]) > 0 && sd(y[valide]) > 0,
           "La corrélation ne peut pas être calculée.")
    )
    
    cor(
      x[valide],
      y[valide],
      method = "pearson"
    )
  })
  
  # Export CSV
  output$export_csv <- downloadHandler(
    filename = function() {
      "donnees_exportees.csv"
    },
    content = function(file) {
      req(donnees())
      write.csv(
        donnees(),
        file,
        row.names = FALSE,
        fileEncoding = "UTF-8"
      )
    }
  )
  
  # Export du résumé
  output$export_resume <- downloadHandler(
    filename = function() {
      "resume_statistique.csv"
    },
    content = function(file) {
      req(donnees())
      df <- donnees()
      
      resultat <- do.call(
        rbind,
        lapply(names(df), function(nom) {
          resumer_variable(df[[nom]], nom)
        })
      )
      
      write.csv(
        resultat,
        file,
        row.names = FALSE,
        fileEncoding = "UTF-8"
      )
    }
  )
}

# 5. Lancement de l'application -------------------------------

shinyApp(ui = ui, server = server)
