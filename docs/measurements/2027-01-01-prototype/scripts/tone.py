import sys,numpy as np
from an import load
v,dt=load(sys.argv[1]);f0=float(sys.argv[2]);print('p-p %.2f V'%np.ptp(v))
N=int(.4/dt);H=int(.25/dt);w=np.hanning(N)
for i in range(0,len(v)-N,H):
    x=v[i:i+N]-v[i:i+N].mean();S=abs(np.fft.rfft(x*w,2*N))**2;f=np.fft.rfftfreq(2*N,dt)
    A=lambda k:S[abs(f-k*f0)<max(8,k*f0*.02)].sum()**.5*k
    m=(f>4*f0*.97)&(f<4*f0*1.03);c0=(S[m]*f[m]).sum()/S[m].sum()/4
    hi=np.sqrt(np.mean([A(k)**2 for k in range(8,20)]));g=A(1)/hi
    off=(1/g**2-1)**.5 if g<1 else 0
    print('%4.1fs pitch %.1f rms %.2f V  bass (fundamental vs highs) %.2f -> filter at %.2f x pitch'%(i*dt,c0,x.std(),g,off))
