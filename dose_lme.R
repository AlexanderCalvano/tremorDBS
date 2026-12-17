# LME to assess the dose effect on rest tremor

library(lmerTest) 
library(emmeans)

d <- read.csv("allsubjects_restingtremor.csv")

d <- subset(d, amp >= 0.5 & amp <= 3)

d$ln_rms    <- log(d$rms)
d$amp       <- factor(d$amp) 
d$hemi      <- factor(d$hemi)
d$patient   <- factor(d$subnum)
d$electrode <- factor(paste(d$patient, d$hemi))
d$contact   <- factor(paste(d$patient, d$hemi, d$contact))

# ----model-------
options(contrasts = c("contr.sum", "contr.poly"))              
model <- lmer(ln_rms ~ amp * hemi + (1 | patient) + (1 | electrode) + (1 | contact), data = d)

library(car)
Anova(model, type = 3)

emm_options(lmer.df = "satterthwaite")

steps <- contrast(emmeans(model, ~ amp), "consec", adjust = "holm")
steps

# ---- Model diagnostics ----

print(isSingular(model))
print(VarCorr(model))

pdf("~/Downloads/model_diagnostics.pdf", width = 8, height = 6)

plot(model)

qqnorm(resid(model))
qqline(resid(model), col = "red")

print(emmip(model, hemi ~ amp, CIs = TRUE))

dev.off()