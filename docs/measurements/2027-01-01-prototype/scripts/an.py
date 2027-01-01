import sys,re,numpy as np
def load(f):
    b=open(f,'rb').read();i=b.index(b'#');nd=int(b[i+1:i+2]);n=int(b[i+2:i+2+nd]);raw=np.frombuffer(b[i+2+nd:i+2+nd+n],np.uint8).astype(float)
    L=b[:i].decode('latin1').split('\n');h=[l for l in L if l.count(',')==3][-1].split(',');nums=[l for l in L if l and ',' not in l]
    yi,yo=float(nums[-2]),float(nums[-1]);t0,t1=float(h[0]),float(h[1]);return raw*yi+yo,(t1-t0)/(len(raw)-1)
def pitch(x,dt,lo=15,hi=12000):
    x=x-x.mean();n=len(x);F=np.fft.rfft(x*np.hanning(n),4*n);r=np.fft.irfft(abs(F)**2);w=np.fft.irfft(abs(np.fft.rfft(np.hanning(n),4*n))**2)
    a=int(1/hi/dt);b=min(int(1/lo/dt),n//2);r=r[:b]/np.maximum(w[:b],w[0]*1e-3)
    # skip the first slope, then first strong peak
    k=a
    while k<b-1 and r[k]>0.5*r[0]:k+=1
    if k>=b-2:return 0
    m=r[k:b].max();c=[i for i in range(k+1,b-1) if r[i]>.85*m and r[i]>=r[i-1] and r[i]>=r[i+1]]
    return 1/(c[0]*dt) if c else 0
if __name__=='__main__':
    v,dt=load(sys.argv[1]);print('samples',len(v),'dt %.2e'%dt,'window %.2f s'%(len(v)*dt),'p-p %.2f'%(v.max()-v.min()),'clipped %d'%((v>=v.max()).sum()))
    N=int(0.04/dt);out=[]
    for i in range(0,len(v)-N,N):
        out.append((i*dt,pitch(v[i:i+N],dt),np.ptp(v[i:i+N])))
    print(' '.join('%.0f'%f for _,f,_ in out));p=np.array([f for _,f,_ in out if f>0]);print('pitch min %.1f max %.1f median %.1f'%(p.min(),p.max(),np.median(p)),'span %.1f semitones'%(12*np.log2(p.max()/p.min())))
