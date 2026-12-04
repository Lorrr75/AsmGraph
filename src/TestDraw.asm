.code

;
; Prove temporanee di PutPixel e ReadPixel (da togliere quando non servono piu').
;
; 1) disegna un gradiente 256x256 in (50,100): rosso = colonna, verde = riga, blu fisso
; 2) lo copia in (340,100) leggendolo pixel per pixel con ReadPixel
;
; Se le due copie sono identiche, ReadPixel funziona.
;
TestDraw proc pFB:DWORD
LOCAL xx:DWORD
LOCAL yy:DWORD
LOCAL col:DWORD

    	; --- 1) gradiente ---
    	mov	yy, 0
    	.WHILE yy < 256
        	mov    	xx, 0
        	.WHILE xx < 256
            		mov     eax, xx
            		shl     eax, 16             ; rosso nel byte alto
            		mov     edx, yy
            		shl     edx, 8              ; verde nel byte centrale
            		or      eax, edx
            		or      eax, 80h            ; blu fisso
            		mov     col, eax
		        mov     eax, xx
            		add     eax, 50
		        mov     edx, yy
            		add     edx, 100
		        invoke  PutPixel, pFB, eax, edx, col
		        inc     xx
	        .ENDW
        	inc     yy
	.ENDW

    	; --- 2) copia letta con ReadPixel ---
    	mov     yy, 0
    	.WHILE yy < 256
      		mov     xx, 0
        	.WHILE xx < 256
           		mov     eax, xx
            		add     eax, 50
            		mov     edx, yy
            		add     edx, 100
           		invoke  ReadPixel, pFB, eax, edx    ; legge dal gradiente originale
            		mov     col, eax

            		mov     eax, xx
            		add     eax, 340
            		mov     edx, yy
            		add     edx, 100
            		invoke  PutPixel, pFB, eax, edx, col

            		inc     xx
        	.ENDW
        	inc     yy
    	.ENDW

	ret
TestDraw endp

;
; Prova temporanea di DrawLineDDA: una raggiera di linee dal centro del buffer
; in tutte le direzioni, più qualche caso prticolare
;
TestLines proc pFB:DWORD
	; disegno linee orizzontali e verticali
	invoke	DrawLineDDA, pFB, 320, 240, 600, 240, 00FFFFFFh		; destra
	invoke	DrawLineDDA, pFB, 320, 240,  40, 240, 00FFFFFFh		; sinistra
	invoke	DrawLineDDA, pFB, 320, 240, 320,  40, 00FFFFFFh		; su
	invoke	DrawLineDDA, pFB, 320, 240, 320, 440, 00FFFFFFh		; giù

	; diagonali a 45 gradi (giallo)
	invoke	DrawLineDDA, pFB, 320, 240, 520,  40, 00FFFF00h	
	invoke	DrawLineDDA, pFB, 320, 240, 120,  40, 00FFFF00h	
	invoke	DrawLineDDA, pFB, 320, 240, 520, 440, 00FFFF00h	
	invoke	DrawLineDDA, pFB, 320, 240, 120, 440, 00FFFF00h	

	; poco inclinate, |DX| > |DY| (rosso)
	invoke	DrawLineDDA, pFB, 320, 240, 600, 200, 00FF0000h	
	invoke	DrawLineDDA, pFB, 320, 240, 600, 280, 00FF0000h	
	invoke	DrawLineDDA, pFB, 320, 240,  40, 200, 00FF0000h	
	invoke	DrawLineDDA, pFB, 320, 240,  40, 280, 00FF0000h	

	; molto inclinate, |DY| > |DX| (verde)
	invoke	DrawLineDDA, pFB, 320, 240, 380,  40, 0000FF00h	
	invoke	DrawLineDDA, pFB, 320, 240, 260,  40, 0000FF00h	
	invoke	DrawLineDDA, pFB, 320, 240, 380, 440, 0000FF00h	
	invoke	DrawLineDDA, pFB, 320, 240, 260, 440, 0000FF00h	

	; punto singolo: i due estremi coincidono (azzurro)
	invoke	DrawLineDDA, pFB,  20,  20,  20,  20, 0000FFFFh	

	; linee che escono dal buffer: la parte fuori viene scartata da PutPixel (magenta)
	invoke	DrawLineDDA, pFB, -100, 50, 100, 250, 00FF00FFh	
	invoke	DrawLineDDA, pFB, 540, 400, 800, 520, 00FF00FFh	
	ret
TestLines endp

;
; Prova dei caratteri a tratti: stringhe a scale diverse, la conversione delle minuscole
; e una stringa che esce dal buffer (la parte fuori viene scartata da PutPixel).
;
.data

; usiamo dati "locali" (inteso dentro al file di test) per non sporcare il progetto
szStroke1   db "ABCDEFGHIJKLMNOPQRSTUVWXYZ",0
szStroke2   db "0123456789 .,:-+=!?/()",0
szStroke3   db "ASMGRAPH 2026",0
szStroke4   db "Test 123",0                     ; minuscole: vengono convertite
szStroke5   db "STROKE",0
szStroke6   db "DDA",0
szStroke7   db "CLIPPING TEST: OUTSIDE",0

.code

TestStroke proc pFB:DWORD

	invoke	DrawStringStroke, pFB, 10, 10, 1, OFFSET szStroke1, 00FFFFFFh	; scala 1
	invoke	DrawStringStroke, pFB, 10, 26, 2, OFFSET szStroke2, 0000FFFFh	; scala 1
	invoke	DrawStringStroke, pFB, 10, 50, 3, OFFSET szStroke3, 00FFFF00h	; scala 3
	invoke	DrawStringStroke, pFB, 10, 90, 4, OFFSET szStroke4, 0000FF00h	; scala 4
	invoke	DrawStringStroke, pFB, 10, 130, 5, OFFSET szStroke5, 00FF0000h	; scala 5
	invoke	DrawStringStroke, pFB, 10, 190, 6, OFFSET szStroke6, 00FF00FFh	; scala 6
	invoke	DrawStringStroke, pFB, 300, 300, 10, OFFSET szStroke7, 00FF8000h	; scala 10

	ret
TestStroke endp

;
; Prova dei caratteri a matrice di punti.
; Da incollare in fondo a TestDraw.asm.
;
; - righe 1 e 2: alfabeto e cifre con la matrice (bianco) e con i tratti a scala 1 (azzurro),
;   per confrontarli. Sono quasi uguali: l'unica differenza sono '!' e '?',
;   ritoccati a mano nella matrice
; - riga 3: sovrapposizione. La stringa e' disegnata prima con la matrice in rosso e poi
;   con i tratti in verde nello stesso punto: se i due metodi coincidono, si vede solo il verde
; - riga 4: minuscole (convertite in maiuscole)
; - riga 5: una stringa che esce dal buffer (la parte fuori viene scartata da PutPixel)
;
.data

szMatrix1   db "ABCDEFGHIJKLMNOPQRSTUVWXYZ",0
szMatrix2   db "0123456789 .,:-+=!?/()",0
szMatrix3   db "ASMGRAPH 2026",0
szMatrix4   db "Test 123 minuscole",0
szMatrix5   db "OUTSIDE THE BUFFER",0

.code

TestMatrix proc pFB:DWORD
	invoke  DrawStringMatrix, pFB, 10, 10, OFFSET szMatrix1, 00FFFFFFh          ; matrice
    	invoke  DrawStringStroke, pFB, 10, 22, 1, OFFSET szMatrix1, 0000FFFFh       ; tratti, scala 1

    	invoke  DrawStringMatrix, pFB, 10, 40, OFFSET szMatrix2, 00FFFFFFh
    	invoke  DrawStringStroke, pFB, 10, 52, 1, OFFSET szMatrix2, 0000FFFFh

    	; sovrapposizione: matrice in rosso, poi tratti in verde nello stesso punto
    	invoke  DrawStringMatrix, pFB, 10, 80, OFFSET szMatrix3, 00FF0000h
    	invoke  DrawStringStroke, pFB, 10, 80, 1, OFFSET szMatrix3, 0000FF00h

    	invoke  DrawStringMatrix, pFB, 10, 110, OFFSET szMatrix4, 00FFFF00h

    	; esce a destra dal buffer
    	invoke  DrawStringMatrix, pFB, 560, 150, OFFSET szMatrix5, 00FF8000h
	ret
TestMatrix endp

;
; Autoverifica del display file (passo 1 del capitolo 2).
;
; Non disegna ancora nulla del display file (l'interprete arriva nel passo successivo):
; scrive dei comandi, li rilegge e controlla che siano quelli attesi. Ogni controllo e' una
; riga: verde con OK se e' giusto, rossa con ERRORE se non lo e'.
;
;   1. dopo DfReset il display file e' vuoto
;   2. MoveAbs2 e LineAbs2 (Figura 2-13 del libro) registrano i comandi giusti
;   3. LineRel2 somma lo spostamento alla posizione corrente della penna
;   4. quando il display file e' pieno DfPutPoint rifiuta le istruzioni
;

DFT_X1  equ 3*FX_ONE/10             ; 0.3
DFT_Y1  equ 7*FX_ONE/10             ; 0.7
DFT_X2  equ 5*FX_ONE/10             ; 0.5
DFT_Y2  equ 8*FX_ONE/10             ; 0.8
DFT_DX  equ 1*FX_ONE/10             ; +0.1
DFT_DY  equ -1*FX_ONE/10            ; -0.1

.data

szDfTitle   db "DISPLAY FILE: AUTOVERIFICA",0
szDf1       db "1 DISPLAY FILE VUOTO",0
szDf2       db "2 MOVE E LINE ASSOLUTI",0
szDf3       db "3 LINE RELATIVO",0
szDf4       db "4 DISPLAY FILE PIENO",0
szDfOk      db "OK",0
szDfErr     db "ERRORE",0

.code

;
; DfShowResult - scrive una riga di risultato: verde con OK se flag e' diverso da zero,
; rossa con ERRORE altrimenti
;
DfShowResult proc pFB:DWORD, y:DWORD, pLabel:DWORD, flag:DWORD

	.IF flag != 0
        	invoke  DrawStringStroke, pFB, 10, y, 2, pLabel, 0000FF00h
        	add     eax, 26                             ; x iniziale + larghezza + spazio
        	invoke  DrawStringStroke, pFB, eax, y, 2, OFFSET szDfOk, 0000FF00h
    	.ELSE
        	invoke  DrawStringStroke, pFB, 10, y, 2, pLabel, 00FF0000h
        	add     eax, 26
        	invoke  DrawStringStroke, pFB, eax, y, 2, OFFSET szDfErr, 00FF0000h
    	.ENDIF
	ret
DfShowResult endp

TestDisplayFile proc pFB:DWORD
LOCAL op:SDWORD
LOCAL px:SDWORD
LOCAL py:SDWORD
LOCAL r1:DWORD
LOCAL r2:DWORD
LOCAL r3:DWORD
LOCAL r4:DWORD
LOCAL lastRet:DWORD
LOCAL i:DWORD

	; --- 1) dopo il reset il display file e' vuoto ---
	invoke	DfReset
	mov	r1, 0
	.IF g_dfFree == 0
		mov	r1, 1
	.ENDIF

	; -- 2) MOVE e LINE assoluti: (0.3, 0.7) e poi (0.5, 0.8) ---
	invoke	MoveAbs2, DFT_X1, DFT_Y1
	invoke	LineAbs2, DFT_X2, DFT_Y2
	mov	r2, 1
	invoke	DfGetPoint, 0, ADDR op, ADDR px, ADDR py
	.IF op != DF_OP_MOVE || px != DFT_X1 || py != DFT_Y1
		mov	r2, 0
	.ENDIF
	invoke  DfGetPoint, 1, ADDR op, ADDR px, ADDR py
    	.IF op != DF_OP_LINE || px != DFT_X2 || py != DFT_Y2
       		mov     r2, 0
    	.ENDIF

    	; --- 3) LINE relativo: la penna e' in (0.5, 0.8), quindi arriva in (0.6, 0.7) ---
    	invoke  LineRel2, DFT_DX, DFT_DY
    	mov     r3, 1
    	.IF g_dfFree != 3
        	mov     r3, 0
    	.ENDIF
    	invoke  DfGetPoint, 2, ADDR op, ADDR px, ADDR py
    	mov     eax, DFT_X2
    	add     eax, DFT_DX                             ; x attesa
    	mov     edx, DFT_Y2
    	add     edx, DFT_DY                             ; y attesa
    	.IF op != DF_OP_LINE || px != eax || py != edx
        	mov     r3, 0
    	.ENDIF

    	; --- 4) display file pieno: dopo DF_SIZE istruzioni l'inserimento deve fallire ---
    	invoke  DfReset
   	mov     i, 0
   	mov     lastRet, 1
    	.WHILE i < DF_SIZE + 10
        	invoke  MoveAbs2, 0, 0
        	mov     lastRet, eax
        	inc     i
    	.ENDW
    	mov     r4, 0
    	.IF g_dfFree == DF_SIZE && lastRet == 0
        	mov     r4, 1
    	.ENDIF
    	invoke  DfReset                                 ; lascia il display file vuoto

    	; --- risultati ---
    	invoke  DrawStringStroke, pFB, 10, 10, 3, OFFSET szDfTitle, 00FFFFFFh
    	invoke  DfShowResult, pFB,  60, OFFSET szDf1, r1
    	invoke  DfShowResult, pFB,  90, OFFSET szDf2, r2
    	invoke  DfShowResult, pFB, 120, OFFSET szDf3, r3
    	invoke  DfShowResult, pFB, 150, OFFSET szDf4, r4
	ret
TestDisplayFile endp

