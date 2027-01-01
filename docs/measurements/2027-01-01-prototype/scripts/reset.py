import sys,numpy as np
from an import load
a,dt=load(sys.argv[1]+'_1.bin');g,_=load(sys.argv[1]+'_2.bin');t=g>2
up=np.flatnonzero(~t[:-1]&t[1:]);dn=np.flatnonzero(t[:-1]&~t[1:]);T=1/203.06;n=int(round(T/dt))
def c(i,lag=0):
    i+=int(lag/dt);return np.corrcoef(a[i-n:i],a[i:i+n])[0,1] if i-n>=0 and i+n<len(a) else np.nan
print('same shape one cycle later (1 = unchanged)');print('at gate up  ',np.round([c(i,.0003) for i in up],2));print('at gate down',np.round([c(i,.0003) for i in dn],2));print('in between  ',np.round([c((p+q)//2) for p,q in zip(up,up[1:])],2))
L=np.arange(-.002,.003,.00005);m=[np.nanmean([abs(1-c(i,l)) for i in up]) for l in L];print('change starts within ms of the gate:',[(round(l*1e3,2),round(x,2)) for l,x in zip(L,m)][::10])
