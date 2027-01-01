import sys,numpy as np
from an import load
v,dt=load(sys.argv[1]);print('window %.1f s p-p %.2f V rms %.2f clipped %d'%(len(v)*dt,np.ptp(v),v.std(),((v==v.max())|(v==v.min())).sum()))
n=len(v);S=abs(np.fft.rfft((v-v.mean())*np.hanning(n),4*n))*4/n;f=np.fft.rfftfreq(4*n,dt)
lo,hi=float(sys.argv[2]),float(sys.argv[3]);m=(f>lo)&(f<hi);F,A=f[m],S[m]
pk=[(F[i],A[i]) for i in range(1,len(A)-1) if A[i]>A[i-1] and A[i]>=A[i+1] and A[i]>A.max()*.12]
c=np.array([p[0] for p in pk]);print('lines:',' '.join('%.2f(%.2fV)'%p for p in pk))
if len(c)==7:
    f0=c[3];T=np.array([-1440,-824,-128,0,128,816,1408])/128
    g=((c-f0)*T).sum()/(T*T).sum()/f0;print('centre %.2f Hz, detune factor %.5f (full = 0.00529), expected:'%(f0,g),' '.join('%.2f'%(f0*(1+t*.00529)) for t in T))
