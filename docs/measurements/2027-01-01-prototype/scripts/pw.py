import sys,numpy as np
from an import load
def edges(g,lo=.85,hi=1.15):
    z=np.where(g>hi,1,np.where(g<lo,0,-1));k=np.flatnonzero(z>=0);t=z[k[np.maximum(np.searchsorted(k,np.arange(len(z)),'right')-1,0)]]==1
    return np.flatnonzero(~t[:-1]&t[1:]),np.flatnonzero(t[:-1]&~t[1:])
# slopes from the detailed capture
g,dt=load('z1_2.bin');s=np.convolve(g,np.ones(100)/100,'same');up,dn=edges(s);S=[]
for u in up:
    d=dn[dn>u]
    if len(d) and u>3000:
        a=s[u:u+int(2.5e-6/dt)];e=s[d[0]-int(2.5e-6/dt):d[0]];x=np.arange(len(a))*dt*1e6
        S.append((np.polyfit(x,a,1)[0],-np.polyfit(x,e,1)[0],s[u:d[0]].max()))
su,sd,vp=np.mean(S,0)
if __name__=='__main__':
    print('slopes %.3f up, %.3f down V/us, peak %.2f V'%(su,sd,vp))
    for n_ in sys.argv[1:]:
        g,dt=load(n_+'_2.bin');up,dn=edges(g);w=[]
        for u in up:
            d=dn[dn>u]
            if len(d):
                W=(d[0]-u)*dt*1e6
                # height reached follows from the width: W = on - 1/su + (V-1)/sd, V = min(on*su, 4.92)
                on=(W+1/su+1/sd)/(1+su/sd)
                if on*su>4.92:on=W+1/su-3.92/sd
                w.append(on)
        w=np.array(w);P=(np.diff(up)*dt*1e6).mean();print('%s: %d blocks, period %.2f us, busy mean %.2f us = %.1f%%, longest %.2f us = %.1f%%'%(n_,len(up),P,w.mean(),w.mean()/P*100,w.max(),w.max()/P*100))
