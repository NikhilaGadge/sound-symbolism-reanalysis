# Load and clean the trial-level data of D'Anselmo et al. (2019).
# The dataset itself is NOT part of this repository (shared privately by the
# authors for this term paper). Put the Excel file into data/ yourself:
#   data/Dataset.xlsx

library(readxl)
library(dplyr)

load_data <- function(path = "data/Dataset.xlsx") {
  raw <- read_excel(path, sheet = "Dataset")
  d <- raw[, 1:7]
  names(d) <- c("N", "Group", "Trial", "Category", "Language", "Correct", "Acc")

  # Stimulus list (columns I-L) is in trial order; trial order is the same
  # for every participant, so Trial identifies the word.
  stim <- raw$Stimulus[1:120]

  d %>%
    mutate(
      Accuracy    = ifelse(is.na(Acc), 0L, as.integer(Acc)),  # ITA codes wrong as blank, POL as 0
      Item        = stim[Trial],
      Participant = factor(N),
      Group       = factor(Group, levels = c("ITA", "POL")),
      Language    = factor(Language, levels = c("Fin", "Jap", "Swa", "Tam")),
      Category    = factor(Category, levels = c("Verb", "Noun", "Adj"))
    )
}

# The 5 words per group that the paper excluded (reconstructed: the most
# extreme words by accuracy; with them all t-tests reproduce exactly).
excluded <- list(
  ITA = c("f-morale", "f-stirare", "t-stella", "t-seno", "s-pesce"),
  POL = c("f-morale", "f-divertente", "g-andare", "g-violento", "g-uccidere")
)

apply_exclusion <- function(d) {
  d %>% filter(!((Group == "ITA" & Item %in% excluded$ITA) |
                 (Group == "POL" & Item %in% excluded$POL)))
}
