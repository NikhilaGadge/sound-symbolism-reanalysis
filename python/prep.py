import pandas as pd, numpy as np
def prep(df):
    d=df.copy()
    d['Item']=d.Stim
    d['grp']=np.where(d.Group=='POL',0.5,-0.5)          # Group, centred
    d['trial_z']=(d.Trial-d.Trial.mean())/d.Trial.std()
    d['off']=np.log(0.5)                                # logit(1/3): chance level
    # sum (effect) coding so the intercept = average across languages & categories
    for L in ['Fin','Jap','Swa']: d['L_'+L]=np.where(d.Language==L,1,np.where(d.Language=='Tam',-1,0))
    for C in ['Verb','Noun']: d['C_'+C]=np.where(d.Category==C,1,np.where(d.Category=='Adj',-1,0))
    for L in ['Fin','Jap','Swa']:
        for C in ['Verb','Noun']: d[f'LC_{L}_{C}']=d['L_'+L]*d['C_'+C]
    return d
