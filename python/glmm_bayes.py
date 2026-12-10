# Python prototype of the GLMM (Bayesian, Bambi/PyMC). The term paper uses R (see R/).
# Usage: python python/glmm_bayes.py all|excl   (expects data/Dataset.xlsx, not in repo)
import sys; sys.path.insert(0,'python')
import pandas as pd, numpy as np, bambi as bmb, arviz as az
from prep import prep
from load import load, select
from derive import derive
which=sys.argv[1]
d=prep(select(load('data/Dataset.xlsx'),which))
LC=' + '.join(c for c in d.columns if c.startswith(('L_','C_','LC_')))
f=f'A ~ {LC} + grp + trial_z + offset(off) + (1|N) + (1 + grp|Item)'
m=bmb.Model(f,d,family='bernoulli')
idata=m.fit(draws=1000,tune=1500,chains=4,cores=2,random_seed=1,target_accept=0.9)
s=az.summary(idata,ci_prob=0.95,round_to=3); print(s[~s.index.str.contains(r'\[')].to_string())
out,rope=derive(idata); print(out.to_string()); print('P(|POL-ITA| < 0.1 logit) =',round(rope,3))
