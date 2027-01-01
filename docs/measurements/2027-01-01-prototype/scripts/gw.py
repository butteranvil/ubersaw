import sys,numpy as np
from an import load
g,dt=load(sys.argv[1]+'_2.bin');t=g>2;up=np.flatnonzero(~t[:-1]&t[1:]);dn=np.flatnonzero(t[:-1]&~t[1:])
w=[(dn[dn>u][0]-u)*dt*1e3 for u in up if (dn>u).any()]
print('triggers',len(up),'every %.3f s'%(np.diff(up).mean()*dt if len(up)>1 else 0),'width ms',np.round(w,3),'high %.2f V'%np.median(g[t]))
