# Test programs

> [Versione italiana](README.md)

Precompiled executables to see the results without installing anything. Every program is the same AsmGraph, with a different test drawing active at startup. Tests are numbered in order of creation: `test_N_name.exe`.

| Test | Executable | What it shows | Test function (in `src/TestDraw.asm`) |
|---|---|---|---|
| 1 | `test_1_pixel.exe` | Two identical 256x256 gradients: the first drawn with `PutPixel`, the second copied by reading the first with `ReadPixel` | `TestDraw` |
| 2 | `test_2_lines.exe` | A fan of lines from the centre in every direction, a single point and two lines that go outside the buffer (`DrawLineDDA`) | `TestLines` |
| 3 | `test_3_stroke.exe` | Stroke characters: alphabet, digits and punctuation at scales 1 to 10 and a sentence that goes outside the buffer (`DrawStringStroke`) | `TestStroke` |
| 4 | `test_4_matrix.exe` | Dot-matrix characters compared with the stroke characters at scale 1, overlay of the two methods, lowercase letters and a sentence that goes outside the buffer (`DrawStringMatrix`) | `TestMatrix` |
| 5 | `test_5_displayfile.exe` | Display file self-check: writes some commands, reads them back and checks them (green OK lines, red ERRORE lines; the on-screen text is in Italian) | `TestDisplayFile` |
| 6 | `test_6_houses.exe` | The interpreter: a frame on the edges of the buffer, a line that goes outside the buffer and three houses drawn with relative commands | `TestHouses` (with `House`) |
| 7 | `test_7_frames.exe` | Display control: a moving house redrawn by a timer, first erasing the screen and then leaving a trail | `TestFramesStart` and `TestFramesTick` |

## How to reproduce them

1. Open `src/MainWndProc.asm` and look for `WM_CREATE`. Right after `ClearBuffer` there are the test calls, all commented out. Each one shows the test number and the executable name, for example (the comments in the source are in Italian for now):

   ```asm
   ;   invoke TestLines, ADDR g_fb   ; richiama i test disegno linee   [Test   2] test_2_lines.exe
   ```

2. Remove the `;` in front of **one** call only (the test you want to see).
3. Build with `make.bat`.
4. The result is `AsmGraph.exe`: copy it here into `bin` with the name shown in the comment.

The test calls do not all have the same form: tests 5 and 6 use `ADDR g_fb`, while **test 7** uses a timer, so the call in `WM_CREATE` is `TestFramesStart` with `hWnd`, and `MainWndProc` needs the `WM_TIMER` branch that calls `TestFramesTick`. The comment on each line shows how it is called.

## Adding a new test

1. Write the test procedure in `src/TestDraw.asm` and its prototype in `inc/Proto.inc`.
2. In `WM_CREATE` add the call, commented out, with the tag `[Test N] test_N_name.exe`.
3. Add a row to the table above.

> The executables are not digitally signed: Windows SmartScreen or your antivirus may show a warning.
