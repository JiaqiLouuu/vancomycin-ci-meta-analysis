# ============================================================================
# Vancomycin Continuous vs Intermittent Infusion: Systematic Review & Meta-Analysis
# R Code for Reproducibility
# Corresponding Author: Tao Tao (taotao2017@vip.163.com)
# ============================================================================

# ----------------------------- 0. Setup -----------------------------
output_dir <- file.path(getwd(), "output")
if (!dir.exists(output_dir)) dir.create(output_dir, recursive = TRUE)
setwd(output_dir)

# Required packages
packages <- c("meta", "metafor", "robvis", "ggplot2", "gridExtra")
for (pkg in packages) {
  if (!require(pkg, character.only = TRUE, quietly = TRUE)) {
    install.packages(pkg)
    library(pkg, character.only = TRUE)
  }
}

# ----------------------------- 1. Data Preparation -----------------------------
# 1.1 Nephrotoxicity (22 studies)
nephro_data <- data.frame(
  study = c("Schlobohm 2021", "Hong 2015", "Ingram 2009", "Tafelski 2015", 
            "Xu 2022", "Wu 2026", "Akers 2012", "Xiong 2023", "Li 2022",
            "Wysocki 2001", "Bissell 2020", "Vuagnat 2004", "Verrall 2012",
            "Ma 2020", "Gerard 2024", "Maluangnon 2022", "Roshan 2024",
            "Hutschala 2009", "Shakeraneh 2020", "Benefield 2023", 
            "Duszynska 2016", "Gilliam 2023"),
  year = c(2021, 2015, 2009, 2015, 2022, 2026, 2012, 2023, 2022,
           2001, 2020, 2004, 2012, 2020, 2024, 2022, 2024, 2009,
           2020, 2023, 2016, 2023),
  design = c("Retro", "Retro", "Retro", "Obs", "Prosp", "RCT", "Retro", "Retro", "Retro",
             "RCT", "Retro", "Prosp", "Retro", "Matched", "Matched", "Quasi", "RCT",
             "Retro", "Matched", "Retro", "Prosp", "Retro"),
  population = c("Burn", "Neurosurg", "OPAT", "Surgical ICU", "CVVH", "PICU", "Burn", "Neurosurg CNSI", "ICU",
                 "ICU", "Trauma ICU", "Osteomyelitis", "OPAT", "Mixed", "Neonatal", "ICU", "PICU",
                 "Cardiac ICU", "OPAT", "OPAT", "Non-MRSA", "MRSA bacteremia"),
  ci_events = c(7, 10, 13, 20, 0, 0, 20, 4, 0, 10, 16, 2, 40, 16, 1, 3, 1, 33, 5, 14, 5, 15),
  ci_total = c(30, 65, 112, 76, 23, 40, 90, 40, 32, 61, 75, 23, 188, 129, 29, 31, 33, 119, 74, 118, 21, 63),
  ii_events = c(14, 14, 25, 17, 1, 0, 24, 21, 0, 11, 32, 9, 56, 47, 3, 26, 1, 11, 14, 27, 8, 6),
  ii_total = c(30, 65, 55, 49, 28, 40, 81, 50, 44, 58, 75, 21, 188, 218, 47, 125, 35, 30, 74, 374, 21, 63)
)

# 1.2 Target Attainment (14 studies)
target_data <- data.frame(
  study = c("Schlobohm 2021", "Hong 2015", "Tafelski 2015", "Xu 2022", 
            "Wu 2026", "Akers 2012", "Xiong 2023", "Li 2022",
            "Wysocki 2001", "Bissell 2020", "Maluangnon 2022", "Roshan 2024",
            "Gilliam 2023", "Duszynska 2016"),
  year = c(2021, 2015, 2015, 2022, 2026, 2012, 2023, 2022,
           2001, 2020, 2022, 2024, 2023, 2016),
  population = c("Burn", "Neurosurg", "Surgical ICU", "CVVH", "PICU", "Burn", "Neurosurg CNSI", "ICU",
                 "ICU", "Trauma ICU", "ICU", "PICU", "MRSA bacteremia", "Non-MRSA"),
  ci_events = c(22, 26, 46, 37, 30, 27, 34, 19, 48, 45, 17, 27, 33, 15),
  ci_total = c(30, 65, 76, 23, 40, 90, 40, 32, 61, 75, 31, 33, 63, 21),
  ii_events = c(8, 14, 20, 11, 11, 18, 28, 18, 47, 30, 14, 8, 30, 9),
  ii_total = c(30, 65, 49, 28, 40, 81, 50, 44, 58, 75, 125, 35, 63, 21)
)

# 1.3 Clinical Efficacy (11 studies)
clinical_data <- data.frame(
  study = c("Xu 2022", "Wu 2026", "Wysocki 2001", "Verrall 2012", 
            "Ma 2020", "Gerard 2024", "Duszynska 2016", "Gilliam 2023",
            "Vuagnat 2004", "Ingram 2009", "Hong 2015"),
  year = c(2022, 2026, 2001, 2012, 2020, 2024, 2016, 2023, 2004, 2009, 2015),
  population = c("CVVH", "PICU", "ICU", "OPAT", "Mixed", "Neonatal", "Non-MRSA", "MRSA bacteremia",
                 "Osteomyelitis", "OPAT", "Neurosurg"),
  ci_events = c(13, 31, 48, 148, 62, 24, 17, 63, 21, 99, 55),
  ci_total = c(18, 40, 61, 188, 67, 29, 21, 63, 23, 112, 65),
  ii_events = c(8, 29, 47, 39, 58, 21, 17, 63, 19, 41, 52),
  ii_total = c(16, 40, 58, 56, 62, 47, 21, 63, 21, 55, 65)
)

# 1.4 Microbiological Clearance (6 studies)
micro_data <- data.frame(
  study = c("Xu 2022", "Wu 2026", "Gerard 2024", "Duszynska 2016",
            "Vuagnat 2004", "Hong 2015"),
  year = c(2022, 2026, 2024, 2016, 2004, 2015),
  population = c("CVVH", "PICU", "Neonatal", "Non-MRSA", "Osteomyelitis", "Neurosurg"),
  ci_events = c(15, 9, 24, 17, 21, 11),
  ci_total = c(18, 17, 29, 21, 23, 20),
  ii_events = c(12, 12, 21, 15, 19, 13),
  ii_total = c(16, 25, 47, 21, 21, 22)
)

# 1.5 Mortality (12 studies)
mortality_data <- data.frame(
  study = c("Schlobohm 2021", "Tafelski 2015", "Xu 2022", "Wu 2026",
            "Akers 2012", "Wysocki 2001", "Bissell 2020", "Verrall 2012",
            "Ma 2020", "Hutschala 2009", "Duszynska 2016", "Gilliam 2023"),
  year = c(2021, 2015, 2022, 2026, 2012, 2001, 2020, 2012,
           2020, 2009, 2016, 2023),
  population = c("Burn", "Surgical ICU", "CVVH", "PICU", "Burn", "ICU", "Trauma ICU", "OPAT",
                 "Mixed", "Cardiac ICU", "Non-MRSA", "MRSA bacteremia"),
  ci_events = c(7, 15, 5, 4, 29, 11, 7, 0, 2, 25, 0, 0),
  ci_total = c(30, 76, 23, 40, 90, 61, 75, 188, 141, 119, 21, 63),
  ii_events = c(5, 15, 5, 3, 17, 11, 13, 0, 4, 25, 0, 0),
  ii_total = c(30, 49, 28, 40, 81, 58, 75, 56, 142, 30, 21, 63)
)

# 1.6 Time to Therapeutic Target (6 studies)
time_data <- data.frame(
  study = c("Schlobohm 2021", "Hong 2015", "Tafelski 2015", "Bissell 2020",
            "Maluangnon 2022", "Gilliam 2023"),
  year = c(2021, 2015, 2015, 2020, 2022, 2023),
  ci_mean = c(3.90, 2.04, 3.0, 2.5, 2.0, 1.9),
  ci_sd = c(1.5, 1.2, 1.5, 1.4, 1.2, 1.1),
  ci_total = c(30, 65, 76, 75, 31, 63),
  ii_mean = c(5.22, 3.76, 4.0, 3.8, 2.5, 3.6),
  ii_sd = c(2.0, 1.8, 1.8, 2.7, 1.8, 2.1),
  ii_total = c(30, 65, 49, 75, 125, 63)
)

# ----------------------------- 2. Analysis Functions -----------------------------
analyze_binary <- function(data, outcome_name) {
  cat("\n--- Analyzing:", outcome_name, "---\n")
  
  meta_obj <- metabin(
    event.e = ci_events, n.e = ci_total,
    event.c = ii_events, n.c = ii_total,
    studlab = study, data = data,
    sm = "OR", method = "MH",
    common = TRUE, random = TRUE, prediction = TRUE,
    title = outcome_name
  )
  
  leftcols <- if ("population" %in% colnames(data)) {
    c("studlab", "year", "population")
  } else c("studlab", "year")
  
  # Forest plot
  pdf(paste0("Figure_", outcome_name, "_forest.pdf"), 
      width = 12, height = min(10, 0.8 * nrow(data)))
  forest(meta_obj, sortvar = year, leftcols = leftcols,
         label.e = "Continuous", label.c = "Intermittent",
         pooled.totals = TRUE,
         smlab = paste(outcome_name, "(OR, 95% CI)"),
         weight.study = "random", squaresize = 0.8,
         col.square = "darkblue", col.diamond = "darkred",
         col.diamond.lines = "darkred", col.predict = "darkgreen",
         print.tau2 = TRUE, print.I2 = TRUE, print.pval.Q = TRUE)
  dev.off()
  
  # Funnel plot
  pdf(paste0("Figure_", outcome_name, "_funnel.pdf"), width = 8, height = 8)
  funnel(meta_obj, xlim = c(0.05, 5), ylim = c(0, 1.5),
         contour = c(0.9, 0.95, 0.99),
         col.contour = c("darkgray", "gray", "lightgray"),
         main = paste("Funnel plot -", outcome_name))
  dev.off()
  
  # Egger's test
  egger <- tryCatch(metabias(meta_obj, method = "linreg"), error = function(e) NULL)
  if (!is.null(egger)) print(egger)
  
  # Sensitivity analysis
  if (nrow(data) >= 3) {
    sens <- metainf(meta_obj, pooled = "random")
    pdf(paste0("Figure_", outcome_name, "_sensitivity.pdf"), 
        width = 14, height = max(8, 0.9 * nrow(data)))
    forest(sens, leftcols = "studlab", leftlabs = "Study omitted",
           pooled.totals = TRUE, smlab = "Pooled OR after omitting each study",
           xlim = c(0.1, 2.0), spacing = 0.7, cex = 0.85)
    dev.off()
  }
  
  # Trim-and-fill
  tf <- tryCatch(trimfill(meta_obj), error = function(e) NULL)
  if (!is.null(tf)) {
    pdf(paste0("Figure_", outcome_name, "_trimfill_funnel.pdf"), width = 8, height = 8)
    funnel(tf, main = paste("Trim-and-fill funnel -", outcome_name))
    dev.off()
    sink(paste0("Trimfill_", outcome_name, ".txt"))
    print(summary(tf))
    sink()
  }
  
  return(meta_obj)
}

analyze_continuous <- function(data, outcome_name) {
  cat("\n--- Analyzing:", outcome_name, "---\n")
  
  meta_obj <- metacont(
    n.e = ci_total, mean.e = ci_mean, sd.e = ci_sd,
    n.c = ii_total, mean.c = ii_mean, sd.c = ii_sd,
    studlab = study, data = data,
    sm = "MD", common = TRUE, random = TRUE,
    title = outcome_name
  )
  
  pdf(paste0("Figure_", outcome_name, "_forest.pdf"), width = 12, height = 6)
  forest(meta_obj, sortvar = year, leftcols = c("studlab", "year"),
         pooled.totals = TRUE, smlab = paste(outcome_name, "(MD, 95% CI)"))
  dev.off()
  
  pdf(paste0("Figure_", outcome_name, "_funnel.pdf"), width = 8, height = 8)
  funnel(meta_obj, main = paste("Funnel plot -", outcome_name))
  dev.off()
  
  egger <- tryCatch(metabias(meta_obj, method = "linreg"), error = function(e) NULL)
  if (!is.null(egger)) print(egger)
  
  if (nrow(data) >= 3) {
    sens <- metainf(meta_obj, pooled = "random")
    pdf(paste0("Figure_", outcome_name, "_sensitivity.pdf"), width = 14, height = 6)
    forest(sens, leftcols = "studlab", leftlabs = "Study omitted",
           pooled.totals = TRUE, smlab = "Pooled MD after omitting each study",
           spacing = 0.7, cex = 0.85)
    dev.off()
  }
  
  tf <- tryCatch(trimfill(meta_obj), error = function(e) NULL)
  if (!is.null(tf)) {
    pdf(paste0("Figure_", outcome_name, "_trimfill_funnel.pdf"), width = 8, height = 8)
    funnel(tf, main = paste("Trim-and-fill funnel -", outcome_name))
    dev.off()
    sink(paste0("Trimfill_", outcome_name, ".txt"))
    print(summary(tf))
    sink()
  }
  
  return(meta_obj)
}

# ----------------------------- 3. Run Analyses -----------------------------
nephro_meta <- analyze_binary(nephro_data, "Nephrotoxicity")
target_meta <- analyze_binary(target_data, "Target_attainment")
clinical_meta <- analyze_binary(clinical_data, "Clinical_efficacy")
micro_meta <- analyze_binary(micro_data, "Microbiological_clearance")
mortality_meta <- analyze_binary(mortality_data, "Mortality")
time_meta <- analyze_continuous(time_data, "Time_to_target")

# ----------------------------- 4. Risk of Bias Assessment -----------------------------
# RCT (ROB2)
rob_rct <- data.frame(
  Study = c("Wu 2026", "Wysocki 2001", "Roshan 2024", "Chen 2015"),
  D1 = c("Low", "Low", "Low", "Some concerns"),
  D2 = c("Low", "Low", "Low", "Low"),
  D3 = c("Low", "Low", "Low", "Low"),
  D4 = c("Low", "Low", "Low", "Low"),
  D5 = c("Low", "Low", "Low", "Low"),
  D6 = c("Low", "Low", "Low", "Low"),
  D7 = c("Low", "Low", "Low", "Low"),
  Overall = c("Low", "Low", "Low", "Low")
)

pdf("Figure_ROB_traffic_RCT.pdf", width = 10, height = 6)
rob_traffic_light(rob_rct, tool = "ROB2", psize = 10, colour = "cochrane")
dev.off()

tryCatch({
  pdf("Figure_ROB_summary_RCT.pdf", width = 10, height = 6)
  rob_summary(rob_rct, tool = "ROB2")
  dev.off()
}, error = function(e) message("rob_summary RCT skipped: ", e$message))

# Observational (ROBINS-I)
rob_obs <- data.frame(
  Study = c("Schlobohm 2021", "Hong 2015", "Ingram 2009", "Xu 2022",
            "Akers 2012", "Bissell 2020", "Ma 2020", "Shakeraneh 2020",
            "Benefield 2023", "Gilliam 2023"),
  D1 = c("Low", "Low", "Low", "Low", "Moderate", "Low", "Low", "Low", "Low", "Low"),
  D2 = c("Moderate", "Low", "Moderate", "Low", "Moderate", "Moderate", "Low", "Low", "Moderate", "Low"),
  D3 = c("Low", "Low", "Low", "Low", "Low", "Low", "Low", "Low", "Low", "Low"),
  D4 = c("Low", "Low", "Low", "Low", "Low", "Low", "Low", "Low", "Low", "Low"),
  D5 = c("Low", "Low", "Low", "Low", "Low", "Low", "Low", "Low", "Low", "Low"),
  D6 = c("Low", "Low", "Low", "Low", "Low", "Low", "Low", "Low", "Low", "Low"),
  D7 = c("Low", "Low", "Low", "Low", "Low", "Low", "Low", "Low", "Low", "Low"),
  Overall = c("Moderate", "Low", "Moderate", "Low", "Moderate", "Moderate", "Low", "Low", "Moderate", "Low")
)

pdf("Figure_ROB_traffic_Cohort.pdf", width = 14, height = 8)
rob_traffic_light(rob_obs, tool = "ROBINS-I", psize = 10, colour = "cochrane")
dev.off()

tryCatch({
  pdf("Figure_ROB_summary_Cohort.pdf", width = 10, height = 8)
  rob_summary(rob_obs, tool = "ROBINS-I")
  dev.off()
}, error = function(e) message("rob_summary Cohort skipped: ", e$message))

# ----------------------------- 5. Publication Bias & Fail-safe N -----------------------------
fsn_nephro <- fsn(yi = nephro_meta$TE, vi = nephro_meta$seTE^2)
fsn_target <- fsn(yi = target_meta$TE, vi = target_meta$seTE^2)
fsn_clinical <- fsn(yi = clinical_meta$TE, vi = clinical_meta$seTE^2)
fsn_micro <- fsn(yi = micro_meta$TE, vi = micro_meta$seTE^2)
fsn_mortality <- fsn(yi = mortality_meta$TE, vi = mortality_meta$seTE^2)
fsn_time <- fsn(yi = time_meta$TE, vi = time_meta$seTE^2)

rank_test <- metabias(nephro_meta, method = "rank")

cat("\n--- Fail-safe N Results ---\n")
cat("Nephrotoxicity:", fsn_nephro$fsnum, "\n")
cat("Target attainment:", fsn_target$fsnum, "\n")
cat("Clinical efficacy:", fsn_clinical$fsnum, "\n")
cat("Microbiological clearance:", fsn_micro$fsnum, "\n")
cat("Mortality:", fsn_mortality$fsnum, "\n")
cat("Time to target:", fsn_time$fsnum, "\n")

# ----------------------------- 6. Output Tables -----------------------------
outcome_list <- c("Nephrotoxicity", "Target attainment", "Clinical efficacy", 
                  "Microbiological clearance", "Mortality", "Time to target")
meta_objects <- list(nephro_meta, target_meta, clinical_meta, micro_meta, mortality_meta, time_meta)

# Individual study results
for (i in seq_along(meta_objects)) {
  obj <- meta_objects[[i]]
  is_or <- outcome_list[i] != "Time to target"
  df <- data.frame(
    study = obj$studlab,
    effect = if (is_or) round(exp(obj$TE), 3) else round(obj$TE, 3),
    lower = if (is_or) round(exp(obj$lower), 3) else round(obj$lower, 3),
    upper = if (is_or) round(exp(obj$upper), 3) else round(obj$upper, 3),
    weight = round(obj$w.random, 2)
  )
  write.csv(df, paste0("Table_", outcome_list[i], "_studies.csv"), row.names = FALSE)
}

# Summary results
results <- data.frame(
  Outcome = outcome_list,
  N_studies = sapply(meta_objects, function(x) x$k),
  Effect = c(
    round(exp(nephro_meta$TE.random), 2),
    round(exp(target_meta$TE.random), 2),
    round(exp(clinical_meta$TE.random), 2),
    round(exp(micro_meta$TE.random), 2),
    round(exp(mortality_meta$TE.random), 2),
    round(time_meta$TE.random, 2)
  ),
  CI_lower = c(
    round(exp(nephro_meta$lower.random), 2),
    round(exp(target_meta$lower.random), 2),
    round(exp(clinical_meta$lower.random), 2),
    round(exp(micro_meta$lower.random), 2),
    round(exp(mortality_meta$lower.random), 2),
    round(time_meta$lower.random, 2)
  ),
  CI_upper = c(
    round(exp(nephro_meta$upper.random), 2),
    round(exp(target_meta$upper.random), 2),
    round(exp(clinical_meta$upper.random), 2),
    round(exp(micro_meta$upper.random), 2),
    round(exp(mortality_meta$upper.random), 2),
    round(time_meta$upper.random, 2)
  ),
  I2 = paste0(round(sapply(meta_objects, function(x) x$I2), 1), "%"),
  P_hetero = round(sapply(meta_objects, function(x) x$pval.Q), 3)
)
write.csv(results, "Table_Summary_results.csv", row.names = FALSE)

# Fail-safe N table
fsn_df <- data.frame(
  Outcome = outcome_list,
  Fail_safe_N = c(fsn_nephro$fsnum, fsn_target$fsnum, fsn_clinical$fsnum,
                  fsn_micro$fsnum, fsn_mortality$fsnum, fsn_time$fsnum)
)
write.csv(fsn_df, "Table_Fail_safe_N.csv", row.names = FALSE)

# ----------------------------- 7. Save Workspace & Report -----------------------------
save.image("vancomycin_meta_analysis.RData")

sink("Meta_analysis_report.txt")
cat("==================================================\n")
cat("Vancomycin CI vs II Meta-Analysis Report\n")
cat("Date:", date(), "\n")
cat("==================================================\n\n")

for (i in seq_along(meta_objects)) {
  cat("\n", i, ".", outcome_list[i], "\n")
  print(summary(meta_objects[[i]]))
  cat("\nFail-safe N:", c(fsn_nephro$fsnum, fsn_target$fsnum, fsn_clinical$fsnum,
                          fsn_micro$fsnum, fsn_mortality$fsnum, fsn_time$fsnum)[i], "\n")
}

cat("\n\n--- End of Report ---\n")
sink()

cat("\nAnalysis complete! Results saved to:", output_dir, "\n")
