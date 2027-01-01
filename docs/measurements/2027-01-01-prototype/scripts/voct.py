import sys,numpy as np
from an import load
v,dt=load(sys.argv[1]);k=max(1,int(15e-6/dt));j=v[k:]-v[:-k];T=j.max()*.6
i=np.flatnonzero((j[:-1]<T)&(j[1:]>=T));E=[i[0]]
for q in i[1:]:
    if q-E[-1]>50e-6/dt:E.append(q)
E=np.array(E)*dt;p=np.diff(E);med=np.median(p);ok=abs(p/med-1)<.1
f=1/p[ok].mean();n=len(E);fs=1/p[ok]
g=[1/np.diff(E[a:a+max(2,n//20)]).mean() for a in range(0,n-max(2,n//20),max(1,n//20))]
print('%.3f Hz  (%d cycles, %d odd, slow drift %.1f cents, source of truth: %.2f semitones)  p-p %.2f V'%(f,n-1,(~ok).sum(),1200*np.log2(max(g)/min(g)),69+12*np.log2(f/440),np.ptp(v)))
