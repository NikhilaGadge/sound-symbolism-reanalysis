# Loads the trial-level data (data/Dataset.xlsx, not included in this repository).
import pandas as pd, numpy as np
def load(path):
    raw=pd.read_excel(path,'Dataset')
    d=raw.iloc[:,:7].copy(); d.columns=['N','Group','Trial','Category','Language','Correct','Acc']
    d['A']=d.Acc.fillna(0).astype(int)   # ITA codes wrong as blank, POL as 0
    st=raw.iloc[:120,8].rename('Stim'); d['Stim']=d.Trial.map(dict(zip(range(1,121),st)))
    return d

EXCL={'ITA':['f-morale','f-stirare','t-stella','t-seno','s-pesce'],
      'POL':['f-morale','f-divertente','g-andare','g-violento','g-uccidere']}

def select(d, which='all'):
    """which='all' -> every trial; 'excl' -> the paper's (reconstructed) exclusions"""
    if which=='all': return d
    mask=pd.Series(False,index=d.index)
    for g,ws in EXCL.items(): mask|=(d.Group==g)&d.Stim.isin(ws)
    return d[~mask]
