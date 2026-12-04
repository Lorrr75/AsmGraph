# AsmGraph

Libreria di **computer graphics scritta in Assembly x86 (MASM32)** per Windows, costruita seguendo, capitolo dopo capitolo, un testo classico sull'argomento.

> **Lingua:** italiano · [English](README.en.md)

## Obiettivo

Seguire il testo di riferimento (vedi [Riferimenti](#riferimenti)) per realizzare una libreria grafica completa partendo dalle basi: un frame buffer, i pixel, la generazione di linee, i caratteri, e poi gli argomenti dei capitoli successivi. Gli algoritmi del libro sono scritti in pseudocodice; qui vengono tradotti in assembly, un pezzo alla volta e provando ogni passo prima di passare al successivo.

Il frame buffer è indipendente dalle API di Windows: la GDI serve soltanto a mostrare il risultato nella finestra, così in futuro lo strato di visualizzazione si potrà sostituire (per esempio con OpenGL o DirectX) senza toccare gli algoritmi.

## Stato del progetto

Fase iniziale, ma già funzionante: finestra Win32, frame buffer a 32 bit, pixel, linee e testo (caratteri a tratti e a matrice di punti). Il primo capitolo del libro è completo.

![Test dei pixel](docs/img/test_pixel.png)
![Test delle linee](docs/img/test_lines.png)
![Test dei caratteri a tratti](docs/img/test_3_stroke.png)
![Test dei caratteri a matrice di punti](docs/img/test_4_matrix.png)
![Autotest display file](docs/img/test_5_displayfile.png)

## Provalo subito

Nella cartella [`bin`](bin) trovi quattro programmi di prova già compilati:

| Programma | Cosa mostra |
|---|---|
| `bin/test_1_pixel.exe` | Due gradienti 256x256 identici: il primo disegnato con `PutPixel`, il secondo copiato leggendo il primo con `ReadPixel`. Se sono uguali, scrittura e lettura sono corrette. |
| `bin/test_2_lines.exe` | Una raggiera di linee dal centro in tutte le direzioni (orizzontali, verticali, diagonali, inclinazioni intermedie), un punto singolo e due linee che escono dal buffer. |
| `bin/test_3_stroke.exe` | Caratteri a tratti: alfabeto, cifre e punteggiatura a scale diverse (da 1 a 10) e una frase che esce dal buffer. |
| `bin/test_4_matrix.exe` | Caratteri a matrice di punti: confronto con i tratti a scala 1, sovrapposizione dei due metodi (se coincidono si vede solo il verde), minuscole e una frase che esce dal buffer. |
| `bin/test_5_displayfile.exe` | Autotest del display file in lettura e scrittura | `TestDisplayFile` |


> Gli eseguibili non sono firmati digitalmente: Windows SmartScreen o l'antivirus potrebbero mostrare un avviso, come accade per molti programmi di piccoli sviluppatori. Se preferisci non eseguirli, compila tu stesso i sorgenti: in [`bin/README.md`](bin/README.md) trovi come riprodurre ciascun programma di prova.

## Funzioni disponibili

| Funzione | File | Descrizione |
|---|---|---|
| `CreateFrameBuffer` / `DestroyFrameBuffer` | `src/FrameBuffer.asm` | Crea e libera il frame buffer (DIB section a 32 bit per pixel, top-down) |
| `ClearBuffer` | `src/FrameBuffer.asm` | Riempie tutto il buffer con un colore |
| `PutPixel` | `src/FrameBuffer.asm` | Accende un pixel, con controllo dei limiti |
| `ReadPixel` | `src/FrameBuffer.asm` | Legge il colore di un pixel |
| `DrawLineDDA` | `src/Lines.asm` | Disegna un segmento con l'algoritmo DDA, in virgola fissa 16.16 |
| `DrawCharStroke` / `DrawStringStroke` | `src/Text.asm` | Disegnano un carattere o una stringa con il metodo a tratti (segmenti tracciati con `DrawLineDDA`), con scala intera |
| `DrawCharMatrix` / `DrawStringMatrix` | `src/TextMatrix.asm` | Disegnano un carattere o una stringa con il metodo a matrice di punti (celle 8x8, dimensione fissa) |

I colori sono DWORD nel formato `AARRGGBB`: il canale alfa (`AA`) non è usato e si lascia a 0, quindi `00FF0000h` è rosso.

Per creare o modificare i caratteri, vedi [docs/StrokeFont.md](docs/StrokeFont.md) (metodo a tratti) e [docs/MatrixFont.md](docs/MatrixFont.md) (metodo a matrice di punti).

## Requisiti

- Windows
- [MASM32 SDK](http://www.masm32.com/) installato in `c:\masm32`

## Compilazione

Dalla cartella del progetto, in un prompt dei comandi:

```bat
make.bat
```

Produce `AsmGraph.exe`. Il disegno di prova mostrato all'avvio si sceglie in `src/MainWndProc.asm`, come spiegato in [`bin/README.md`](bin/README.md).

## Struttura delle cartelle

```
AsmGraph/
├── AsmGraph.asm        punto d'ingresso, include tutti gli altri sorgenti
├── README.md           documentazione in italiano
├── README.en.md        documentazione in inglese
├── make.bat            compila il programma principale
├── bin/                eseguibili di prova già compilati e istruzioni per riprodurli
├── docs/               guide per creare nuovi caratteri (italiano: StrokeFont.md, MatrixFont.md)
│   ├── en/             versioni inglesi delle guide
│   └── img/            immagini per la documentazione
├── inc/                header comuni
│   ├── CommonHeader.inc    include delle API Windows
│   ├── CommonLib.inc       librerie da collegare
│   ├── Proto.inc           prototipi delle funzioni
│   ├── constants.inc       costanti e stringhe
│   ├── structs.inc         strutture dati
│   ├── globals.inc         variabili globali
│   ├── StrokeFont.inc      caratteri a tratti (dati e tabella)
│   └── MatrixFont.inc      caratteri a matrice di punti (celle 8x8)
├── src/                sorgenti
│   ├── WinMain.asm                 inizializzazione e ciclo dei messaggi
│   ├── MainWndProc.asm             gestione dei messaggi della finestra
│   ├── RegisterWindowMainClass.asm registrazione della classe finestra
│   ├── FrameBuffer.asm             frame buffer, ClearBuffer, PutPixel, ReadPixel
│   ├── Lines.asm                   generazione di linee (DDA)
│   ├── Text.asm                    caratteri e stringhe a tratti
│   ├── TextMatrix.asm              caratteri e stringhe a matrice di punti
│   └── TestDraw.asm                disegni di prova
└── res/                risorse (icone, menu, dialog)
```

Il progetto si assembla come **unità unica**: `AsmGraph.asm` include gli altri file con `include`.

## Metodo di sviluppo

Sviluppo **incrementale**: ogni funzione viene scritta e provata da sola prima di passare alla successiva, e ogni passo è un commit.

## Roadmap

- [x] Scheletro finestra Win32 con chiusura corretta
- [x] Frame buffer a dimensione fissa, `ClearBuffer`
- [x] `PutPixel` e `ReadPixel`
- [x] Generazione di linee con l'algoritmo DDA
- [x] Generazione di caratteri: metodo a tratti
- [x] Generazione di caratteri: metodo a matrice di punti
- [ ] Adattare la finestra alle dimensioni del buffer e gestire il ridimensionamento
- [ ] Proseguire con il secondo capitolo del libro
- [ ] Algoritmo di Bresenham (a conclusione del libro), con confronto con il DDA
- [x] Documentazione in italiano e in inglese
- [ ] Tradurre in inglese i commenti nel codice (oggi in italiano)

## Lingua della documentazione e del codice

La documentazione è disponibile in italiano e in inglese (`README.md` / `README.en.md`, guide in `docs/` e `docs/en/`). **I commenti nel codice sorgente sono per ora in italiano** e verranno tradotti in inglese in futuro.

## Riferimenti

- Steven Harrington, *Computer Graphics: corso di programmazione*, McGraw-Hill (edizione italiana; titolo originale *Computer Graphics: A Programming Approach*).

Questo repository non contiene testi, figure o scansioni del libro: il codice è un'implementazione originale degli algoritmi in esso descritti. Il progetto non è affiliato all'autore né all'editore.

## Licenza

Distribuito con licenza [EUPL v. 1.2](https://eupl.eu/1.2/it) (European Union Public Licence). Vedi il file [LICENSE](LICENSE).

Licensed under the EUPL
