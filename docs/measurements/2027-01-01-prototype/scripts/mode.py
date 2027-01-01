import sys,numpy as np
from an import load
v,dt=load(sys.argv[1]);k=max(1,int(15e-6/dt));j=v[k:]-v[:-k];T=j.max()*.6;i=np.flatnonzero((j[:-1]<T)&(j[1:]>=T));E=[i[0]]
for q in i[1:]:
    if q-E[-1]>50e-6/dt:E.append(q)
p=np.diff(np.array(E)*dt);f=1/p.mean();n=int(1/f/dt);body=np.mean([v[e-3*k] - v[e+8*k] for e in E[1:-1]]);print('%.2f Hz, p-p %.2f V, edge height %.2f V, rms %.3f V, mean %.3f V, cycle jitter %.1f us'%(f,np.ptp(v),abs(body),v.std(),v.mean(),p.std()*1e6))
