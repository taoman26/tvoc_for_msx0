10 CLS
20 _IOTFIND("device/i2c_a",C)
30 PRINT "Found devices: ";C
40 IF C=0 THEN 80
50 _IOTFIND("device/i2c_a",A$(0),C)
60 FOR I=0 TO C-1:IF A$(I)="58" THEN 90 ELSE NEXT I
70 PRINT "SGP30 not found, searching for address..."
80 PRINT "device is not found":END
90 PRINT "SGP30 detected at address: ";A$(I)
100 N$="device/i2c_a/"+A$(I)
110 'init
120 GOSUB 1000
130 'Main Loop
140 'Measure IAQ Command: 0x2008
150   C$=CHR$(&H20)+CHR$(&H08)
160   _IOTPUT(N$,C$)
170   'Wait >12ms for measurement to complete
180   FOR J=1 TO 100:NEXT J
200   'Read 9 bytes: (eCO2 H, L, CRC) + (TVOC H, L, CRC) + Status(CRC)
210   C$=""
220   _IOTGET(N$,S$)
230   'Extract data bytes
240   PRINT "Read length: ";LEN(S$)
250   IF LEN(S$)>=9 THEN GOSUB 2000
260   IF LEN(S$)<9 THEN GOSUB 2300
340   'Wait at least 1 second before next measurement
350   FOR J=1 TO 1000:NEXT J
360   GOTO 140
400 END
1000 'SGP30 Initialization
1010 PRINT "Initializing SGP30..."
1020 'Command: 0x2003 (SGP_IAQ_INIT)
1030 C$=CHR$(&H20)+CHR$(&H03)
1040 _IOTPUT(N$,C$)
1050 'Wait >10ms for initialization
1060 FOR J=1 TO 100:NEXT J
1070 PRINT "Initialization complete."
1080 PRINT "Waiting 15s for baseline..."
1090 'Mandatory wait time (15 seconds)
1100 FOR K=1 TO 1500
1110   NEXT K
1120 RETURN
2000 'Process valid data
2010   E1=ASC(MID$(S$,1,1))
2020   E2=ASC(MID$(S$,2,1))
2030   E3=ASC(MID$(S$,3,1))
2040   T1=ASC(MID$(S$,4,1))
2050   T2=ASC(MID$(S$,5,1))
2060   T3=ASC(MID$(S$,6,1))
2070   S1=ASC(MID$(S$,7,1))
2080   S2=ASC(MID$(S$,8,1))
2090   S3=ASC(MID$(S$,9,1))
2100   'Combine bytes (big-endian)
2110   EV=(E1*256)+E2
2120   TV=(T1*256)+T2
2130   'Display Results
2140   CLS
2150   LOCATE 1,10
2160   PRINT "eCO2: ";EV;" ppm"
2170   LOCATE 1,11
2180   PRINT "TVOC: ";TV;" ppb"
2190   LOCATE 1,12
2200   PRINT "Status: ";(S1*256)+S2
2210   RETURN
2300 'Process error
2310   CLS
2320   LOCATE 1,11
2330   PRINT "Read error - got ";LEN(S$);" bytes"
2340   RETURN
