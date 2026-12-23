.code

;
; NewFrame (algoritmo 2.11 NEW-FRAME) - indica che prima di mostrare il display file
; il frame buffer va cancellato
;
; Non succede nulla subito: si alza solo il flag. La cancellazione avviene in MakePictureCurrent,
; quando il display file e' pronto per essere interpretato. Cosi' una richiesta di cancellazione
; fatta "in anticipo" non fa sparire l'immagine prima del tempo.
;
NewFrame proc
	mov	g_eraseFlag, 1
	ret
NewFrame endp

;
; Display (algoritmo 1.3 DISPLAY, adattato) - mostra il contenuto del frame buffer
;
; Nel libro e' la routine che stampa il frame buffer su un dispositivo che non lo mostra da solo.
; Per noi significa chiedere a Windows di ridisegnare la finestra: WM_PAINT copia il frame
; buffer con BitBlt.
;
Display proc
	.IF g_hWndDisplay != 0
		invoke	InvalidateRect, g_hWndDisplay, NULL, FALSE		; FALSE = non cancellare lo sfondo
	.ENDIF
	ret
Display endp

;
; DfInitialize (algoritmo 2.13 INITIALIZE-2A) - inizializzazione per i disegni a linee
;
; Svuota il display file, porta la penna in (0, 0) e chiede la cancellazione del frame buffer.
; (INITIALIZE-1, cioe' la creazione del frame buffer, nel nostro programma e' CreateFrameBuffer
; in WM_CREATE.)
;
DfInitialize proc
	invoke	DfReset
	invoke	NewFrame
	ret
DfInitialize endp

;
; MakePictureCurrent (algoritmo 2.12 MAKE-PICTURE-CURRENT) - mostra il display file corrente
;
; 1. se il flag di cancellazione e' alzato, cancella il frame buffer e abbassa il flag
; 2. se il display file non e' vuoto, lo interpreta
; 3. mostra il frame buffer (DISPLAY)
; 4. svuota il display file, pronto per i comandi della prossima immagine
;
; Se non si chiama NewFrame, i nuovi disegni si SOMMANO a quelli gia' presenti.
;
; In:  pFB = frame buffer
; Out: EAX = 1 se tutto ok, 0 se l'interprete ha trovato un codice operazione sconosciuto
;
MakePictureCurrent proc pFB:DWORD
LOCAL	result:DWORD

	mov	result, 1

	.IF g_eraseFlag != 0
		invoke	ClearBuffer, pFB, g_backColor		; ERASE
		mov	g_eraseFlag, 0
	.ENDIF

	.IF g_dfFree > 0
		invoke Interpret, pFB, 0, g_dfFree
		mov	result, eax
	.ENDIF

	invoke	Display

	mov	g_dfFree, 0		; display file vuoto
	mov	eax, result
	ret
MakePictureCurrent endp


