.code

;
; DrawCharMatrix - disegna un carattere con il metodo a matrice di punti (dot-matrix)
;
; Il carattere e' una cella di 8 x 8 punti memorizzata in 8 byte (vedi inc\MatrixFont.inc).
; Disegnarlo significa copiare i punti accesi della cella nel frame buffer. La dimensione
; del punto e' fissa, quindi il carattere non si puo' ingrandire (a differenza del metodo
; a tratti). I punti spenti non vengono toccati: lo sfondo resta quello che c'e' gia'.
;
; In: pFB     = puntatore alla struttura FRAMEBUFFER
;     x, y    = angolo in alto a sinistra della cella, in pixel
;     char    = codice ASCII del carattere (le minuscole non sono definite: vedi DrawStringMatrix)
;     dwColor = colore nel formato AARRGGBB
;
; Out: EAX = avanzamento orizzontale in pixel fino al carattere successivo
;
DrawCharMatrix proc uses ebx esi edi pFB:DWORD, x:DWORD, y:DWORD, char:DWORD, dwColor:DWORD
LOCAL	row:DWORD
	
	; trova la cella del carattere: indice = codice - 32, 8 byte per cella
	; in confronto e' senza segno: i codici minori di 32 diventano numeri enormi
	; finendo fuori della tabella
	mov	eax, char
	sub	eax, MF_FIRST_CHAR
	.IF eax >= MF_GLYPH_COUNT
		mov	eax, MF_GLYPH_COUNT	; cella mancante subito dopo l'ultimo carattere (della tabella font)
	.ENDIF

	shl	eax, 3				; * 8 byte per cella
	mov	esi, offset MatrixFont
	add	esi, eax			; ESI = inizio della cella (del carattere selezionato)
	
	mov	row, 0
	.WHILE row < 8
		movzx	ebx, BYTE PTR [esi]	; EBX = una riga della cella (8 punti)
		inc	esi

		xor	edi, edi		; EDI = colonna (0..7)
		.WHILE edi < 8
			test	bl, 80h		; il bit piu' a sinistra è il punto corrente
			.IF !ZERO?
				mov	eax, x
				add	eax, edi	; x del pixel = origine + colonna
				mov	edx, y
				add	edx, row	; y del pixel = origine + riga
				invoke	PutPixel, pFB, eax, edx, dwColor
			.ENDIF
			shl	bl, 1		; passa la punto successivo
			inc	edi
		.ENDW
		inc	row
	.ENDW

	mov	eax, MF_ADVANCE
    	ret
DrawCharMatrix endp

;
; DrawStringMatrix - disegna una stringa con il metodo a matrice di punti
;
; Le lettere minuscole vengono disegnate come maiuscole.
;
; In: pFB     = puntatore alla struttura FRAMEBUFFER
;     x, y    = angolo in alto a sinistra del primo carattere, in pixel
;     pStr    = puntatore alla stringa terminata da zero
;     dwColor = colore nel formato AARRGGBB
; Out: EAX = larghezza della stringa in pixel
;
DrawStringMatrix proc uses esi pFB:DWORD, x:DWORD, y:DWORD, pStr:DWORD, dwColor:DWORD
LOCAL curX:SDWORD
	
	mov	esi, pStr	; offset stringa da scrivere
	mov	eax, x		; coordinata x angolo alto a sinistra del carattere
	mov	curX, eax	; salvala

	.WHILE BYTE PTR [esi] != 0
		movzx	eax, BYTE PTR [esi]
		.IF eax >= 'a' && eax <= 'z'		; sono caratteri minuscoli?
			sub	eax, 32			; trasforma in maiuscola (se mettete anche i caratteri minuscoli nei font togliere tutta la .IF
		.ENDIF
		invoke	DrawCharMatrix, pFB, curX, y, eax, dwColor
		add	curX, eax			; EAX =avanzamento in pixel per il prossimo carattere
		inc	esi
	.ENDW

	mov	eax, curX	; ultima posizione calcolata
	sub	eax, x		; trova la lunghezza totale della stringa

    ret
DrawStringMatrix endp