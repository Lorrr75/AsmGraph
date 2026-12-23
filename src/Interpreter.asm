.code

NdcToPixelX  proc pFB:DWORD, xn:SDWORD
	mov	edx, pFB
	mov	ecx, [edx].FRAMEBUFFER.fbWidth
	dec	ecx				; larghezza = indice dell'ultimo pixel
	mov	eax, xn
	imul	ecx				; EDX:EAX = xn * larghezza (64 bit)
	add	eax, 8000h			; + 0,5 per arrotondare
	adc	edx, 0
	shrd	eax, edx, 16			; diviso 65536: parte intera

	ret
NdcToPixelX	endp

NdcToPixelY proc pFB:DWORD, yn:SDWORD
LOCAL	span:DWORD

	mov	edx, pFB
	mov	ecx, [edx].FRAMEBUFFER.fbHeight
	dec	ecx				; altezza = incide dell'ultima riga
	mov	span, ecx
	mov	eax, yn
	imul	ecx				; EDX:EAX = yn * altezza (64 bit)
	add	eax, 8000h
	adc	edx, 0
	shrd	eax, edx, 16			; EAX = distanza dal basso, in pixel

	mov	edx, span
	sub	edx, eax			; capovolge: riga = altezza - distanza dal basso
	mov	eax, edx

	ret
NdcToPixelY	endp

DoMove  proc pFB:DWORD, x:SDWORD, y:SDWORD
	invoke	NdcToPixelX, pFB, x
	mov	g_frPenX, eax
	invoke	NdcToPixelY, pFB, y
	mov	g_frPenY, eax
	ret
DoMove	endp

DoLine proc pFB:DWORD, x:SDWORD, y:SDWORD
LOCAL	x1:SDWORD
LOCAL	y1:SDWORD

	mov	eax, g_frPenX
	mov	x1, eax
	mov	eax, g_frPenY
	mov	y1, eax

	invoke	DoMove, pFB, x, y
	invoke	DrawLineDDA, pFB, x1, y1, g_frPenX, g_frPenY, g_lineColor
	ret
DoLine	endp

Interpret proc uses ebx esi pFB:DWORD, start:DWORD, count:DWORD
LOCAL	op:SDWORD
LOCAL	x:SDWORD
LOCAL	y:SDWORD

	mov	esi, start			; ESI = NTH, istruzione corrente
	mov	ebx, start
	add	ebx, count			; EBX = indice dopo l'ultima istruzione

	.WHILE esi < ebx
		invoke	DfGetPoint, esi, ADDR op, ADDR x, ADDR y
		.IF eax == 0
			xor	eax, eax	; istruzione inesistente
			ret
		.ENDIF

		.IF op == DF_OP_MOVE
			invoke	DoMove, pFB, x, y
		.ELSEIF op == DF_OP_LINE
			invoke	DoLine, pFB, x, y
		.ELSE
			xor	eax, eax	; codice sconosciuto
			ret
		.ENDIF

		inc	esi
	.ENDW

	mov	eax, 1
	ret
Interpret endp

