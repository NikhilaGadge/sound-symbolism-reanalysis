# Reproduces the one-sample t-tests of D'Anselmo et al. (2019).
# Usage: python python/replicate.py   (expects data/Dataset.xlsx, not in repo)
import sys; sys.path.insert(0,'python')
import numpy as np
from scipy import stats
from load import load, select
d=load('data/Dataset.xlsx'); de=select(d,'excl')
def t(df,label,mu=33.33):
    p=df.groupby('N').A.mean()*100; r=stats.ttest_1samp(p,mu)
    print(f'{label:10s} M={p.mean():6.2f} t({len(p)-1})={r.statistic:5.2f} p={r.pvalue:.4f}')
for name,df in [('with exclusions',de),('all items',d)]:
    print('==',name); t(df,'Overall')
    for g in ['ITA','POL']: t(df[df.Group==g],g)
    for L in ['Fin','Jap','Swa','Tam']: t(df[df.Language==L],L)
    for C in ['Verb','Noun','Adj']: t(df[df.Category==C],C)
