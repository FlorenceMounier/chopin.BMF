"""Diagnostic indépendant des CSV archivés (pas une réexécution R).
Usage: python audit_chopin_BMF_comparaison.py chemin/chopin.data chemin/chopin.BMF dossier_sortie
Requires pandas and numpy. Original inputs are read only.
"""
import sys
from pathlib import Path
import pandas as pd
import numpy as np
p=Path(sys.argv[1])/'archive-data/tables'
r=Path(sys.argv[2])/'results'
out=Path(sys.argv[3]); out.mkdir(parents=True,exist_ok=True)
C=pd.read_csv(p/'contaminant_concentrations.csv')
S=pd.read_csv(p/'soles_samples.csv')
B=pd.read_csv(p/'benthos_samples.csv')
k=['matrix','sample_TAG','sample_type']
old=pd.read_csv(r/'bmf_compare.csv').rename(columns={'compound_name':'compound'})
w=pd.read_csv(r/'prop_diet.csv')
M=pd.concat([S[(S['class']=='G0')&(S.season=='autumn')],B])
H=C.merge(M,on=k,validate='many_to_one',suffixes=('','_meta'))
assert len(H)==len(M)*52
H['compartment']=H.matrix.map({'sole':'sole','benthos':'prey'})
a=H.groupby(['family','compound','compartment']).agg(n_records=('compound','size'), n_missing=('censored',lambda x:x.isna().sum()),n_censored=('censored',lambda x:(x==True).sum()),n_estimated=('estimated',lambda x:(x==True).sum())).reset_index()
a['n_available']=a.n_records-a.n_missing
a['pct_censored']=100*a.n_censored/a.n_available
a.to_csv(out/'audit_censure.csv',index=False)
wide=a.pivot(index=['family','compound'],columns='compartment',values='pct_censored')
wide['retained']=wide.notna().all(axis=1)&((wide.max(axis=1)<80)|(wide.index.get_level_values(0)=='HBCDD'))
wide.to_csv(out/'audit_selection.csv')
selected=wide[wide.retained].reset_index()[['family','compound']]
H=H[H.censored.notna()].merge(selected,on=['family','compound'],validate='many_to_one')
H['target_unit']=np.where(H.family=='PFAS','ng_gdw','ng_glw')
assert H.loc[H.target_unit=='ng_glw','lip_dw_percent'].between(0,100,inclusive='right').all()
H['factor']=np.where(H.target_unit=='ng_glw',100/H.lip_dw_percent,1)
H['Phylum']=H.taxa.map({'Polychaetes':'Annelida','Crustaceans':'Arthropoda','Bivalves':'Mollusca'})
assert H.loc[H.matrix=='benthos','Phylum'].notna().all()
res=[]
for scenario,f in [('zero',0),('loq_half',.5),('loq',1)]:
 H['value']=np.where(H.censored==True,H.loq*f,H.concentration)*H.factor
 keys=['family','compound','target_unit']
 s=H[H.matrix=='sole'].groupby(keys).value.agg(c_sole='mean',n_sole='size')
 b=H[H.matrix=='benthos'].groupby(keys+['species','Phylum']).value.mean().reset_index().groupby(keys+['Phylum']).value.mean().reset_index().merge(w,on='Phylum',validate='many_to_one')
 for method,col in [('equal',None),('numeric','p_numeric_phylum'),('biomass','p_biomass_phylum')]:
  b['weight']=1 if col is None else b[col]
  b['ws']=b.weight*b.value
  q=b.groupby(keys)[['ws','weight']].sum()
  q['c_diet']=q.ws/q.weight
  q=q.join(s)
  q['bmf']=q.c_sole/q.c_diet.where(q.c_diet>0)
  q['scenario']=scenario
  q['diet_method']=method
  res.append(q.reset_index())
new=pd.concat(res).rename(columns={'target_unit':'unit'})
m=new.merge(old,on=['family','compound','unit','scenario','diet_method'],suffixes=('_new','_old'),validate='one_to_one',how='outer',indicator=True)
m['bmf_delta']=m.bmf_new-m.bmf_old
m['bmf_changed']=~np.isclose(m.bmf_new,m.bmf_old,rtol=1e-8,atol=1e-12,equal_nan=True)
m['threshold_change']=m.bmf_new.notna()&m.bmf_old.notna()&((m.bmf_new>1)!=(m.bmf_old>1))
# Only scenarios intended for this diagnostic; MLE never recalculated here.
m=m[m.scenario.isin(['zero','loq_half','loq'])]
m.to_csv(out/'audit_bmf_LB_MB_UB.csv',index=False)
print('Rows:',len(m),'matched:',sum(m._merge=='both'),'changed:',sum(m.bmf_changed))
print(m[m.threshold_change][['family','compound','scenario','diet_method','bmf_old','bmf_new']].to_string(index=False))
print(m.groupby(['family','scenario']).bmf_changed.agg(['size','sum']).to_string())
