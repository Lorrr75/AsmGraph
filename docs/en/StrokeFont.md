# Stroke characters: how to create or modify characters

> [Versione italiana](../StrokeFont.md)

This guide explains how the characters drawn by `DrawCharStroke` and `DrawStringStroke` are built, and how to add new ones (for example lowercase letters) or touch up the existing ones.

> The comments in the source files are in Italian for now. The code examples in this guide have translated comments.

The "stroke" method describes each character as a series of line segments, like the strokes of a pen. Each segment is drawn with `DrawLineDDA`, and multiplying the coordinates by a scale factor makes the character larger.

The files involved are:

| File | Contents |
|---|---|
| `inc/StrokeFont.inc` | Constants, character drawings and character table |
| `src/Text.asm` | `DrawCharStroke` and `DrawStringStroke` |
| `src/TestStroke.asm` | Test procedure |

## The grid

Each character is drawn on a grid of points:

- **x** from 0 to 4, **y** from 0 to 6;
- **y grows downwards**, like the screen;
- the origin (0,0) is the **top-left** corner of the cell;
- the character is 4 units wide, and the advance to the next character is 6 units (`SF_ADVANCE`), which leaves 2 units of space.

```
  x: 0 1 2 3 4
y=0  . . . . .
y=1  . . . . .
y=2  . . . . .
y=3  . . . . .      (units are multiplied by the scale:
y=4  . . . . .       at scale 3, one unit is 3 pixels)
y=5  . . . . .
y=6  . . . . .
```

## The data format

A character's data is a sequence of **points**, each made of two bytes: `x, y`. Two special bytes control the "pen":

| Marker | Value | Meaning |
|---|---|---|
| `SF_PENUP` | `0FEh` | lifts the pen: the next point is a move, with no drawing |
| `SF_END` | `0FFh` | end of the character's data |

The reading rules are:

1. the **first point** of each stroke is only a move of the pen;
2. every **following** point draws a segment from the previous point;
3. after an `SF_PENUP` the next point is again a move;
4. `SF_END` ends the character.

Coordinates must therefore be between **0 and 253**, because `0FEh` and `0FFh` are reserved for the markers.

### Example: the letter "H"

```asm
G_H     db 0,0, 0,6, SF_PENUP       ; left stem
        db 4,0, 4,6, SF_PENUP       ; right stem
        db 0,3, 4,3, SF_END         ; crossbar
```

Three separate strokes: after each `SF_PENUP` the pen moves without drawing. A continuous character, such as "L", has a single stroke:

```asm
G_L     db 0,0, 0,6, 4,6, SF_END    ; from top to bottom, then to the right
```

### An empty character, and a dot

- The **space** has no points: `G_Space db SF_END`.
- An **isolated dot** cannot be drawn with a single point (the first point is only a move) nor with two coinciding points (at any scale it would be a single pixel, invisible when enlarged). Use a **short segment**, as for the full stop:

```asm
G_Dot   db 2,5, 2,6, SF_END
```

## The character table

`StrokeGlyphTable` is a table of addresses: element number *n* points to the data of the character with ASCII code `SF_FIRST_CHAR + n`, that is `32 + n`.

```asm
StrokeGlyphTable    dd OFFSET G_Space   ; 32 ' '
                    dd OFFSET G_Excl    ; 33 '!'
                    dd OFFSET G_Missing ; 34 '"'
                    ...
```

- Undefined characters point to `G_Missing`, a box, so you can immediately see that something is missing.
- A code outside the table (below 32 or above the last one) is drawn as `G_Missing`.
- `SF_GLYPH_COUNT` is the number of elements in the table. Today it is 59: from code 32 (space) to 90 (`Z`).

## How to add lowercase letters (complete example)

Today `DrawStringStroke` draws lowercase letters as uppercase. To get real lowercase letters you need five steps.

### 1. Draw the characters

For lowercase letters it is convenient to use these guidelines on the same grid:

| Line | y |
|---|---|
| Height of ascenders (b, d, f, h, k, l, t) | 0 |
| Height of small letters (a, c, e, o...) | 2 |
| Baseline | 6 |
| Descenders (g, j, p, q, y) | down to 8 |

Two examples, the "o" and the "i":

```asm
; 'o'
G_o     db 1,2, 3,2, 4,3, 4,5, 3,6, 1,6, 0,5, 0,3, 1,2, SF_END

; 'i'
G_i     db 2,2, 2,6, SF_PENUP
        db 2,0, 2,1, SF_END         ; the dot
```

Put these data in `inc/StrokeFont.inc`, in the `.data` section, together with the others.

### 2. Extend the table up to the code of `z` (122)

After the element for `Z` (code 90) add the elements for codes 91 to 122. The six characters between `Z` and `a` (`[ \ ] ^ _` and the backtick) are not defined:

```asm
        dd OFFSET G_Missing   ; 91 '['
        dd OFFSET G_Missing   ; 92 '\'
        dd OFFSET G_Missing   ; 93 ']'
        dd OFFSET G_Missing   ; 94 '^'
        dd OFFSET G_Missing   ; 95 '_'
        dd OFFSET G_Missing   ; 96 '`'
        dd OFFSET G_A         ; 97 'a'  temporary: uses the capital letter
        dd OFFSET G_B         ; 98 'b'  temporary: uses the capital letter
        ...
        dd OFFSET G_i         ; 105 'i'
        ...
        dd OFFSET G_o         ; 111 'o'
        ...
        dd OFFSET G_Z         ; 122 'z'  temporary: uses the capital letter
```

Until a lowercase letter is drawn, its element points to the **corresponding capital letter**: the text stays readable and you can improve one character at a time.

### 3. Update the number of elements

```asm
SF_GLYPH_COUNT  equ 91      ; from 32 (space) to 122 ('z')
```

### 4. Remove the conversion in `DrawStringStroke`

In `src/Text.asm`, delete (or comment out) this block, which turned lowercase letters into capitals:

```asm
        .IF eax >= 'a' && eax <= 'z'
            sub     eax, 32                     ; lowercase -> uppercase
        .ENDIF
```

(In the source file the comment on the `sub` line is still in Italian: `minuscola -> maiuscola`.)

### 5. Try it

Add a string in `src/TestStroke.asm` that uses the new characters, for example `"oi Oi oOiI"`, and check that each character looks the way you drew it.

> **Note on descenders.** Characters that go below the baseline (y down to 8) extend past the 6-unit-high cell. To write several lines, leave a vertical distance of at least 9 units per scale step between one line and the next.

## Other characters (accented letters, symbols)

The same scheme works for any code: the table just has to reach that code. Italian accented letters (à, è, é, ì, ò, ù) have codes above 127, which depend on the character set (code page) the source is saved with: if the file is in ANSI format (Windows-1252), `à` is 224. In that case the table would have to reach 255, with all the intermediate elements.

## Design tips

- A good result needs few points: curves are approximated with chamfered corners, as in the "O" (an octagon).
- Horizontal, vertical and 45° segments come out cleaner, but `DrawLineDDA` also draws the other slopes well.
- Avoid unnecessary `SF_PENUP`: each extra stroke is a small cost every time a character is drawn.
- Sketch on graph paper first, 5 columns by 7 rows, then copy the coordinates.
- Try the character at **different scales** (1, 3, 6, 10): flaws invisible at scale 1 show up when enlarged.

## Current limitations

- All characters have the same advance (6 units): there is no proportional spacing, so an "i" takes as much room as an "M".
- The scale is an integer.
- There is only one character table. An idea for the future is to pass `DrawCharStroke` a pointer to a table, to allow several fonts.

## Contributions

The drawings in the initial set are original to AsmGraph. If you want to contribute new characters, they must be original works or drawings under a licence compatible with the EUPL: do not copy character tables from books or from copyrighted fonts.
