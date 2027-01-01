# SCOPE = address of the scope
# cap2.sh base timescale wait : one shot, both channels
( printf 'STOP\nFORM UINT,8\nTIM:SCAL %s\nCHAN1:DATA:POIN DMAX\nCHAN2:DATA:POIN DMAX\nSING;*OPC?\n' $2; sleep $3; for c in 1 2; do printf 'CHAN%d:DATA:HEAD?\n' $c; sleep .3; printf 'CHAN%d:DATA:YINC?\n' $c; sleep .3; printf 'CHAN%d:DATA:YOR?\n' $c; sleep .3; printf 'CHAN%d:DATA?\n' $c; sleep 2.5; done; printf 'RUN\n'; sleep .3 ) | nc -w 12 "$SCOPE" 5025 > $1.raw
python3 - $1 <<'P'
import sys
b=open(sys.argv[1]+'.raw','rb').read();i=0
for c in(1,2):
    j=b.index(b'#',i);nd=int(b[j+1:j+2]);n=int(b[j+2:j+2+nd]);e=j+2+nd+n;open('%s_%d.bin'%(sys.argv[1],c),'wb').write(b[i:e]);i=e
P
