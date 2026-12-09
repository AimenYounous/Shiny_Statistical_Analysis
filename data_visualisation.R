
# ============================================================
# DATA VISUALISATION STUDIO
# ============================================================

data_visualisation_ui <- function(id) {
  ns <- shiny::NS(id)
  
  shiny::tagList(
    shiny::fluidRow(
      shiny::column(
        4,
        shiny::numericInput(
          ns("n_graphs"),
          "Nombre de graphiques",
          value = 2,
          min = 1,
          max = 8
        )
      )
    ),
    shiny::uiOutput(ns("charts_ui"))
  )
}


data_visualisation_server <- function(id, data) {
  
  shiny::moduleServer(id, function(input, output, session) {
    
    df <- shiny::reactive({
      req <- shiny::req
      req(data())
      as.data.frame(data())
    })
    
    
    # Génération dynamique des graphiques
    output$charts_ui <- shiny::renderUI({
      
      req(df())
      n <- input$n_graphs
      shiny::req(n)
      
      cols <- names(df())
      
      shiny::tagList(
        lapply(seq_len(n), function(i) {
          
          shiny::wellPanel(
            shiny::h3(paste("Graphique", i)),
            
            shiny::fluidRow(
              shiny::column(
                4,
                shiny::selectInput(
                  session$ns(paste0("type_", i)),
                  "Type de graphique",
                  choices = c(
                    "Bar Chart" = "bar",
                    "Histogram" = "hist",
                    "Scatter Plot" = "scatter",
                    "Line Chart" = "line",
                    "Boxplot" = "box"
                  )
                )
              ),
              
              shiny::column(
                4,
                shiny::selectInput(
                  session$ns(paste0("x_", i)),
                  "Axe X",
                  choices = cols
                )
              ),
              
              shiny::column(
                4,
                shiny::selectInput(
                  session$ns(paste0("y_", i)),
                  "Axe Y",
                  choices = cols
                )
              )
            ),
            
            shiny::uiOutput(
              session$ns(paste0("title_", i))
            ),
            
            shiny::plotOutput(
              session$ns(paste0("plot_", i)),
              height = "350px"
            )
          )
        })
      )
    })
    
    
    # Création des sorties graphiques
    shiny::observe({
      
      n <- input$n_graphs
      shiny::req(n, df())
      
      for (i in seq_len(n)) {
        
        local({
          
          j <- i
          
          output[[paste0("title_", j)]] <- shiny::renderUI({
            
            d <- df()
            
            type <- input[[paste0("type_", j)]]
            x <- input[[paste0("x_", j)]]
            y <- input[[paste0("y_", j)]]
            
            shiny::req(type, x, y)
            
            title <- switch(
              type,
              bar = paste("Répartition de", x),
              hist = paste("Distribution de", x),
              scatter = paste("Relation entre", x, "et", y),
              line = paste("Évolution de", y, "selon", x),
              box = paste("Distribution de", y, "par", x)
            )
            
            description <- switch(
              type,
              bar = paste(
                "Ce graphique compare le nombre d'observations",
                "dans chaque catégorie de", x
              ),
              hist = paste(
                "Ce graphique montre comment les valeurs de",
                x, "sont distribuées"
              ),
              scatter = paste(
                "Ce graphique permet d'observer la relation",
                "entre", x, "et", y
              ),
              line = paste(
                "Ce graphique présente l'évolution de",
                y, "en fonction de", x
              ),
              box = paste(
                "Ce graphique compare la distribution de",
                y, "entre les catégories de", x
              )
            )
            
            shiny::tagList(
              shiny::h4(title),
              shiny::p(
                description,
                style = "color:#64748b;"
              )
            )
          })
          
          
          output[[paste0("plot_", j)]] <- shiny::renderPlot({
            
            d <- df()
            
            type <- input[[paste0("type_", j)]]
            x <- input[[paste0("x_", j)]]
            y <- input[[paste0("y_", j)]]
            
            shiny::req(type, x, y)
            
            shiny::validate(
              shiny::need(x %in% names(d), "Colonne X invalide"),
              shiny::need(y %in% names(d), "Colonne Y invalide")
            )
            
            p <- ggplot2::ggplot()
            
            if (type == "bar") {
              
              p <- ggplot2::ggplot(
                d,
                ggplot2::aes(x = .data[[x]])
              ) +
                ggplot2::geom_bar(fill = "#2563EB") +
                ggplot2::labs(x = x, y = "Nombre")
              
            } else if (type == "hist") {
              
              shiny::validate(
                shiny::need(
                  is.numeric(d[[x]]),
                  "Histogram nécessite une variable numérique sur X"
                )
              )
              
              p <- ggplot2::ggplot(
                d,
                ggplot2::aes(x = .data[[x]])
              ) +
                ggplot2::geom_histogram(
                  fill = "#0D9488",
                  color = "white",
                  bins = 30
                ) +
                ggplot2::labs(x = x, y = "Fréquence")
              
            } else if (type == "scatter") {
              
              shiny::validate(
                shiny::need(
                  is.numeric(d[[x]]) && is.numeric(d[[y]]),
                  "Scatter Plot nécessite deux variables numériques"
                )
              )
              
              p <- ggplot2::ggplot(
                d,
                ggplot2::aes(
                  x = .data[[x]],
                  y = .data[[y]]
                )
              ) +
                ggplot2::geom_point(
                  color = "#2563EB",
                  alpha = 0.7,
                  size = 2
                ) +
                ggplot2::labs(x = x, y = y)
              
            } else if (type == "line") {
              
              shiny::validate(
                shiny::need(
                  is.numeric(d[[y]]),
                  "Line Chart nécessite une variable numérique sur Y"
                )
              )
              
              p <- ggplot2::ggplot(
                d,
                ggplot2::aes(
                  x = .data[[x]],
                  y = .data[[y]],
                  group = 1
                )
              ) +
                ggplot2::geom_line(
                  color = "#7C3AED",
                  linewidth = 1
                ) +
                ggplot2::geom_point(color = "#7C3AED") +
                ggplot2::labs(x = x, y = y)
              
            } else if (type == "box") {
              
              shiny::validate(
                shiny::need(
                  is.numeric(d[[y]]),
                  "Boxplot nécessite une variable numérique sur Y"
                )
              )
              
              p <- ggplot2::ggplot(
                d,
                ggplot2::aes(
                  x = .data[[x]],
                  y = .data[[y]]
                )
              ) +
                ggplot2::geom_boxplot(
                  fill = "#8B5CF6",
                  alpha = 0.7
                ) +
                ggplot2::labs(x = x, y = y)
            }
            
            p +
              ggplot2::theme_minimal(base_size = 13) +
              ggplot2::theme(
                plot.title = ggplot2::element_text(
                  face = "bold"
                ),
                axis.text.x = ggplot2::element_text(
                  angle = 30,
                  hjust = 1
                )
              )
          })
          
        })
      }
    })
    
  })
}
