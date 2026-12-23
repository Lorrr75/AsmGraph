# Programmi di prova

> [English version](README.en.md)

Eseguibili già compilati per vedere i risultati senza installare nulla. Ogni programma è lo stesso AsmGraph, con un disegno di prova diverso attivo all'avvio. I test sono numerati in ordine cronologico di creazione: `test_N_nome.exe`.

| Test | Eseguibile | Cosa mostra | Funzione di prova (in `src/TestDraw.asm`) |
|---|---|---|---|
| 1 | `test_1_pixel.exe` | Due gradienti 256x256 identici: il primo disegnato con `PutPixel`, il secondo copiato leggendo il primo con `ReadPixel` | `TestDraw` |
| 2 | `test_2_lines.exe` | Una raggiera di linee dal centro in tutte le direzioni, un punto singolo e due linee che escono dal buffer (`DrawLineDDA`) | `TestLines` |
| 3 | `test_3_stroke.exe` | Caratteri a tratti: alfabeto, cifre e punteggiatura a scale da 1 a 10 e una frase che esce dal buffer (`DrawStringStroke`) | `TestStroke` |
| 4 | `test_4_matrix.exe` | Caratteri a matrice di punti confrontati con i tratti a scala 1, sovrapposizione dei due metodi, minuscole e una frase che esce dal buffer (`DrawStringMatrix`) | `TestMatrix` |
| 5 | `test_5_displayfile.exe` | Autoverifica del display file: scrive dei comandi, li rilegge e li controlla (righe verdi con OK, rosse con ERRORE) | `TestDisplayFile` |
| 6 | `test_6_houses.exe` | L'interprete: cornice sui bordi del buffer, linea che esce dal buffer e tre case disegnate con comandi relativi | `TestHouses` (con `House`) |
| 7 | `test_7_frames.exe` | Controllo del display: una casa che si muove ridisegnata da un timer, prima cancellando lo schermo e poi lasciando la scia | `TestFramesStart` e `TestFramesTick` |

## Come riprodurli

1. Apri `src/MainWndProc.asm` e cerca `WM_CREATE`. Subito dopo `ClearBuffer` ci sono le chiamate di prova, tutte commentate. Ognuna riporta il numero del test e il nome dell'eseguibile, per esempio:

   ```asm
   ;	invoke TestLines, ADDR g_fb	; richiama i test disegno linee	[Test   2] test_2_lines.exe
   ```

2. Togli il `;` davanti a **una sola** chiamata (quella del test che vuoi vedere).
3. Compila con `make.bat`.
4. Il risultato è `AsmGraph.exe`: copialo qui in `bin` con il nome indicato nel commento.

Le chiamate dei test non hanno tutte la stessa forma: i test 5 e 6 usano `ADDR g_fb`, mentre il **test 7** usa un timer, quindi la chiamata in `WM_CREATE` è `TestFramesStart` con `hWnd` e in `MainWndProc` serve il ramo `WM_TIMER` che chiama `TestFramesTick`. Il commento di ogni riga indica come si chiama.

## Aggiungere un nuovo test

1. Scrivi la procedura di prova in `src/TestDraw.asm` e il suo prototipo in `inc/Proto.inc`.
2. In `WM_CREATE` aggiungi la chiamata, commentata, con il tag `[Test N] test_N_nome.exe`.
3. Aggiungi una riga alla tabella qui sopra.

> Gli eseguibili non sono firmati digitalmente: Windows SmartScreen o l'antivirus potrebbero mostrare un avviso.
