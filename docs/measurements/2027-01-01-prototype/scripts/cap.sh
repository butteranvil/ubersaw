# SCOPE = address of the scope
# cap.sh out timescale points ; single capture of CH1 as 8 bit binary
( printf 'STOP\nFORM UINT,8\nFORM:BORD LSBF\nTIM:SCAL %s\nCHAN1:DATA:POIN %s\nSING;*OPC?\n' $2 $3; sleep $4; printf 'CHAN1:DATA:HEAD?\n'; sleep 0.3; printf 'CHAN1:DATA:YINC?\n'; sleep 0.3; printf 'CHAN1:DATA:YOR?\n'; sleep 0.3; printf 'CHAN1:DATA?\n'; sleep ${5:-3}; printf 'RUN\n'; sleep 0.3 ) | nc -w 15 "$SCOPE" 5025 > $1
