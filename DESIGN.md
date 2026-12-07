# Design

## Target

Our creature is a Sea Serpent, he it eats fish and lives in a cave by the sea. We want it to feel like our serpent is just looking for food and trying not to get knocked out by the wall.

## Menu choices

| Item | Group | Done when |
| --- | --- | --- |
| Powerups | Systems | All three effects use the same method and each has a test. We can add a fourth speed effect by writing its class and registering it. |
| Levels in text files | Language | The game loads three different caves from text. Adding a level only takes a new text file. A test loads every level and checks that the starting body has room. |

### Powerups

Shrimp Rush and Octopus Ink change speed for six seconds after collection.
Water Boost applies while the head is on water and stacks with either pickup.
Each class in `core/powerups.gd` implements `multiplier(tile, effect)`.
Register another pickup in `pickups` or a terrain effect in `terrain`.
The tests are in `tests/session_test.gd`.

### Levels in text files

Tide Pool, Reef Pass, and Split Cave are in `levels/`. Each character describes one cell. The game reads the filenames in sorted order, so to add a fourth cave, copy a level to `levels/04_new_cave.txt` and edit the layout. Keep the rows the same width. Leave the center cell and the three cells to its left clear for the starting body.

`tests/level_test.gd` loads every text level and checks each starting body cell against the board. It also checks known cells in Tide Pool, so swapping the meanings of two symbols would show up in a test.

## Words we use

Each word your project uses, what it means, and where it lives in code. A few are
already here from the starter; keep them accurate as you change things.

| Word | Meaning | In code |
| --- | --- | --- |
| cell | one square of the grid | `Vector2i` |
| session | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd` |
| tick | one step of the rules; the dragon moves one cell | `Session.tick()`, `Dragon.tick()` |
| tile kind | what a cell is made of, such as `floor` or `wall` | `Board.TILES`, `TILES` in `tools/build_art.py` |
| piece | one model in the kit: head, straight, turn, tail | `Kit.Piece`, `PIECES` in `tools/build_art.py` |
| food | the fish collectible placed on random free cells that grows the sea serpent and adds 1 to the score | `Session.food`, `Session._place_food`() in `core/session.gd`, `"food"` in `tools/build_art.py` |
| water | a passable tile kind that gives the sea serpent a speed boost | `"water"` in `Board.TILES` (`core/board.gd`)|
| level | a cave layout loaded from a `.txt` file that builds a `Board` | `Level.load_board()` in `core/level.gd`, `levels/*.txt` |

## Where things live

- `core/dragon.gd` stores the body and queues turns. `core/session.gd` checks what the head hits after each move and updates the run.
- `core/board.gd` defines which tiles are solid. `core/level.gd` reads the level text into a board.
- `app/main.gd` passes arrow keys to the session, calls each tick, and shows the serpent, pickups, and score. `app/stage.gd` draws the terrain.
- `tools/build_art.py` builds the meshes and materials in `art/dragon_kit.glb`. Change the Python builder to make an art change reproducible.

## Adding a tile kind

1. Pick a name and an unused character. For example, use `rock` and `R` for a solid rock.
2. In `core/board.gd`, add `"rock": {"solid": true}` to `Board.TILES`. The collision check already calls `board.is_solid()`.
3. In `tools/build_art.py`, add a mesh builder such as `build_rock(bm)`. Use `build_wall(bm)` as a starting point. Register `"rock": build_rock` in the Python `TILES` dictionary. The stage looks up the mesh by the exact tile name.
4. In `core/level.gd`, add `"R": "rock"` to `LEGEND`. Replace a cell in a level with `R` and keep the starting body clear.
5. In `tests/level_test.gd`, check that the edited cell loads as `rock` and is solid. In `Session._spawn_powerup()`, use `board.is_solid(cell)` for the spawn check when adding another solid kind. The current check specifically excludes walls.
6. Run `deno task art`, then `deno task ci`. Open the level with `deno task dev` and check the tile's appearance and collision.

## Patterns, and what they bought us

- **Strategy.** Shrimp Rush, Octopus Ink, and Water Boost each decide when their multiplier applies. To add another speed effect, give it the same method and register it in `pickups` or `terrain`. The movement loop can use it as written.
- **Flyweight.** Each straight segment uses the same straight mesh. Growing by one segment needs another position and rotation for the mesh. The stage also groups cells of the same tile kind into a single `MultiMesh`.

## One idea we carried over

- **Problem.** In D3 we wanted to check what happened when a player gathered something. In D4 we wanted to check what happened when the serpent ate a fish. If those rules lived in the drawing code, both tests would need a running game screen.
- **Practice.** We kept the rules in `core/` and let the client draw the result. A D4 test can put a fish directly in front of the head, advance one tick, and check the score and body length.
- **Mechanism.** In D3 our boundary check followed TypeScript imports to catch Phaser leaking into the core. GDScript classes can refer to each other by `class_name` without an import. Here the check reads what each core script extends and looks for engine names such as `Input`. The rules run as `RefCounted` objects in headless Godot.

## Sources we relied on

| Claim | Source | How we checked it |
| --- | --- | --- |
| Blender's glTF exporter can preserve partial material transparency through the Principled shader's Alpha input. | [Blender 5.2 glTF exporter manual, Alpha Modes](https://docs.blender.org/manual/en/5.2/addons/import_export/scene_gltf2.html#alpha-modes) | The builder sets Water opacity to 0.1. The exported GLB has `alphaMode: BLEND`. After importing it in Godot 4.7.2, the water mesh's material still reports an alpha of 0.10. The transparent tile lets us see the serpent on water. |
| A web export can include plain text level files through the non-resource include filter. | [Godot 4.7, Resource options](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_projects.html#resource-options) | Our Web preset includes `levels/*`, the same folder the game scans for its cave layouts. |

