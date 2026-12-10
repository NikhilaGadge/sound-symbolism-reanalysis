# Step 3: Bayesian version of the GLMM (brms) to evaluate the claim
# "Italian and Polish listeners do not differ" with a region of
# practical equivalence (ROPE) instead of a non-significant p-value.

source("R/00_load_data.R")
library(brms)

d <- load_data() %>%
  mutate(trial_z = as.numeric(scale(Trial)),
         grp     = ifelse(Group == "POL", 0.5, -0.5),
         off     = qlogis(1/3))
contrasts(d$Language) <- contr.sum(4)
contrasts(d$Category) <- contr.sum(3)

m_bayes <- brm(
  Accuracy ~ Language * Category + grp + trial_z + offset(off) +
    (1 | Participant) + (1 + grp | Item),
  family = bernoulli(), data = d,
  prior = c(prior(normal(0, 1), class = b),
            prior(normal(0, 1), class = Intercept),
            prior(exponential(2), class = sd)),
  chains = 4, cores = 4, iter = 2000, seed = 1
)
summary(m_bayes)

# ROPE for the group difference: +/- 0.1 log-odds (about +/- 2 percentage
# points around 35 %). Adjust and justify this choice in the paper.
library(bayestestR)
rope(m_bayes, parameters = "b_grp", range = c(-0.1, 0.1), ci = 0.95)
