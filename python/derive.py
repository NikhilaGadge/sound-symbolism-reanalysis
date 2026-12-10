import numpy as np, pandas as pd
def derive(idata):
    p=idata.posterior; g=lambda k: p[k].values.reshape(-1)
    I=g('Intercept'); L={k:g('L_'+k) for k in ['Fin','Jap','Swa']}; L['Tam']=-(L['Fin']+L['Jap']+L['Swa'])
    C={k:g('C_'+k) for k in ['Verb','Noun']}; C['Adj']=-(C['Verb']+C['Noun'])
    pct=lambda x: 100/(1+np.exp(-(np.log(0.5)+x)))
    rows=[]
    def add(name,x,scale='pct'):
        v=pct(x) if scale=='pct' else x
        rows.append((name,np.mean(v),*np.percentile(v,[2.5,97.5]),np.mean(x>0)))
    add('Overall',I)
    for k,v in L.items(): add('Lang '+k,I+v)
    for k,v in C.items(): add('Cat '+k,I+v)
    for a,b in [('Fin','Jap'),('Fin','Swa'),('Fin','Tam'),('Jap','Swa'),('Jap','Tam'),('Swa','Tam')]:
        add(f'diff {a}-{b} (logit)',L[a]-L[b],'logit')
    grp=g('grp'); add('POL-ITA (logit)',grp,'logit')
    out=pd.DataFrame(rows,columns=['quantity','mean','lo95','hi95','P(>0 / >chance)']).round(3)
    rope=np.mean(np.abs(grp)<0.1)
    return out, rope
