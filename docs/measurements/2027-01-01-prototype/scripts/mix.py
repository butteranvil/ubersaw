import sys,numpy as np
from an import load
v,dt=load(sys.argv[1]);f0=float(sys.argv[2]);print('p-p %.2f V'%np.ptp(v))
N=int(.5/dt);H=int(.25/dt);w=np.hanning(N)
for i in range(0,len(v)-N,H):
    x=v[i:i+N]-v[i:i+N].mean();S=abs(np.fft.rfft(x*w,2*N))**2;f=np.fft.rfftfreq(2*N,dt)
    m=(f>4*f0*.97)&(f<4*f0*1.03);c0=(S[m]*f[m]).sum()/S[m].sum()/4
    r=[]
    for k in range(14,22):
        d=f-k*c0;c=S[abs(d)<k*.3].sum();s=S[(abs(d)>=k*.45)&(abs(d)<k*1.8)].sum();r.append(s/c)
    r=np.median(r);print('%4.1fs pitch %.1f  rms %.2f V  sides/centre %.2f  four outer saws at about %.2f of the centre'%(i*dt,c0,x.std(),r,(r/4)**.5))
