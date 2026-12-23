;
; File delle variabili globali usate in tutti i punti necessari al funzionamento del programma
;

.data?

; Finestra principale
g_hMainWnd		HWND ?			; handle della finestra principale
hInstance    		HINSTANCE ?		; istanza del programma principale
CommandLine  		LPSTR ?			; puntatore alla linea di comando del programma

; frame buffer
g_fb			FRAMEBUFFER<>		; il frame buffer principale

g_dfFree    DWORD   ?			; prossima cella libera = numero di istruzioni presenti
g_dfPenX    SDWORD  ?			; posizione corrente della penna (16.16)
g_dfPenY    SDWORD  ?
g_frPenX	SDWORD  ?			; posizione corrente della penna sul frame buffer, in pixel
g_frPenY	SDWORD  ?			; (FRAME-PEN-X e FRAME-PEN-Y del libro)
g_eraseFlag	DWORD   ?			; ERASE-FLAG: se diverso da 0, il frame buffer va cancellato prima di ridisegnare
g_hWndDisplay	DWORD   ?			; finestra su cui mostrare il frame buffer (la imposta WM_CREATE)


.data

; usati specialmente nel Display File
g_lineColor	dd 00FFFFFFh		; colore delle linee (bianco). Gli stili di linea arrivano nel passo 5
g_backColor	dd 00000000h		; colore di sfondo usato da ERASE (nero)

