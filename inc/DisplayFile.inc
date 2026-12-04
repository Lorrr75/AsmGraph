;
; DisplayFile.inc - Display file: la lista dei comandi di disegno (capitolo 2)
;
; Invece di disegnare subito sul frame buffer, i comandi MOVE e LINE vengono registrati in
; una lista, il display file. Un interprete (passo successivo) la legge e disegna.
;
; Differenze rispetto al libro:
;   - una sola tabella di istruzioni (operazione, x, y) al posto dei tre array separati
;   - gli indici partono da 0 e g_dfFree e' anche il numero di istruzioni presenti
;
; Le coordinate sono NORMALIZZATE in virgola fissa 16.16: lo schermo e' un quadrato da 0 a 1
; (1.0 = 10000h), con l'origine in basso a sinistra come nel libro. La conversione in pixel
; (e il capovolgimento della y) la fa l'interprete.
;
FX_ONE		equ 10000h		; 1.0 in virgola fissa 16.16

;
; FRAC(num, den) = la frazione num/den in 16.16. Esempio: FRAC(1,10) e' 0.1
;
FRAC MACRO num, den
    EXITM <((num)*FX_ONE/(den))>
ENDM

; codici operazione
DF_OP_MOVE	equ 1		; sposta la penna senza disegnare
DF_OP_LINE	equ 2		; traccia una linea fino al punto
; 3..31: riservati (poligoni, capitolo 3); 32..126: caratteri ASCII; negativi: stili di linea

DF_SIZE		equ 4096		; numero massimo di istruzioni

; una istruzione del display file
DFINSTR struct
    dfOp    SDWORD ?		; codice operazione
    dfX     SDWORD ?		; coordinata x normalizzata (16.16)
    dfY     SDWORD ?		; coordinata y normalizzata (16.16)
DFINSTR ends

.data?
g_df        DFINSTR DF_SIZE dup(<>)	; il display file
g_dfFree    DWORD   ?			; prossima cella libera = numero di istruzioni presenti
g_dfPenX    SDWORD  ?			; posizione corrente della penna (16.16)
g_dfPenY    SDWORD  ?
