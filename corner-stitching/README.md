# Corner-Stitching Layout Engine

A C++ implementation of **corner stitching** (Ousterhout, 1984), the tile-based data structure used in
layout editors such as Magic. The whole layout plane is covered by non-overlapping rectangular tiles,
either **block tiles** or **space tiles**. Each tile keeps four "stitches" (pointers) to its neighbors at
its corners:

```
          tr (top-right, upward)
            ↑
lb ← [   tile   ] → rt (right-top, rightward)
            ↓
          bl (bottom-left, downward)
```

## Features

- **Point finding**: from a starting tile, walk vertically and horizontally along stitches until the
  tile containing point (x, y) is reached.
- **Block insertion**: find the tile at the new block's lower-left corner, split the space tiles it covers
  horizontally (`SplitH`) and vertically (`SplitV`), replace them with the block tile, then merge
  vertically adjacent space tiles that can be combined again (`Merge`), so the plane stays in its
  canonical, maximal-horizontal-strip form.
- **Neighbor counting**: for each block, count the adjacent block tiles and space tiles around its
  boundary.

## Build & run

```bash
make
./corner_stitching examples/example.in out.txt
```

## Input format

```
<outline width> <outline height>
<block id> <x> <y> <width> <height>     # insert a block (lower-left corner at x, y)
P <x> <y>                               # query the tile that contains point (x, y)
```

## Output format

```
<total number of tiles>
<block id> <adjacent block tiles> <adjacent space tiles>    # one line per block, by id
<x> <y>                                                     # lower-left corner of each queried tile
```

## Example

`examples/example.in` puts two blocks in a 10 × 8 outline and queries two points:

```
10 8
1 1 1 3 2
2 5 2 2 4
P 2 2
P 8 7
```

Output (`examples/example.out`): the plane is split into 9 tiles; each block touches 5 space tiles and
no other block; point (2, 2) lies in block 1, whose lower-left corner is (1, 1); point (8, 7) lies in
the space tile starting at (0, 6).

```
9
1 0 5
2 0 5
1 1
0 6
```
