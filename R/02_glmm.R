# Step 2: re-analysis with a logistic mixed-effects model (GLMM)
# crossed random effects for participants and words, chance level as offset.

source("R/00_load_data.R")
library(lme4)

d <- load_data() %>%
  mutate(trial_z = as.numeric(scale(Trial)),
         grp     = ifelse(Group == "POL", 0.5, -0.5))

# Sum (effect) coding: the intercept is the average over languages and
# categories, measured against chance because of the offset.
contrasts(d$Language) <- contr.sum(4)
contrasts(d$Category) <- contr.sum(3)

m_full <- glmer(
  Accuracy ~ Language * Category + grp + trial_z +
    (1 | Participant) + (1 + grp | Item),
  offset = rep(qlogis(1/3), nrow(d)),
  family = binomial, data = d,
  control = glmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5))
)
summary(m_full)

# Q1: better than chance?  -> Intercept (log-odds above chance)
# Q2: do languages / categories differ? -> likelihood-ratio tests
m_noLC  <- update(m_full, . ~ . - Language:Category)
m_noL   <- update(m_noLC, . ~ . - Language)
m_noC   <- update(m_noLC, . ~ . - Category)
anova(m_noLC, m_full)   # Language x Category
anova(m_noL,  m_noLC)   # Language
anova(m_noC,  m_noLC)   # Category

# Per-language estimated accuracy vs chance
library(emmeans)
emm <- emmeans(m_full, ~ Language, type = "response", offset = qlogis(1/3))
summary(emm, infer = TRUE)

# Q3: Italian vs Polish -> grp coefficient; equivalence: see 03_bayes.R
