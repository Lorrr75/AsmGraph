# Caratteri a matrice di punti: come creare o modificare i caratteri

Questa guida spiega come sono fatti i caratteri disegnati da `DrawCharMatrix` e `DrawStringMatrix`, e come ritoccarli o aggiungerne di nuovi.

> [English version](en/MatrixFont.md)

Nel metodo a matrice (dot-matrix) ogni carattere è una piccola griglia di punti, **come un piccolo frame buffer**: disegnarlo significa copiare i punti accesi della griglia nel frame buffer. La dimensione del punto è fissa, quindi, a differenza del [metodo a tratti](StrokeFont.md), il carattere non si può ingrandire.

| File | Contenuto |
|---|---|
| `inc/MatrixFont.inc` | Costanti e celle dei caratteri |
| `src/TextMatrix.asm` | `DrawCharMatrix` e `DrawStringMatrix` |
| `src/TestMatrix.asm` | Procedura di prova |

## La cella

Ogni carattere occupa una **cella di 8 × 8 punti**, memorizzata in **8 byte**: un byte per riga, dalla riga in alto a quella in basso. In ogni byte il bit a 1 è un punto acceso e il bit più a sinistra (bit 7) è la colonna 0.

I dati sono scritti **in binario**, quindi il disegno si vede direttamente nel sorgente. La lettera "H", per esempio:

```asm
; 72 'H'
	db 10001000b		; #...#...
	db 10001000b		; #...#...
	db 10001000b		; #...#...
	db 11111000b		; #####...
	db 10001000b		; #...#...
	db 10001000b		; #...#...
	db 10001000b		; #...#...
	db 00000000b		; ........
```

I caratteri di questo set occupano le **prime 5 colonne e le prime 7 righe** della cella (una matrice 5 × 7, la dimensione più comune nei terminali): la riga 7 e le colonne da 5 a 7 restano libere, per lo spazio tra i caratteri e per i discendenti.

## L'ordine delle celle

Le celle sono **consecutive** in memoria, a partire da `MatrixFont`. La cella del carattere con codice ASCII *C* comincia all'offset `(C - MF_FIRST_CHAR) * 8`. Quindi:

- la tabella parte dal codice 32 (spazio) e arriva al 90 (`Z`): `MF_GLYPH_COUNT` vale 59;
- **non si può saltare nessun codice**: ogni codice ha la sua cella, anche se non è definito (in quel caso contiene il riquadro);
- subito dopo l'ultima cella c'è la cella "mancante" (un riquadro), usata per i codici fuori tabella.

`MF_ADVANCE` (6) è l'avanzamento orizzontale in pixel tra due caratteri.

## Come modificare un carattere

Cambia i bit delle 8 righe e, per comodità, aggiorna il disegno nel commento accanto. Poi ricompila e guardalo con il test della matrice.

## Come aggiungere un carattere (per esempio le minuscole)

1. Porta `MF_GLYPH_COUNT` fino al codice dell'ultimo carattere che vuoi (per le minuscole, fino a `z`: codice 122, quindi `MF_GLYPH_COUNT equ 91`).
2. Aggiungi le celle mancanti **in ordine di codice**, dopo quella della `Z`: sei celle di riquadro per i codici da 91 a 96, poi una cella per ogni lettera minuscola da 97 (`a`) a 122 (`z`).
3. Finché una minuscola non è disegnata, la sua cella può essere una copia della maiuscola.
4. Togli da `DrawStringMatrix` la conversione in maiuscolo (il blocco `.IF eax >= 'a' && eax <= 'z'`).
5. Aggiungi una stringa in `src/TestMatrix.asm` per provarla.

Per le minuscole, di solito le lettere piccole (a, c, e, o...) occupano le righe da 2 a 6, le aste alte (b, d, f, h, k, l, t) le righe da 0 a 6 e i discendenti (g, j, p, q, y) scendono fino alla riga 7.

## Rapporto con il metodo a tratti

I disegni di questo set sono **ricavati dai caratteri a tratti**: la griglia 5 × 7 dei tratti coincide con la matrice, e a scala 1 i due metodi disegnano gli stessi pixel. L'eccezione sono `!` e `?`, ritoccati a mano perché a questa scala i tratti non lascerebbero lo stacco tra l'asta e il punto.

## Limiti attuali

- Dimensione fissa: per ingrandire il testo serve il metodo a tratti.
- I punti spenti non si disegnano (sfondo trasparente): se serve un colore di sfondo per il carattere, va aggiunto un parametro.
- Tutti i caratteri avanzano di 6 pixel (niente spaziatura proporzionale).

## Contributi

I disegni del set iniziale sono originali di AsmGraph. Se vuoi contribuire con nuovi caratteri, devono essere opere originali oppure disegni con una licenza compatibile con la EUPL: non copiare tabelle di caratteri da libri o da font protetti da copyright.
