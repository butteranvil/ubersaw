import sys,numpy as np
from an import load
g,dt=load(sys.argv[1]+'_2.bin');a,_=load(sys.argv[1]+'_1.bin');t=(g>2)
up=np.flatnonzero(~t[:-1]&t[1:]);dn=np.flatnonzero(t[:-1]&~t[1:])
print('dt %.1e, gate low %.2f V, high %.2f V'%(dt,np.median(g[~t]) if (~t).any() else 9,np.median(g[t]) if t.any() else 0),'rises at',(up*dt).round(3),'falls at',(dn*dt).round(3))
