#!/usr/bin/env Rscript

library(lme4)

dir   <- path.expand("dir")
files <- c(sweetspot = "LOPO_sweetspot_predictions_allentries.csv",
           fibre     = "LOPO_FF_FOCUS_predictions_allentries.csv")

results <- NULL
for (model in names(files)) {
  d <- read.csv(file.path(dir, files[[model]]))
  d <- d[!is.na(d$predicted), ]
  d$score     <- as.numeric(scale(d$predicted))
  d$amplitude <- factor(d$amp)
  d$contact   <- factor(d$contactID)

  # LOPO score alone
  null_only  <- lmer(observed ~ 1     + (1 | contact), d, REML = FALSE)
  score_only <- lmer(observed ~ score + (1 | contact), d, REML = FALSE)
  lr <- anova(null_only, score_only)
  ci <- confint(score_only, parm = "score", method = "profile", quiet = TRUE)
  results <- rbind(results, data.frame(model, test = "score_alone",
    beta = fixef(score_only)[["score"]], lo = ci[1], hi = ci[2],
    chi2 = lr$Chisq[2], p = lr$`Pr(>Chisq)`[2], n = nobs(score_only)))

  # LOPO score + amplitude
  amp_only       <- lmer(observed ~ amplitude         + (1 | contact), d, REML = FALSE)
  amp_plus_score <- lmer(observed ~ amplitude + score + (1 | contact), d, REML = FALSE)
  lr <- anova(amp_only, amp_plus_score)
  ci <- confint(amp_plus_score, parm = "score", method = "profile", quiet = TRUE)
  results <- rbind(results, data.frame(model, test = "score_plus_amp",
    beta = fixef(amp_plus_score)[["score"]], lo = ci[1], hi = ci[2],
    chi2 = lr$Chisq[2], p = lr$`Pr(>Chisq)`[2], n = nobs(amp_plus_score)))
}
print(results, digits = 3, row.names = FALSE)
write.csv(results, file.path(dir, "cv_lme_results.csv"), row.names = FALSE)