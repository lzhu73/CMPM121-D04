# Design

Fill this in as you go. Your partner, future teammates, and the review bot read it
to learn where your project is headed. Replace each _italic prompt_.

## Target

Our creature is a Sea Serpent, he it eats fish and lives in a cave by the sea. We want it to feel like our serpent is just looking for food and trying not to get knocked out by the wall.

## Menu choices

| Item | Group | Done when |
| --- | --- | --- |
| Powerups | Systems | Each of our three speed effects has a class and a test. A fourth effect only needs to be registered. |
| Levels in text files | Language | Make at least three levels with different terrain setups |

## Powerups

Shrimp Rush and Octopus Ink change speed for six seconds after collection.
Water Boost applies while the head is on water and stacks with either pickup.
Each class in `core/powerups.gd` implements `multiplier(tile, effect)`.
Register another pickup in `pickups` or a terrain effect in `terrain`.
The tests are in `tests/session_test.gd`.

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

- Rules (`core/`): `core/session.gd`, `core/board.gd`, and `core/dragon.gd` own the grid rules like the movement, food, collisions, and tile types.
- Drawing & Input: (`app/`): `app/main.gd` listens for keyboard presses to call `session.turn()`, steps the game forward with `session.tick()`, and reads `session` state (`dragon.body`, `food`, `score`, `over`) to draw the 3D scene and HUD.

## Adding a tile kind

- To make a new tile we first designed it in 'tools/build_art.py' and then added it in out levels using text files.
- Another way of doing it would be to design it in 'tools/build_art.py' and then build it in 'core/board.gd' by adding the tiles name to TILES dictionary and the defining the rules of the tile.

## Patterns, and what they bought us

_Each pattern you used on purpose, where it is, and what it made easier (or harder).
Where a SOLID principle explains why it helped (for example, open/closed: a new tile
kind or powerup is added, not edited in), say which one._

## One idea we carried over

_Pick one idea you used earlier this quarter in TypeScript (for example a Command queue,
a core kept apart from the framework, data-driven content, or a boundary gate) and
describe its transfer at three levels:_

- _**The problem:** what goes wrong without it, in any engine or language._
- _**The practice:** what we do about it, the same here as in our TypeScript Demos._
- _**The mechanism:** how Godot, GDScript, or Blender does it, and what changed from
  TypeScript (what got easier, what got harder, what we had to give up)._

## Sources we relied on

Claims about how Godot or Blender behaves, checked against the documentation for the
versions we run (Godot 4.7, Blender 5.2). Add a row when a decision depends on one.

| Claim | Source (link) | How we checked it |

| Help add more properites to our tiles | https://docs.blender.org/manual/en/5.2/render/shader_nodes/shader/principled.html | Our water tiles are transparent so you can see food and the snake when in it |
