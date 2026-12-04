.code

;
; DfReset - svuota il display file e riporta la penna in (0, 0)
;
DfReset	proc
	mov     g_dfFree, 0
    	mov     g_dfPenX, 0
    	mov     g_dfPenY, 0
	ret
DfReset endp


;
; DfPutPoint (algoritmo 2.1 PUT-POINT) - inserisce una istruzione completa nel display file
;
; In:  op   = codice operazione
;      x, y = operando (coordinate normalizzate 16.16)
; Out: EAX = 1 se inserita, 0 se il display file e' pieno (l'istruzione si perde)
;
DfPutPoint proc op:DWORD, x:DWORD, y:DWORD
	mov	eax, g_dfFree
	.IF eax >= DF_SIZE
		xor	eax, eax		; display file pieno
		ret
	.ENDIF

	imul	edx, eax, SIZEOF DFINSTR	; offset della cella libera
	lea	ecx, [g_df + edx]		; carica offset trovato in ecx
	mov	eax, op				; carica operazione
	mov	[ecx].DFINSTR.dfOp, eax		; e la mette nella struttura display file
	mov	eax, x				; carica x
	mov	[ecx].DFINSTR.dfX, eax		; e la mette nella struttura display file
	mov	eax, y				; carica y
	mov	[ecx].DFINSTR.dfY, eax		; e la mette nella struttura display file

	inc	g_dfFree			; prossima cella libera
	mov	eax, 1				; display file pronto e funzionante	
	ret
DfPutPoint endp

;
; DfGetPoint (algoritmo 2.2 GET-POINT) - legge l'istruzione numero nth (da 0)
;
; In:  nth        = numero dell'istruzione
;      pointOp, pX, pY = indirizzi dove scrivere codice operazione e coordinate
; Out: EAX = 1 se letta, 0 se nth e' fuori dal display file
;
DfGetPoint proc uses esi nth:DWORD, pointOp:DWORD, pX:DWORD, pY:DWORD
	mov	eax, nth
	.IF eax >= g_dfFree
		xor	eax, eax		; istruzione inesistente
		ret
	.ENDIF

	imul	eax, SIZEOF DFINSTR		; offset della cella libera
	lea	esi, [g_df + eax]		; carica offset trovato in ecx

	mov	edx, pointOp			; carica operazione
	mov	eax, [esi].DFINSTR.dfOp
	mov	[edx], eax

	mov	edx, pX
	mov	eax, [esi].DFINSTR.dfX
	mov	[edx], eax

	mov	edx, pY
	mov	eax, [esi].DFINSTR.dfY
	mov	[edx], eax

	mov	eax, 1				; display file pronto e funzionante	
	ret
DfGetPoint endp

;
; DfEnter (algoritmo 2.3 DISPLAY-FILE-ENTER) - unisce operazione e posizione corrente della
; penna e salva l'istruzione nel display file
;
; In:  op  = codice operazione
; Out: EAX = 1 se inserita, 0 se il display file e' pieno
;
DfEnter proc op:DWORD
	invoke	DfPutPoint, op, g_dfPenX, g_dfPenY
   	ret
DfEnter endp

;
; MoveAbs2 (algoritmo 2.4 MOVE-ABS-2) - sposta la penna in (x, y) senza disegnare
;
; In: x, y = nuova posizione (16.16). Out: EAX = 1 ok, 0 display file pieno
;
MoveAbs2 proc x:DWORD, y:DWORD
	mov	eax, x			; carica x
	mov	g_dfPenX, eax		; e lo salva 
	mov	eax, y			; carica y
	mov	g_dfPenY, eax		; e lo salva
	invoke	DfEnter, DF_OP_MOVE	; aggiorna nuova posizione
    ret
MoveAbs2 endp

;
; LineAbs2 (algoritmo 2.5 LINE-ABS-2) - traccia una linea dalla posizione corrente a (x, y)
;
LineAbs2 proc x:DWORD, y:DWORD
	mov	eax, x			; carica x
	mov	g_dfPenX, eax		; e lo salva 
	mov	eax, y			; carica y
	mov	g_dfPenY, eax		; e lo salva
	invoke	DfEnter, DF_OP_LINE	; aggiorna nuova posizione
   	ret
LineAbs2 endp

;
; MoveRel2 (algoritmo 2.6 MOVE-REL-2) - sposta la penna di (deltaX, deltaY) rispetto alla posizione corrente
;
MoveRel2 proc deltaX:DWORD, deltaY:DWORD
	mov	eax, deltaX		; carica differenza nuova posizione
	add	g_dfPenX, eax		; e la salva
	mov	eax, deltaY		; carica differenza nuova posizione
	add	g_dfPenY, eax		; e la salva
	invoke	DfEnter, DF_OP_MOVE	; aggiorna nuova posizione
    	ret
MoveRel2 endp

;
; LineRel2 (algoritmo 2.7 LINE-REL-2) - traccia una linea di (deltaX, deltaY) a partire dalla posizione corrente
;
LineRel2 proc deltaX:DWORD, deltaY:DWORD
	mov	eax, deltaX		; carica differenza nuova posizione
	add	g_dfPenX, eax		; e la salva
	mov	eax, deltaY		; carica differenza nuova posizione
	add	g_dfPenY, eax		; e la salva
	invoke	DfEnter, DF_OP_LINE	; aggiorna nuova posizione
	ret
LineRel2 endp
