100 ON ERROR GOTO 200
110 READ F$ : KILL F$ : GOTO 110
120 DATA ewrite.com,reset.com,master.bat,code.com,*.dat,cleanup
200 IF ERR=4 THEN DEF USR=0 : X=USR(0)
210 ON ERROR GOTO 0
