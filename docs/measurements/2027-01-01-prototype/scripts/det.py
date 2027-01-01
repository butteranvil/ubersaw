import sys,numpy as np
from an import load
v,dt=load(sys.argv[1]);f0=float(sys.argv[2]) if len(sys.argv)>2 else 244.;K=4
print('samples',len(v),'window %.1f s'%(len(v)*dt),'p-p %.2f V'%np.ptp(v))
N=int(.3/dt);H=int(.2/dt);w=np.hanning(N)
for i in range(0,len(v)-N,H):
    x=v[i:i+N]-v[i:i+N].mean();S=abs(np.fft.rfft(x*w,2*N));f=np.fft.rfftfreq(2*N,dt)
    def band(k):
        m=(f>k*f0*.9)&(f<k*f0*1.1);return f[m],S[m]
    fb,s=band(K);on=fb[s>s.max()*.15];lo,hi=on.min()/K,on.max()/K
    lowE=np.sqrt((S[(f>f0*.9)&(f<f0*1.1)]**2).sum()/(S[(f>f0*.9)&(f<8000)]**2).sum())
    print('%4.1fs  lines %.1f..%.1f Hz (spread %4.1f) centre %.1f  rms %.2f V  fundamental share %.2f'%(i*dt,lo,hi,hi-lo,(lo+hi)/2,x.std(),lowE))
