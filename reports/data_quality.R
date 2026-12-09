
# ============================================================
# DATALAB INTELLIGENCE
# AUTOMATIC DATA QUALITY
# ============================================================

data_quality_report <- function(data) {
  
  data <- as.data.frame(data)
  
  if (nrow(data) == 0 || ncol(data) == 0) {
    stop("Le jeu de donnees est vide.")
  }
  
  total_cells <- max(1, nrow(data) * ncol(data))
  
  # 1. Valeurs manquantes
  missing_count <- sum(is.na(data))
  missing_rate <- missing_count / total_cells
  
  # 2. Lignes dupliquees
  duplicate_count <- sum(duplicated(data))
  duplicate_rate <- duplicate_count / max(1, nrow(data))
  
  # 3. Valeurs invalides et cellules texte vides
  invalid_count <- 0
  invalid_details <- character(0)
  
  for (nm in names(data)) {
    
    x <- data[[nm]]
    
    if (is.numeric(x)) {
      
      bad <- !is.na(x) & !is.finite(x)
      n_bad <- sum(bad)
      
      if (n_bad > 0) {
        invalid_count <- invalid_count + n_bad
        
        invalid_details <- c(
          invalid_details,
          paste(nm, ":", n_bad, "valeurs numeriques invalides")
        )
      }
    }
    
    if (is.character(x)) {
      
      bad <- !is.na(x) & trimws(x) == ""
      n_bad <- sum(bad)
      
      if (n_bad > 0) {
        invalid_count <- invalid_count + n_bad
        
        invalid_details <- c(
          invalid_details,
          paste(nm, ":", n_bad, "cellules vides")
        )
      }
    }
  }
  
  invalid_rate <- invalid_count / total_cells
  
  # 4. Calcul du score
  score <- round(
    100 * (
      0.40 * (1 - missing_rate) +
        0.30 * (1 - duplicate_rate) +
        0.30 * (1 - invalid_rate)
    )
  )
  
  score <- max(0, min(100, score))
  
  # 5. Evaluation
  status <- if (score >= 90) {
    
    "Excellente"
    
  } else if (score >= 75) {
    
    "Bonne"
    
  } else if (score >= 60) {
    
    "Moyenne - nettoyage recommande"
    
  } else {
    
    "Faible - nettoyage necessaire"
  }
  
  # 6. Tableau des problemes
  issues <- data.frame(
    Probleme = c(
      "Valeurs manquantes",
      "Lignes dupliquees",
      "Valeurs invalides / cellules vides"
    ),
    
    Nombre = c(
      missing_count,
      duplicate_count,
      invalid_count
    ),
    
    Pourcentage = round(
      100 * c(
        missing_rate,
        duplicate_rate,
        invalid_rate
      ),
      2
    )
  )
  
  # 7. Recommandations
  recommendations <- character(0)
  
  if (missing_count > 0) {
    recommendations <- c(
      recommendations,
      paste(
        missing_count,
        "valeurs manquantes detectees.",
        "Examinez les colonnes avant de choisir une methode de traitement."
      )
    )
  }
  
  if (duplicate_count > 0) {
    recommendations <- c(
      recommendations,
      paste(
        duplicate_count,
        "lignes dupliquees detectees.",
        "Verifiez-les avant de les supprimer."
      )
    )
  }
  
  if (invalid_count > 0) {
    recommendations <- c(
      recommendations,
      paste(
        "Des valeurs invalides ou des cellules vides ont ete detectees.",
        "Verifiez leur contenu."
      )
    )
  }
  
  if (length(recommendations) == 0) {
    recommendations <- "Aucun probleme majeur detecte."
  }
  
  # 8. Resultat final
  return(
    list(
      score = score,
      status = status,
      missing_count = missing_count,
      duplicate_count = duplicate_count,
      invalid_count = invalid_count,
      issues = issues,
      recommendations = recommendations,
      invalid_details = invalid_details
    )
  )
}
