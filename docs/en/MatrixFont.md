# Dot-matrix characters: how to create or modify characters

> [Versione italiana](../MatrixFont.md)

This guide explains how the characters drawn by `DrawCharMatrix` and `DrawStringMatrix` are built, and how to touch them up or add new ones.

> The comments in the source files are in Italian for now. The code examples in this guide have translated comments.

In the dot-matrix method each character is a small grid of dots, **like a small frame buffer**: drawing it means copying the lit dots of the grid into the frame buffer. The dot size is fixed, so, unlike the [stroke method](StrokeFont.md), the character cannot be enlarged.

| File | Contents |
|---|---|
| `inc/MatrixFont.inc` | Constants and character cells |
| `src/TextMatrix.asm` | `DrawCharMatrix` and `DrawStringMatrix` |
| `src/TestMatrix.asm` | Test procedure |

## The cell

Each character occupies an **8 × 8 dot cell**, stored in **8 bytes**: one byte per row, from the top row to the bottom one. In each byte a bit set to 1 is a lit dot and the leftmost bit (bit 7) is column 0.

The data is written **in binary**, so the drawing is visible right in the source. The letter "H", for example:

```asm
; 72 'H'
    db 10001000b        ; #...#...
    db 10001000b        ; #...#...
    db 10001000b        ; #...#...
    db 11111000b        ; #####...
    db 10001000b        ; #...#...
    db 10001000b        ; #...#...
    db 10001000b        ; #...#...
    db 00000000b        ; ........
```

The characters in this set occupy the **first 5 columns and the first 7 rows** of the cell (a 5 × 7 matrix, the most common size in terminals): row 7 and columns 5 to 7 are left empty, for the space between characters and for descenders.

## The order of the cells

The cells are **consecutive** in memory, starting from `MatrixFont`. The cell of the character with ASCII code *C* starts at offset `(C - MF_FIRST_CHAR) * 8`. So:

- the table starts at code 32 (space) and ends at 90 (`Z`): `MF_GLYPH_COUNT` is 59;
- **no code can be skipped**: every code has its own cell, even if it is not defined (in that case it contains the box);
- right after the last cell there is the "missing" cell (a box), used for codes outside the table.

`MF_ADVANCE` (6) is the horizontal advance in pixels between two characters.

## How to modify a character

Change the bits of the 8 rows and, for convenience, update the drawing in the comment next to them. Then rebuild and look at it with the matrix test.

## How to add a character (for example lowercase letters)

1. Raise `MF_GLYPH_COUNT` up to the code of the last character you want (for lowercase letters, up to `z`: code 122, so `MF_GLYPH_COUNT equ 91`).
2. Add the missing cells **in code order**, after the one for `Z`: six box cells for codes 91 to 96, then one cell for each lowercase letter from 97 (`a`) to 122 (`z`).
3. Until a lowercase letter is drawn, its cell can be a copy of the capital letter.
4. Remove the conversion to uppercase from `DrawStringMatrix` (the `.IF eax >= 'a' && eax <= 'z'` block).
5. Add a string in `src/TestMatrix.asm` to try it.

For lowercase letters, usually the small letters (a, c, e, o...) occupy rows 2 to 6, the ascenders (b, d, f, h, k, l, t) rows 0 to 6 and the descenders (g, j, p, q, y) go down to row 7.

## Relationship with the stroke method

The drawings in this set are **derived from the stroke characters**: the 5 × 7 grid of the strokes coincides with the matrix, and at scale 1 the two methods draw the same pixels. The exceptions are `!` and `?`, touched up by hand because at this scale the strokes would not leave the gap between the stem and the dot.

## Current limitations

- Fixed size: to enlarge text you need the stroke method.
- Unlit dots are not drawn (transparent background): if you need a background colour for the character, a parameter has to be added.
- All characters advance by 6 pixels (no proportional spacing).

## Contributions

The drawings in the initial set are original to AsmGraph. If you want to contribute new characters, they must be original works or drawings under a licence compatible with the EUPL: do not copy character tables from books or from copyrighted fonts.
