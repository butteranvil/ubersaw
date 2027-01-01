import sys,numpy as np
from an import load
v,dt=load(sys.argv[1]);n=len(v);S=abs(np.fft.rfft((v-v.mean())*np.hanning(n),4*n));f=np.fft.rfftfreq(4*n,dt)
m=(f>150)&(f<300);f1=f[m][S[m].argmax()];print('p-p %.2f V, rms %.2f, fundamental %.2f Hz'%(np.ptp(v),v.std(),f1))
for K in(30,45,60):
    m=abs(f-K*f1)<12;F,A=f[m],S[m];pk=[F[i] for i in range(1,len(A)-1) if A[i]>A[i-1] and A[i]>=A[i+1] and A[i]>A.max()*.25]
    w=(max(pk)-min(pk))/K;print('harmonic %d lines at'%K,np.round(np.array(pk)/K,3),'spread %.3f Hz -> one full beat in %.0f s'%(w,1/w if w else 0))
q=[v[int(s/dt):int((s+.01)/dt)] for s in(0,2,4,5.9)];print('height at 0, 2, 4, 5.9 s:',[round(float(np.ptp(x)),2) for x in q])
