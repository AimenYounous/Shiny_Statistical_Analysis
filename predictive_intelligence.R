# ============================================================
# DATALAB INTELLIGENCE
# PREDICTIVE INTELLIGENCE
# ============================================================

predictive_forecast <- function(data, time_col, target_col, horizon) {
  
  data <- as.data.frame(data)
  
  if (!time_col %in% names(data)) {
    stop("La colonne temporelle est introuvable.")
  }
  
  if (!target_col %in% names(data)) {
    stop("La colonne cible est introuvable.")
  }
  
  if (!is.numeric(data[[target_col]])) {
    stop("La colonne cible doit etre numerique.")
  }
  
  horizon <- as.integer(horizon)
  
  if (is.na(horizon) || horizon < 1 || horizon > 100) {
    stop("L'horizon doit etre compris entre 1 et 100.")
  }
  
  # Conversion de la colonne temporelle
  original_time <- data[[time_col]]
  
  if (inherits(original_time, "Date")) {
    
    time_type <- "Date"
    time_values <- as.numeric(original_time)
    
  } else if (inherits(original_time, "POSIXt")) {
    
    time_type <- "Datetime"
    time_values <- as.numeric(original_time) / 86400
    
  } else if (is.numeric(original_time)) {
    
    time_type <- "Numeric"
    time_values <- as.numeric(original_time)
    
  } else {
    
    time_type <- "Date"
    character_time <- as.character(original_time)
    
    time_values <- suppressWarnings(
      as.numeric(as.Date(
        character_time,
        tryFormats = c(
          "%Y-%m-%d",
          "%d/%m/%Y",
          "%m/%d/%Y",
          "%Y/%m/%d",
          "%d-%m-%Y",
          "%Y-%m",
          "%Y-%m-%d %H:%M:%S"
        )
      ))
    )
  }
  
  target_values <- as.numeric(data[[target_col]])
  
  # Nettoyage pour le calcul uniquement
  valid <- is.finite(time_values) & is.finite(target_values)
  
  clean_data <- data.frame(
    time = time_values[valid],
    target = target_values[valid]
  )
  
  if (nrow(clean_data) < 8) {
    stop("Il faut au moins 8 observations valides pour effectuer une prevision.")
  }
  
  # Tri chronologique
  clean_data <- clean_data[order(clean_data$time), ]
  
  # Regroupement des dates identiques par moyenne
  clean_data <- aggregate(
    target ~ time,
    data = clean_data,
    FUN = mean
  )
  
  if (nrow(clean_data) < 8) {
    stop("Il faut au moins 8 periodes distinctes.")
  }
  
  if (length(unique(clean_data$target)) < 2) {
    stop("La variable cible ne presente aucune variation.")
  }
  
  # Index temporel
  clean_data$index <- seq_len(nrow(clean_data))
  
  # Separation entrainement / test
  n <- nrow(clean_data)
  test_size <- max(2, floor(n * 0.20))
  train_size <- n - test_size
  
  train_data <- clean_data[1:train_size, ]
  test_data <- clean_data[(train_size + 1):n, ]
  
  # Modele de validation
  validation_model <- lm(
    target ~ index,
    data = train_data
  )
  
  test_predictions <- predict(
    validation_model,
    newdata = test_data
  )
  
  errors <- test_data$target - test_predictions
  
  mae <- mean(abs(errors))
  rmse <- sqrt(mean(errors^2))
  
  # Modele final sur toutes les observations
  final_model <- lm(
    target ~ index,
    data = clean_data
  )
  
  future_index <- n + seq_len(horizon)
  
  future_predictions <- predict(
    final_model,
    newdata = data.frame(index = future_index),
    interval = "prediction",
    level = 0.95
  )
  
  # Estimation de la prochaine periode
  time_step <- median(diff(clean_data$time))
  
  if (!is.finite(time_step) || time_step <= 0) {
    stop("Impossible de determiner l'intervalle temporel.")
  }
  
  future_time_num <- max(clean_data$time) +
    time_step * seq_len(horizon)
  
  # Restaurer le format temporel
  if (time_type == "Date") {
    
    actual_time <- as.Date(
      clean_data$time,
      origin = "1970-01-01"
    )
    
    future_time <- as.Date(
      future_time_num,
      origin = "1970-01-01"
    )
    
  } else if (time_type == "Datetime") {
    
    actual_time <- as.POSIXct(
      clean_data$time * 86400,
      origin = "1970-01-01",
      tz = "UTC"
    )
    
    future_time <- as.POSIXct(
      future_time_num * 86400,
      origin = "1970-01-01",
      tz = "UTC"
    )
    
  } else {
    
    actual_time <- clean_data$time
    future_time <- future_time_num
  }
  
  actual_data <- data.frame(
    time = actual_time,
    value = clean_data$target
  )
  
  forecast_data <- data.frame(
    time = future_time,
    prediction = as.numeric(future_predictions[, "fit"]),
    lower = as.numeric(future_predictions[, "lwr"]),
    upper = as.numeric(future_predictions[, "upr"])
  )
  
  list(
    actual = actual_data,
    forecast = forecast_data,
    mae = mae,
    rmse = rmse,
    observations = n,
    model = final_model,
    time_type = time_type,
    time_step = time_step
  )
}