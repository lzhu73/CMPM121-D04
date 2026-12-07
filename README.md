# Under the Sea

A small 3D snake game set in a cave by the sea. Guide the sea serpent through three caves and eat as many fish as you can. Each fish adds one point and one body segment, so getting back out of a narrow passage gets harder as you grow.

Deployed Page:
[Under the Sea](https://lzhu73.github.io/CMPM121-D04/)

![Sea serpent on the cave board](<Screenshot 2026-12-03 at 1.26.54 PM.png>)

## User Documentation
### How to Play

- **Move.** Click inside the game and press an arrow key to start. The serpent keeps moving. Use the arrow keys to turn.
- **Eat.** Swim onto a fish to grow and score. Hitting a wall or your own body ends the run.
- **Restart.** Press Space or Enter after a crash to replay the current level.
- **Change levels.** Press N to start the next cave. After Split Cave, N takes you back to Tide Pool.

### Powerups

| Powerup | What it does |
| --- | --- |
| Shrimp Rush | Collect the shrimp to swim faster for six seconds. |
| Octopus Ink | Collect the octopus to slow down for six seconds. |
| Water Boost | Swim faster while your head is on a water tile. This also works while a pickup is active. |

### Run Locally

Install Git, Deno, and uv. The first setup needs internet access to download Godot and its web export template.

```shell
git clone https://github.com/lzhu73/CMPM121-D04.git
cd CMPM121-D04
deno task setup
deno task dev
```

To check the project and play the web build locally, run the commands below and open the local URL printed by the preview server.

```shell
deno task ci
deno task preview
```

## Developer Documentation

- `core/` holds the board, movement, session, level parser, and powerup rules.
- `app/` handles keyboard input, the camera, the score display, and the 3D board.
- `levels/` holds the cave layouts. Add a numbered text file to add a level.
- `tools/build_art.py` builds the serpent, tiles, and pickups. After changing a model, run `deno task art` and use `deno task kit` to inspect it. On an Intel Mac, use `deno task art:lts` to rebuild.
- `tests/` holds the headless tests. Run `deno task import` after a fresh setup, then `deno task test` to run the tests on their own.

To add a tile kind, give it a board rule, a matching mesh name, and a character in the level legend. [Adding a tile kind in DESIGN.md](DESIGN.md#adding-a-tile-kind)

