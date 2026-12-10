# Step 1: reproduce the original analysis of D'Anselmo et al. (2019)
# (one-sample t-tests against chance, group t-test, by-subject and by-item ANOVAs)

source("R/00_load_data.R")
d  <- load_data()
de <- apply_exclusion(d)

chance <- 33.33  # the paper's chance level (100/3 gives slightly different t-values)

pct_by_participant <- function(df) {
  df %>% group_by(Participant, Group) %>%
    summarise(pct = mean(Accuracy) * 100, .groups = "drop")
}

one_sample <- function(df, label) {
  p  <- pct_by_participant(df)$pct
  tt <- t.test(p, mu = chance)
  cat(sprintf("%-10s M = %5.2f  t(%d) = %5.2f  p = %.4f\n",
              label, mean(p), tt$parameter, tt$statistic, tt$p.value))
}

cat("--- One-sample t-tests (with the paper's exclusions) ---\n")
one_sample(de, "Overall")
for (g in levels(de$Group))    one_sample(filter(de, Group == g), g)
for (l in levels(de$Language)) one_sample(filter(de, Language == l), l)
for (k in levels(de$Category)) one_sample(filter(de, Category == k), k)

cat("\n--- Same tests WITHOUT exclusions ---\n")
one_sample(d, "Overall")
for (l in levels(d$Language)) one_sample(filter(d, Language == l), l)

cat("\n--- Italian vs Polish ---\n")
p <- pct_by_participant(de)
print(t.test(pct ~ Group, data = p, var.equal = TRUE))

cat("\n--- ANOVA 1: subjects as random factor (per-subject cell means) ---\n")
cells <- de %>% group_by(Participant, Group, Language, Category) %>%
  summarise(pct = mean(Accuracy) * 100, .groups = "drop")
a1 <- aov(pct ~ Group + Participant %in% Group + Language * Category +
            Group:Language + Group:Category + Group:Language:Category, data = cells)
print(summary(a1))   # paper: Language F(3,2343)=6.873, Category F(2,2343)=13.846, LxC F(6,2343)=8.918

cat("\n--- ANOVA 2: by item (per-item, per-group accuracy) ---\n")
items <- de %>% group_by(Item, Group, Language, Category) %>%
  summarise(pct = mean(Accuracy) * 100, .groups = "drop")
print(summary(aov(pct ~ Group * Language * Category, data = items)))  # paper: Category F(2,206)=5.108, LxC F(6,206)=3.103
