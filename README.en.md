# AsmGraph

A **computer graphics library written in x86 Assembly (MASM32)** for Windows, built chapter by chapter following a classic textbook on the subject.

> **Language:** [Italiano](README.md) · English

## Goal

To follow the reference text (see [References](#references)) and build a complete graphics library starting from the basics: a frame buffer, pixels, line generation, characters, and then the topics of the following chapters. The book's algorithms are written in pseudocode; here they are translated into assembly one piece at a time, testing each step before moving on to the next.

The frame buffer does not depend on the Windows API: GDI is used only to show the result in the window, so the display layer can be replaced in the future (for example with OpenGL or DirectX) without touching the algorithms.

## Project status

Early stage, but already working: Win32 window, 32-bit frame buffer, pixels, lines and text (stroke characters and dot-matrix characters). The first chapter of the book is complete.

![Pixel test](docs/img/test_pixel.png)
![Line test](docs/img/test_lines.png)
![Stroke character test](docs/img/test_3_stroke.png)
![Dot-matrix character test](docs/img/test_4_matrix.png)

## Try it right away

The [`bin`](bin) folder contains four precompiled test programs:

| Program | What it shows |
|---|---|
| `bin/test_1_pixel.exe` | Two identical 256x256 gradients: the first drawn with `PutPixel`, the second copied by reading the first with `ReadPixel`. If they match, writing and reading are correct. |
| `bin/test_2_lines.exe` | A fan of lines from the centre in every direction (horizontal, vertical, diagonal, intermediate slopes), a single point and two lines that go outside the buffer. |
| `bin/test_3_stroke.exe` | Stroke characters: alphabet, digits and punctuation at different scales (1 to 10) and a sentence that goes outside the buffer. |
| `bin/test_4_matrix.exe` | Dot-matrix characters: comparison with the stroke characters at scale 1, overlay of the two methods (if they match, only green is visible), lowercase letters and a sentence that goes outside the buffer. |
| `bin/test_5_displayfile.exe` | Self-test of the display for file reading and writing | `TestDisplayFile` |

> The executables are not digitally signed: Windows SmartScreen or your antivirus may show a warning, as happens with many programs by small developers. If you prefer not to run them, build the sources yourself: [`bin/README.en.md`](bin/README.en.md) explains how to reproduce each test program.

## Available functions

| Function | File | Description |
|---|---|---|
| `CreateFrameBuffer` / `DestroyFrameBuffer` | `src/FrameBuffer.asm` | Create and free the frame buffer (DIB section, 32 bits per pixel, top-down) |
| `ClearBuffer` | `src/FrameBuffer.asm` | Fills the whole buffer with one colour |
| `PutPixel` | `src/FrameBuffer.asm` | Sets a pixel, with bounds checking |
| `ReadPixel` | `src/FrameBuffer.asm` | Reads the colour of a pixel |
| `DrawLineDDA` | `src/Lines.asm` | Draws a segment with the DDA algorithm, in 16.16 fixed point |
| `DrawCharStroke` / `DrawStringStroke` | `src/Text.asm` | Draw a character or a string with the stroke method (segments drawn with `DrawLineDDA`), with an integer scale |
| `DrawCharMatrix` / `DrawStringMatrix` | `src/TextMatrix.asm` | Draw a character or a string with the dot-matrix method (8x8 cells, fixed size) |

Colours are DWORDs in `AARRGGBB` format: the alpha channel (`AA`) is not used and is left at 0, so `00FF0000h` is red.

To create or modify characters, see [docs/en/StrokeFont.md](docs/en/StrokeFont.md) (stroke method) and [docs/en/MatrixFont.md](docs/en/MatrixFont.md) (dot-matrix method).

## Requirements

- Windows
- [MASM32 SDK](http://www.masm32.com/) installed in `c:\masm32`

## Building

From the project folder, in a command prompt:

```bat
make.bat
```

This produces `AsmGraph.exe`. The test drawing shown at startup is chosen in `src/MainWndProc.asm`, as explained in [`bin/README.en.md`](bin/README.en.md).

## Folder structure

```
AsmGraph/
├── AsmGraph.asm        entry point, includes all the other sources
├── README.md           documentation in Italian
├── README.en.md        documentation in English
├── make.bat            builds the main program
├── bin/                precompiled test programs and instructions to reproduce them
├── docs/               guides to create new characters (Italian: StrokeFont.md, MatrixFont.md)
│   ├── en/             English versions of the guides
│   └── img/            images for the documentation
├── inc/                common headers
│   ├── CommonHeader.inc    Windows API includes
│   ├── CommonLib.inc       libraries to link
│   ├── Proto.inc           function prototypes
│   ├── constants.inc       constants and strings
│   ├── structs.inc         data structures
│   ├── globals.inc         global variables
│   ├── StrokeFont.inc      stroke characters (data and table)
│   └── MatrixFont.inc      dot-matrix characters (8x8 cells)
├── src/                sources
│   ├── WinMain.asm                 initialisation and message loop
│   ├── MainWndProc.asm             window message handling
│   ├── RegisterWindowMainClass.asm window class registration
│   ├── FrameBuffer.asm             frame buffer, ClearBuffer, PutPixel, ReadPixel
│   ├── Lines.asm                   line generation (DDA)
│   ├── Text.asm                    stroke characters and strings
│   ├── TextMatrix.asm              dot-matrix characters and strings
│   └── TestDraw.asm                test drawings
└── res/                resources (icons, menus, dialogs)
```

The project is assembled as a **single unit**: `AsmGraph.asm` includes the other files with `include`.

## Development method

**Incremental** development: each function is written and tested on its own before moving on to the next, and every step is a commit.

## Roadmap

- [x] Win32 window skeleton with correct closing
- [x] Fixed-size frame buffer, `ClearBuffer`
- [x] `PutPixel` and `ReadPixel`
- [x] Line generation with the DDA algorithm
- [x] Character generation: stroke method
- [x] Character generation: dot-matrix method
- [x] Documentation in Italian and English
- [ ] Fit the window to the buffer size and handle resizing
- [ ] Continue with the second chapter of the book
- [ ] Bresenham's algorithm (at the end of the book), compared with the DDA
- [ ] Translate the code comments into English (currently in Italian)

## Language of the documentation and of the code

The documentation is available in Italian and in English (`README.md` / `README.en.md`, guides in `docs/` and `docs/en/`). **The comments in the source code are currently in Italian** and will be translated into English in the future.

## References

- Steven Harrington, *Computer Graphics: A Programming Approach*, McGraw-Hill (the Italian edition is titled *Computer Graphics: corso di programmazione*).

This repository does not contain any text, figures or scans from the book: the code is an original implementation of the algorithms it describes. The project is not affiliated with the author or the publisher.

## License

Distributed under the [EUPL v. 1.2](https://eupl.eu/1.2/en) (European Union Public Licence). See the [LICENSE](LICENSE) file.

Licensed under the EUPL
