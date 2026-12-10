# Sound symbolism re-analysis: D'Anselmo et al. (2019)

Term paper (3 CP, Linear Models, Ruhr-Universität Bochum) by Nikhila Gadge.

Re-analysis of:

> D'Anselmo, A., Prete, G., Zdybek, P., Tommasi, L., & Brancucci, A. (2019).
> Guessing meaning from word sounds of unfamiliar languages: A cross-cultural
> sound symbolism study. *Frontiers in Psychology, 10*, 593.
> https://doi.org/10.3389/fpsyg.2019.00593

The paper is included in [`paper/`](paper/) under its CC BY 4.0 licence.

## Research questions

The original study analysed percentages with t-tests and ANOVAs. This project asks
whether its three conclusions hold up under a logistic mixed-effects model with
crossed random effects for participants and words:

1. Do listeners guess word meanings better than chance (33.3 %)?
2. Do the four languages (Finnish, Japanese, Swahili, Tamil) and the three word
   categories really differ, beyond the effect of a few individual words?
3. Is there evidence that Italian and Polish listeners perform *equally*
   (rather than just "no significant difference")?

## Steps

1. **Replication** of the original analysis — [`R/01_replicate_paper.R`](R/01_replicate_paper.R),
   [`python/replicate.py`](python/replicate.py).
   All one-sample t-tests reproduce exactly, using a chance level of 33.33 and the
   five excluded words per group reconstructed from the data (see
   [`R/00_load_data.R`](R/00_load_data.R)); the ANOVAs reproduce to within rounding.
2. **GLMM** (frequentist, `lme4`) — [`R/02_glmm.R`](R/02_glmm.R).
3. **Bayesian GLMM** (`brms`) with a region of practical equivalence for the group
   difference — [`R/03_bayes.R`](R/03_bayes.R); Python prototype in
   [`python/glmm_bayes.py`](python/glmm_bayes.py).

## Data

The trial-level dataset was kindly shared by the authors for this term paper and is
**not** included in this repository. To run the scripts, place it at
`data/Dataset.xlsx` (the `data/` folder is git-ignored).
