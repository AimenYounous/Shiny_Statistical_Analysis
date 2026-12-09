# ============================================================
# APPLICATION SHINY : EXPLORATION ET ANALYSE DE DONNEES
# Version generique : fonctionne avec des fichiers CSV et Excel
# Packages necessaires : shiny, readxl, DT, ggplot2
# Installation (une seule fois) :
# install.packages(c("shiny", "readxl", "DT", "ggplot2"))
# ============================================================

library(shiny)
library(readxl)
library(DT)
library(ggplot2)
library(httr2)
source("ai_consultant.R", encoding = "UTF-8")
source("data_quality.R", encoding = "UTF-8")
source("predictive_intelligence.R", encoding = "UTF-8")
source("data_visualisation.R", encoding = "UTF-8")

# ------------------------- FONCTIONS UTILES -------------------------

# Convertit les colonnes de type texte en numerique lorsqu'elles
# contiennent presque uniquement des nombres.
convert_numeric_columns <- function(data) {
  data[] <- lapply(data, function(col) {
    if (is.character(col)) {
      cleaned <- trimws(col)
      cleaned[cleaned == ""] <- NA
      candidate <- suppressWarnings(as.numeric(gsub(",", ".", cleaned, fixed = TRUE)))
      valid_original <- sum(!is.na(cleaned))
      valid_numeric <- sum(!is.na(candidate))
      if (valid_original > 0 && valid_numeric / valid_original >= 0.90) {
        return(candidate)
      }
    }
    col
  })
  data
}

# Donnees de demonstration utilisees avant le chargement d'un fichier.


# Evite les erreurs sur les colonnes vides ou sans valeurs numeriques.
safe_numeric <- function(x) {
  x <- suppressWarnings(as.numeric(x))
  x[is.finite(x)]
}

# ------------------------- INTERFACE UTILISATEUR -------------------------

ui <- navbarPage(
  title = "DataLab | Analyse de donnees",
  id = "main_nav",
  collapsible = TRUE,
  
  header = tags$head(
    tags$style(HTML("
      body { background-color: #f4f7fb; color: #243247; }
      .navbar { background-color: #142b4a !important; border: 0; }
      .navbar-default .navbar-brand, .navbar-default .navbar-nav>li>a {
        color: white !important; font-weight: 600;
      }
      .navbar-default .navbar-nav>.active>a,
      .navbar-default .navbar-nav>.active>a:hover {
        background-color: #2463a6 !important; color: white !important;
      }
      .container-fluid { padding-left: 25px; padding-right: 25px; }
      .page-title { color: #17365d; font-weight: 700; margin: 22px 0; }
      .panel, .well, .stat-card {
        border: 0; border-radius: 12px;
        box-shadow: 0 3px 14px rgba(25, 50, 80, .08);
      }
      .panel-heading { border-radius: 12px 12px 0 0 !important;
        background: #eaf1f9 !important; color: #17365d !important;
        font-weight: 700;
      }
      .stat-card { background: white; padding: 20px; margin-bottom: 15px;
        border-left: 5px solid #2878bd; min-height: 105px; }
      .stat-label { color: #65758b; font-size: 13px; }
      .stat-number { color: #17365d; font-size: 27px; font-weight: 700; }
      .btn-primary { background: #2463a6; border-color: #2463a6; }
      .help-text { color: #65758b; font-size: 12px; }
      .dataTables_wrapper { background: white; padding: 12px; border-radius: 10px; }
    "))
  ),
  
  # ------------------------- 1. DASHBOARD -------------------------
  tabPanel(
    "Dashboard",
    fluidPage(
      h2("Tableau de bord", class = "page-title"),
      p("Vue generale du jeu de donnees charge dans l'application."),
      fluidRow(
        column(3, uiOutput("card_rows")),
        column(3, uiOutput("card_cols")),
        column(3, uiOutput("card_numeric")),
        column(3, uiOutput("card_missing"))
      ),
      fluidRow(
        column(7, wellPanel(
          h4("Apercu des donnees"),
          DTOutput("dashboard_preview")
        )),
        column(5, wellPanel(
          h4("Types des variables"),
          plotOutput("type_plot", height = "300px")
        ))
      ),
      wellPanel(
        h4("Source des donnees"),
        verbatimTextOutput("data_source")
      )
    )
  ),
  
  # ------------------------- 2. EXPLORATION -------------------------
  tabPanel(
    "Exploration",
    fluidPage(
      h2("Exploration des donnees", class = "page-title"),
      fluidRow(
        column(4,
               fileInput("file", "Importer un fichier CSV ou Excel",
                         accept = c(".csv", ".xlsx", ".xls")),
               selectInput("sheet", "Feuille Excel", choices = NULL),
               checkboxInput("header", "La premiere ligne contient les noms des colonnes", TRUE),
               actionButton("reset_demo", "Recharger les donnees de demonstration",
                            class = "btn-default"),
               helpText("Formats acceptes : CSV, XLSX et XLS.")
        ),
        column(8,
               h4("Apercu complet"),
               DTOutput("data_table")
        )
      ),
      hr(),
      h4("Structure et resume des variables"),
      verbatimTextOutput("structure_text"),
      DTOutput("summary_table")
    )
  ),
  
  # ---------------- PREDICTIVE INTELLIGENCE ----------------
  tabPanel(
    "Predictive Intelligence",
    
    fluidPage(
      
      h2("Predictive Intelligence", class = "page-title"),
      
      p("Realisez des previsions a partir de vos donnees historiques."),
      
      fluidRow(
        
        column(
          3,
          
          selectInput(
            "forecast_time",
            "Time Column",
            choices = NULL
          ),
          
          selectInput(
            "forecast_target",
            "Target Column",
            choices = NULL
          ),
          
          numericInput(
            "forecast_horizon",
            "Nombre de periodes a prevoir",
            value = 3,
            min = 1,
            max = 100
          ),
          
          actionButton(
            "run_forecast",
            "Generer les previsions",
            class = "btn-primary"
          )
        ),
        
        column(
          9,
          
          wellPanel(
            h4("Graphique des previsions"),
            plotOutput("forecast_plot", height = "400px")
          )
        )
      ),
      
      hr(),
      
      h4("Resultats des previsions"),
      
      DTOutput("forecast_table"),
      
      hr(),
      
      h4("Evaluation du modele"),
      
      verbatimTextOutput("forecast_metrics"),
      
      wellPanel(
        h4("Interpretation"),
        uiOutput("forecast_explanation")
      ),
      
      helpText(
        "Les previsions sont des estimations basees sur une tendance lineaire. Elles ne garantissent pas les valeurs futures."
      )
    )
  ),
  
  # ------------------------- 3. ANALYSE STATISTIQUE -------------------------
  tabPanel(
    "Analyse statistique",
    fluidPage(
      h2("Analyse statistique descriptive", class = "page-title"),
      p("Choisissez une variable numerique pour calculer ses indicateurs."),
      fluidRow(
        column(4, uiOutput("numeric_select_ui")),
        column(8, DTOutput("descriptive_table"))
      ),
      hr(),
      h4("Frequences des variables qualitatives"),
      fluidRow(
        column(4, uiOutput("categorical_select_ui")),
        column(8, DTOutput("frequency_table"))
      )
    )
  ),
  
  # ------------------------- 4. VISUALISATION -------------------------
  tabPanel(
    "Visualisation",
    fluidPage(
      h2("Visualisation des donnees", class = "page-title"),
      fluidRow(
        column(3,
               selectInput("chart_type", "Type de graphique",
                           choices = c("Histogramme" = "hist",
                                       "Diagramme en barres" = "bar",
                                       "Nuage de points" = "scatter",
                                       "Boite a moustaches" = "box",
                                       "Courbe" = "line")),
               uiOutput("x_select_ui"),
               uiOutput("y_select_ui")
        ),
        column(9,
               wellPanel(plotOutput("main_plot", height = "480px"))
        )
      )
    )
  ),
  
  # ------------------------- 5. ANALYSE AVANCEE -------------------------
  tabPanel(
    "Analyse avancee",
    fluidPage(
      h2("Correlation et regression", class = "page-title"),
      h4("Matrice de correlation"),
      p("La correlation est calculee uniquement entre les variables numeriques."),
      DTOutput("correlation_table"),
      hr(),
      h4("Regression lineaire simple"),
      fluidRow(
        column(3, uiOutput("reg_x_ui")),
        column(3, uiOutput("reg_y_ui")),
        column(6, wellPanel(
          h5("Resultat du modele"),
          verbatimTextOutput("regression_text")
        ))
      ),
      plotOutput("regression_plot", height = "380px")
    )
  ),
  # ------------------------- 7. Advanced visualisation -------------------------
  
  tabPanel(
    title = "Data Visualisation",
    data_visualisation_ui("visualisation")
  ),
  
  # ------------------------- 6. CONSULTANT IA -------------------------
  tabPanel(
    "Consultant IA",
    ai_consultant_ui("ai")
  ),
  
  
  # ------------------------- 7. QUALITE DES DONNEES -------------------------
  tabPanel(
    "Data Quality",
    fluidPage(
      
      h2("Automatic Data Quality", class = "page-title"),
      
      p("Analyse automatique de la qualite de vos donnees."),
      
      fluidRow(
        column(
          4,
          uiOutput("quality_score_card")
        ),
        
        column(
          8,
          wellPanel(
            h4("Problemes detectes"),
            DTOutput("quality_issues")
          )
        )
      ),
      
      wellPanel(
        h4("Recommandations de nettoyage"),
        uiOutput("quality_recommendations"),
        
        helpText(
          "Les donnees originales ne sont pas modifiees automatiquement."
        )
      )
    )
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
                     class = "btn-primary"),
      br(), br(),
      p("Generez un rapport professionnel contenant un resume,",
        "la qualite des donnees, un tableau descriptif et un graphique."),
      downloadButton(
        "download_pdf",
        "Telecharger le rapport professionnel (PDF)",
        class = "btn-success"
      )
    )
  )
)

# ------------------------- SERVEUR -------------------------

server <- function(input, output, session) {
  
  # Les donnees de demonstration sont disponibles au demarrage.
  rv <- reactiveValues(
    source = "Donnees de demonstration",
    excel_sheets = character(0)
  )
  
  # Met a jour la liste des feuilles lorsqu'un fichier Excel est importe.
  observeEvent(input$file, {
    req(input$file)
    ext <- tolower(tools::file_ext(input$file$name))
    
    if (ext %in% c("xlsx", "xls")) {
      sheets <- tryCatch(excel_sheets(input$file$datapath),
                         error = function(e) character(0))
      rv$excel_sheets <- sheets
      updateSelectInput(session, "sheet",
                        choices = sheets,
                        selected = if (length(sheets)) sheets[1] else NULL)
    } else {
      rv$excel_sheets <- character(0)
      updateSelectInput(session, "sheet", choices = character(0))
    }
  }, ignoreInit = TRUE)
  
  # ---------------- RAPPORT PROFESSIONNEL PDF ----------------
  
  output$download_pdf <- downloadHandler(
    
    filename = function() {
      paste0("rapport_datalab_", Sys.Date(), ".pdf")
    },
    
    content = function(file) {
      
      d <- data_current()
      
      validate(
        need(nrow(d) > 0, "Aucune donnee disponible."),
        need(ncol(d) > 0, "Aucune colonne disponible.")
      )
      
      grDevices::pdf(
        file = file,
        width = 11.7,
        height = 8.3,
        onefile = TRUE
      )
      
      on.exit(grDevices::dev.off(), add = TRUE)
      
      # Fonction pour afficher une page de texte
      draw_text_page <- function(title, lines) {
        
        graphics::par(
          mar = c(1, 1, 3, 1),
          family = "sans"
        )
        
        graphics::plot.new()
        
        graphics::title(
          main = title,
          adj = 0,
          cex.main = 1.6,
          col.main = "#1F4E79"
        )
        
        y <- 0.92
        
        for (line in lines) {
          
          wrapped <- strwrap(
            as.character(line),
            width = 115
          )
          
          for (txt in wrapped) {
            
            if (y < 0.06) {
              graphics::plot.new()
              y <- 0.92
            }
            
            graphics::text(
              x = 0.03,
              y = y,
              labels = txt,
              adj = c(0, 1),
              cex = 0.85
            )
            
            y <- y - 0.045
          }
        }
      }
      
      # Informations generales
      nb_rows <- nrow(d)
      nb_cols <- ncol(d)
      nb_missing <- sum(is.na(d))
      missing_rate <- round(
        nb_missing / (nb_rows * nb_cols) * 100,
        2
      )
      
      nb_duplicates <- sum(
        duplicated(d)
      )
      
      source_name <- if (!is.null(rv$source)) {
        rv$source
      } else {
        "Source inconnue"
      }
      
      # PAGE 1 : PRESENTATION
      draw_text_page(
        "DATALAB INTELLIGENCE",
        c(
          "",
          "RAPPORT PROFESSIONNEL D'ANALYSE DES DONNEES",
          "",
          paste("Date du rapport :", Sys.Date()),
          paste("Source des donnees :", source_name),
          "",
          "RESUME EXECUTIF",
          "",
          paste("Nombre de lignes :", nb_rows),
          paste("Nombre de colonnes :", nb_cols),
          paste("Valeurs manquantes :", nb_missing),
          paste("Taux de valeurs manquantes :", missing_rate, "%"),
          paste("Lignes dupliquees :", nb_duplicates),
          "",
          "Ce rapport presente une synthese descriptive des donnees.",
          "Les observations statistiques ne prouvent pas une relation",
          "de cause a effet entre les variables."
        )
      )
      
      # PAGE 2 : QUALITE DES DONNEES
      quality_table <- data.frame(
        Variable = names(d),
        Type = vapply(
          d,
          function(x) class(x)[1],
          character(1)
        ),
        Valeurs_manquantes = vapply(
          d,
          function(x) sum(is.na(x)),
          numeric(1)
        ),
        Pourcentage_manquant = vapply(
          d,
          function(x) {
            round(mean(is.na(x)) * 100, 2)
          },
          numeric(1)
        ),
        Valeurs_distinctes = vapply(
          d,
          function(x) length(unique(x[!is.na(x)])),
          integer(1)
        ),
        check.names = FALSE
      )
      
      quality_lines <- c(
        paste("Nombre total de variables :", nb_cols),
        paste("Nombre total de valeurs manquantes :", nb_missing),
        paste("Taux global de valeurs manquantes :", missing_rate, "%"),
        paste("Nombre de lignes dupliquees :", nb_duplicates),
        "",
        "DETAIL PAR VARIABLE",
        "",
        paste(
          format("VARIABLE", width = 25),
          format("TYPE", width = 15),
          format("MANQUANTS", width = 12),
          format("%", width = 8),
          "DISTINCTS"
        ),
        paste(rep("-", 75), collapse = "")
      )
      
      for (i in seq_len(nrow(quality_table))) {
        
        quality_lines <- c(
          quality_lines,
          paste(
            format(
              substr(quality_table$Variable[i], 1, 24),
              width = 25
            ),
            format(quality_table$Type[i], width = 15),
            format(quality_table$Valeurs_manquantes[i], width = 12),
            format(quality_table$Pourcentage_manquant[i], width = 8),
            quality_table$Valeurs_distinctes[i]
          )
        )
      }
      
      draw_text_page(
        "QUALITE ET STRUCTURE DES DONNEES",
        quality_lines
      )
      
      # PAGE 3 : EXPLICATION SIMPLE
      explanation <- c(
        "INTERPRETATION DES RESULTATS",
        "",
        paste(
          "Le jeu de donnees contient",
          nb_rows, "lignes et", nb_cols, "colonnes."
        ),
        "",
        if (nb_missing == 0) {
          "Aucune valeur manquante n'a ete detectee."
        } else {
          paste(
            "Des valeurs manquantes ont ete detectees :",
            nb_missing,
            "valeur(s). Une verification est recommandee."
          )
        },
        "",
        if (nb_duplicates == 0) {
          "Aucune ligne dupliquee n'a ete detectee."
        } else {
          paste(
            nb_duplicates,
            "ligne(s) dupliquee(s) ont ete detectees."
          )
        },
        "",
        "COMMENT LIRE CES INDICATEURS ?",
        "",
        "- Les valeurs manquantes indiquent des informations absentes.",
        "- Les doublons signalent des lignes identiques.",
        "- Les valeurs distinctes indiquent la diversite des donnees.",
        "- Une correlation ne signifie pas necessairement causalite.",
        "",
        "Ces indicateurs sont descriptifs et doivent etre interpretes",
        "en tenant compte du contexte du projet."
      )
      
      draw_text_page(
        "EXPLICATION DES RESULTATS",
        explanation
      )
      
      # PAGE 4 : GRAPHIQUE
      first_col <- names(d)[1]
      
      if (is.numeric(d[[first_col]])) {
        
        p <- ggplot2::ggplot(
          d,
          ggplot2::aes(x = .data[[first_col]])
        ) +
          ggplot2::geom_histogram(
            fill = "#2878bd",
            color = "white",
            bins = 30,
            na.rm = TRUE
          ) +
          ggplot2::labs(
            title = paste("Distribution de", first_col),
            x = first_col,
            y = "Frequence"
          ) +
          ggplot2::theme_minimal(base_size = 13)
        
      } else {
        
        plot_data <- as.data.frame(
          table(d[[first_col]], useNA = "ifany")
        )
        
        names(plot_data) <- c("Categorie", "Effectif")
        
        plot_data <- plot_data[
          order(plot_data$Effectif, decreasing = TRUE),
          ,
          drop = FALSE
        ]
        
        plot_data <- head(plot_data, 20)
        
        p <- ggplot2::ggplot(
          plot_data,
          ggplot2::aes(
            x = reorder(Categorie, Effectif),
            y = Effectif
          )
        ) +
          ggplot2::geom_col(
            fill = "#2878bd"
          ) +
          ggplot2::coord_flip() +
          ggplot2::labs(
            title = paste("Distribution de", first_col),
            x = first_col,
            y = "Effectif"
          ) +
          ggplot2::theme_minimal(base_size = 13)
      }
      
      print(p)
      
    }
  )
  
  # Lecture du fichier CSV ou Excel.
  observeEvent(input$file, {
    req(input$file)
    ext <- tolower(tools::file_ext(input$file$name))
    
    loaded <- tryCatch({
      if (ext == "csv") {
        read.csv(input$file$datapath,
                 header = isTRUE(input$header),
                 stringsAsFactors = FALSE,
                 check.names = TRUE,
                 fileEncoding = "UTF-8")
      } else if (ext %in% c("xlsx", "xls")) {
        selected_sheet <- input$sheet
        if (is.null(selected_sheet) || !nzchar(selected_sheet)) {
          selected_sheet <- 1
        }
        read_excel(input$file$datapath, sheet = selected_sheet,
                   col_names = isTRUE(input$header))
      } else {
        stop("Format non supporte. Choisissez un fichier CSV ou Excel.")
      }
    }, error = function(e) {
      showNotification(paste("Erreur de lecture :", e$message),
                       type = "error", duration = 8)
      NULL
    })
    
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
  
  # ---------------- AUTOMATIC DATA QUALITY ----------------
  
  quality_report <- reactive({
    data_quality_report(data_current())
  })
  
  # Score de qualite
  output$quality_score_card <- renderUI({
    
    q <- quality_report()
    
    score_color <- if (q$score >= 75) {
      "#1b7f3b"
    } else if (q$score >= 60) {
      "#c77700"
    } else {
      "#b3261e"
    }
    
    div(
      class = "stat-card",
      
      div(
        class = "stat-label",
        "Data Quality Score"
      ),
      
      div(
        class = "stat-number",
        style = paste0("color:", score_color, ";"),
        paste0(q$score, "/100")
      ),
      
      tags$strong(q$status)
    )
  })
  
  # Tableau des problemes
  output$quality_issues <- renderDT({
    
    q <- quality_report()
    
    datatable(
      q$issues,
      options = list(
        dom = "t",
        paging = FALSE,
        searching = FALSE
      ),
      rownames = FALSE
    )
  })
  
  # Recommandations
  output$quality_recommendations <- renderUI({
    
    q <- quality_report()
    
    tags$ul(
      lapply(q$recommendations, tags$li)
    )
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
  
  #data visualisation
  data_visualisation_server(
    "visualisation",
    data = reactive(rv$data)
  )
  
  # ============================================================
  # PREDICTIVE INTELLIGENCE
  # ============================================================
  
  # Mise a jour des colonnes disponibles
  observe({
    
    d <- data_current()
    
    time_choices <- names(d)
    target_choices <- names(d)[
      vapply(d, is.numeric, logical(1))
    ]
    
    updateSelectInput(
      session,
      "forecast_time",
      choices = time_choices,
      selected = if (length(time_choices)) time_choices[1] else NULL
    )
    
    updateSelectInput(
      session,
      "forecast_target",
      choices = target_choices,
      selected = if (length(target_choices)) target_choices[1] else NULL
    )
  })
  
  # Calcul des previsions
  forecast_result <- eventReactive(input$run_forecast, {
    
    req(input$forecast_time)
    req(input$forecast_target)
    req(input$forecast_horizon)
    
    if (input$forecast_time == input$forecast_target) {
      showNotification(
        "Choisissez deux colonnes differentes.",
        type = "error"
      )
      return(NULL)
    }
    
    tryCatch({
      
      predictive_forecast(
        data = data_current(),
        time_col = input$forecast_time,
        target_col = input$forecast_target,
        horizon = input$forecast_horizon
      )
      
    }, error = function(e) {
      
      showNotification(
        paste("Erreur de prevision :", e$message),
        type = "error",
        duration = 10
      )
      
      NULL
    })
  })
  
  # Tableau des previsions
  output$forecast_table <- renderDT({
    
    result <- forecast_result()
    req(result)
    
    forecast_table <- result$forecast
    
    forecast_table$prediction <- round(
      forecast_table$prediction, 3
    )
    
    forecast_table$lower <- round(
      forecast_table$lower, 3
    )
    
    forecast_table$upper <- round(
      forecast_table$upper, 3
    )
    
    names(forecast_table) <- c(
      "Periode",
      "Prevision",
      "Limite inferieure (95%)",
      "Limite superieure (95%)"
    )
    
    datatable(
      forecast_table,
      options = list(
        pageLength = 10,
        searching = FALSE,
        scrollX = TRUE
      ),
      rownames = FALSE
    )
  })
  
  # Graphique des previsions
  output$forecast_plot <- renderPlot({
    
    result <- forecast_result()
    req(result)
    
    ggplot() +
      
      geom_line(
        data = result$actual,
        aes(x = time, y = value),
        color = "#2878bd",
        linewidth = 1
      ) +
      
      geom_point(
        data = result$actual,
        aes(x = time, y = value),
        color = "#2878bd",
        size = 2
      ) +
      
      geom_ribbon(
        data = result$forecast,
        aes(
          x = time,
          ymin = lower,
          ymax = upper
        ),
        fill = "#f5b041",
        alpha = 0.25
      ) +
      
      geom_line(
        data = result$forecast,
        aes(x = time, y = prediction),
        color = "#d35400",
        linewidth = 1,
        linetype = "dashed"
      ) +
      
      geom_point(
        data = result$forecast,
        aes(x = time, y = prediction),
        color = "#d35400",
        size = 3
      ) +
      
      labs(
        title = "Evolution historique et previsions",
        x = input$forecast_time,
        y = input$forecast_target,
        caption = "Orange : previsions | Zone orange : intervalle de prediction a 95%"
      ) +
      
      theme_minimal(base_size = 13)
  })
  
  # Evaluation du modele
  output$forecast_metrics <- renderPrint({
    
    result <- forecast_result()
    req(result)
    
    cat("Modele : Regression lineaire\n")
    cat("Observations utilisees :", result$observations, "\n")
    cat("MAE :", round(result$mae, 3), "\n")
    cat("RMSE :", round(result$rmse, 3), "\n")
    cat(
      "Pas temporel estime :",
      round(result$time_step, 3),
      "\n"
    )
  })
  
  # Explication automatique
  output$forecast_explanation <- renderUI({
    
    result <- forecast_result()
    req(result)
    
    slope <- unname(coef(result$model)[2])
    
    trend_text <- if (slope > 0) {
      "une tendance generale a la hausse"
    } else if (slope < 0) {
      "une tendance generale a la baisse"
    } else {
      "une tendance globalement stable"
    }
    
    tagList(
      
      p(
        strong("Variable cible : "),
        input$forecast_target
      ),
      
      p(
        strong("Variable temporelle : "),
        input$forecast_time
      ),
      
      p(
        "Le modele lineaire detecte ",
        trend_text,
        " dans les donnees historiques."
      ),
      
      p(
        "Le MAE mesure l'erreur absolue moyenne sur les donnees de test."
      ),
      
      p(
        "Le RMSE mesure egalement l'erreur de prediction, en penalissant davantage les grandes erreurs."
      ),
      
      p(
        "L'intervalle de prediction a 95% represente une plage d'incertitude autour des estimations."
      ),
      
      p(
        "Attention : ce modele utilise une tendance lineaire. Il ne modelise pas automatiquement la saisonnalite ni les evenements exceptionnels."
      )
    )
  })
  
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
      
    } else if (type == "bar") {
      counts <- as.data.frame(table(d[[x]], useNA = "ifany"))
      names(counts) <- c("Modalite", "Effectif")
      ggplot(counts, aes(x = reorder(Modalite, -Effectif), y = Effectif)) +
        geom_col(fill = "#2878bd") +
        labs(x = x, y = "Effectif", title = paste("Effectifs de", x)) +
        theme_minimal(base_size = 13) +
        theme(axis.text.x = element_text(angle = 35, hjust = 1))
      
    } else if (type == "scatter") {
      validate(need(nzchar(y) && y %in% names(d),
                    "Choisissez une variable numerique en Y."))
      validate(need(is.numeric(d[[x]]) && is.numeric(d[[y]]),
                    "Le nuage de points necessite deux variables numeriques."))
      ggplot(d, aes(x = .data[[x]], y = .data[[y]])) +
        geom_point(color = "#2878bd", alpha = 0.7, na.rm = TRUE) +
        labs(x = x, y = y, title = paste(y, "en fonction de", x)) +
        theme_minimal(base_size = 13)
      
    } else if (type == "box") {
      validate(need(nzchar(y) && y %in% names(d),
                    "Choisissez une variable numerique en Y."))
      validate(need(is.numeric(d[[y]]),
                    "La variable Y doit etre numerique pour une boite a moustaches."))
      plot_data <- data.frame(
        categorie = as.factor(d[[x]]),
        valeur = d[[y]]
      )
      ggplot(plot_data, aes(x = categorie, y = valeur)) +
        geom_boxplot(fill = "#7fb3d5", na.rm = TRUE) +
        labs(x = x, y = y, title = paste("Distribution de", y, "par", x)) +
        theme_minimal(base_size = 13) +
        theme(axis.text.x = element_text(angle = 35, hjust = 1))
      
    } else {
      validate(need(nzchar(y) && y %in% names(d),
                    "Choisissez une variable numerique en Y."))
      validate(need(is.numeric(d[[x]]) && is.numeric(d[[y]]),
                    "La courbe necessite deux variables numeriques."))
      plot_data <- d[order(d[[x]]), , drop = FALSE]
      ggplot(plot_data, aes(x = .data[[x]], y = .data[[y]])) +
        geom_line(color = "#2878bd", linewidth = 1, na.rm = TRUE) +
        geom_point(color = "#17365d", na.rm = TRUE) +
        labs(x = x, y = y, title = paste("Evolution de", y, "selon", x)) +
        theme_minimal(base_size = 13)
    }
  })
  
  # ---------------- ANALYSE AVANCEE ----------------
  
  output$correlation_table <- renderDT({
    cols <- numeric_cols()
    validate(need(length(cols) >= 2,
                  "Il faut au moins deux variables numeriques pour calculer la correlation."))
    d <- data_current()[, cols, drop = FALSE]
    d <- d[, vapply(d, function(x) sum(!is.na(x)) > 1 &&
                      length(unique(x[!is.na(x)])) > 1, logical(1)),
           drop = FALSE]
    validate(need(ncol(d) >= 2,
                  "Il faut au moins deux variables numeriques non constantes."))
    cor_matrix <- suppressWarnings(cor(d, use = "pairwise.complete.obs"))
    datatable(round(cor_matrix, 3),
              options = list(scrollX = TRUE, dom = "t"),
              rownames = TRUE)
  })
  
  output$reg_x_ui <- renderUI({
    cols <- numeric_cols()
    if (length(cols) < 2) return(helpText("Deux variables numeriques sont necessaires."))
    selectInput("reg_x", "Variable explicative (X)", choices = cols,
                selected = cols[1])
  })
  
  output$reg_y_ui <- renderUI({
    cols <- numeric_cols()
    if (length(cols) < 2) return(helpText("Deux variables numeriques sont necessaires."))
    selectInput("reg_y", "Variable a expliquer (Y)", choices = cols,
                selected = cols[2])
  })
  
  regression_model <- reactive({
    d <- data_current()
    req(input$reg_x, input$reg_y)
    validate(need(input$reg_x != input$reg_y,
                  "Choisissez deux variables differentes."))
    validate(need(input$reg_x %in% names(d) && input$reg_y %in% names(d),
                  "Les variables selectionnees ne sont plus disponibles."))
    validate(need(is.numeric(d[[input$reg_x]]) &&
                    is.numeric(d[[input$reg_y]]),
                  "La regression necessite deux variables numeriques."))
    
    model_data <- data.frame(
      x = d[[input$reg_x]],
      y = d[[input$reg_y]]
    )
    model_data <- model_data[complete.cases(model_data), , drop = FALSE]
    validate(need(nrow(model_data) >= 3,
                  "Il faut au moins trois lignes completes pour la regression."))
    validate(need(length(unique(model_data$x)) > 1,
                  "La variable X doit contenir plusieurs valeurs differentes."))
    lm(y ~ x, data = model_data)
  })
  
  output$regression_text <- renderPrint({
    model <- regression_model()
    print(summary(model))
  })
  
  output$regression_plot <- renderPlot({
    model <- regression_model()
    model_data <- model$model
    names(model_data) <- c("y", "x")
    ggplot(model_data, aes(x = x, y = y)) +
      geom_point(color = "#2878bd", alpha = 0.7) +
      geom_smooth(method = "lm", se = TRUE, color = "#d35400") +
      labs(x = input$reg_x, y = input$reg_y,
           title = "Regression lineaire") +
      theme_minimal(base_size = 13)
  })
  
  # ---------------- EXPORTATION ----------------
  
  output$download_csv <- downloadHandler(
    filename = function() {
      paste0("donnees_exportees_", Sys.Date(), ".csv")
    },
    content = function(file) {
      write.csv(data_current(), file, row.names = FALSE,
                fileEncoding = "UTF-8")
    }
  )
  
  output$download_plot <- downloadHandler(
    filename = function() {
      paste0("graphique_", Sys.Date(), ".png")
    },
    content = function(file) {
      d <- data_current()
      validate(need(nrow(d) > 0, "Aucune donnee a afficher."))
      p <- ggplot(d, aes(x = .data[[names(d)[1]]])) +
        geom_bar(fill = "#2878bd", na.rm = TRUE) +
        labs(x = names(d)[1], y = "Effectif",
             title = paste("Distribution de", names(d)[1])) +
        theme_minimal(base_size = 13)
      ggsave(file, plot = p, width = 9, height = 5, dpi = 300)
    }
  )
}

# ------------------------- LANCEMENT -------------------------
shinyApp(ui = ui, server = server)
