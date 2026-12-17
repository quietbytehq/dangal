<img src="icon.png" width="128" align="right" alt="Dangal icon">

# Dangal

*Dangal* means a wrestling bout. It's a 2D arcade fighting game made in Godot 4.5: ten fighters from around the world, each with his or her own animated home stage, special moves, an ultra with a cinematic cut-in and a signature throw. Fight the CPU around a world map in **Arcade**, or a friend in **Versus**.

![Dangal — Hunza Valley](docs/art_hunza.png)

The character art and animation come from AI-generated video, cut frame by frame into sprite sheets. The voices, announcer, sound effects and music were generated with ElevenLabs. The fighters and stages are original to this game.

## Screenshots

| | |
|---|---|
| ![A blocked blow in the Pink Mosque](docs/screenshots/fight.jpg) | ![Rustam charges a special in the Hunza Valley](docs/screenshots/special.jpg) |
| ![The fighter select screen and world map](docs/screenshots/select.jpg) | ![A painted page from the arcade story](docs/screenshots/story.jpg) |

![The White Demon, the arcade's last fight](docs/screenshots/white_demon.jpg)

## Download

Get the latest build from **[Releases](https://github.com/quietbytehq/dangal/releases)**:

| Platform | File | How |
|---|---|---|
| Linux (any distro) | `Dangal-<version>-x86_64.AppImage` | `chmod +x` it, then run it |
| Ubuntu / Debian | `dangal_<version>_amd64.deb` | `sudo apt install ./dangal_<version>_amd64.deb`, then find **Dangal** in your apps |
| Windows 10/11 | `Dangal-<version>-Setup.exe` | Run the installer; it adds Start Menu and desktop shortcuts and an uninstaller |

To run it from source, open `project.godot` in Godot 4.5 and press **F5**.

## Fighters

| Fighter | Home | Style | Special | Kick special | Ultra | Throw |
|---|---|---|---|---|---|---|
| **Rustam** | Tehran, Iran | Street brawler | Storm Fist | Hurricane Kick | Lightning Storm | Pahlavan Suplex |
| **Baba Sher** | Hunza, Pakistan | Mountain wrestler | Earthquake | Avalanche | Mountain Breaker | Sher Power Slam |
| **Tiago** | Rio de Janeiro, Brazil | Jiu-jitsu grappler | Jaguar Shot | Flying Armbar | Rio Submission | Capoeira Launch |
| **Mei Lin** | Chengdu, China | Wushu master | Phoenix Palm | Lotus Whirlwind | Dragon Dance | Dragon Palm Toss |
| **Jameel** | Dagestan, Russia | Sambo striker | Mountain Eagle | Avalanche Kick | Lion of Dagestan | Dagestan Spike |
| **Samandar Khan** | Kabul, Afghanistan | Pashtun brawler | Patu Snare | Buzkashi Charge | Hindu Kush Avalanche | Buzkashi Fling |
| **Finn Doyle** | County Clare, Ireland | Bare-knuckle boxer | Shamrock Straight | Cliffs of Moher | Banshee's Wail | Hurling Launch |
| **Laxman Rao** | Varanasi, India | Kalari coder | Blue Screen | Ctrl Alt Delete | System Crash | Force Quit |
| **Buck McCraw** | Amarillo, Texas, USA | Rodeo brawler | Lasso Snare | Bull Rush | Golden Stampede | Hog-Tie Slam |
| **Lekan Ole Sankale** | Narok, Maasai Mara, Kenya | Maasai rungu warrior | Rungu Quake | Savannah Whirlwind | Tembo Charge | Adumu Launch |

Every fighter also has a jab, a kick, crouching and jumping attacks and a block. The full move list is in **HOW TO PLAY** in the game.

## Stages

- **Karachi Rooftop**
- **Hunza Valley** (home of Baba Sher)
- **Amazon Jungle** (home of Tiago)
- **China Temple** (home of Mei Lin)
- **Dagestan Village** (home of Jameel)
- **Shiraz Pink Mosque** (home of Rustam)
- **Kabul Kite Rooftop**
- **Old Kabul Airfield** (home of Samandar)
- **Wild Atlantic Coast** (home of Finn)
- **Ganga Ghat, Varanasi** (home of Laxman)
- **Texas Ranch, Amarillo** (home of Buck)
- **Maasai Village, Narok** (home of Lekan)

Every stage is an animated loop with its own music and crowd, and its own props: crates, clay pots, barrels, baskets, copper pots and firewood. They wobble and slide when you bump them, tumble when hit, and shatter when you smash them with attacks, specials, or your opponent's body.

## Controls

**How to Play (PDF):** [docs/Dangal-How-to-Play.pdf](docs/Dangal-How-to-Play.pdf) — controls, moves and scoring on one page.

| Action  | Player 1 keyboard | Player 2 keyboard | Joypad (Xbox / PlayStation) |
|---------|-------------------|-------------------|-----------------------------|
| Move    | A / D             | ← / →             | D-pad or left stick         |
| Jump    | W                 | ↑                 | Up                          |
| Crouch  | S                 | ↓                 | Down                        |
| Punch   | J                 | Numpad 1          | X / Square                  |
| Kick    | K                 | Numpad 2          | A / Cross                   |
| Special | L                 | Numpad 3          | B / Circle                  |
| Ultra   | I                 | Numpad 4          | Y / Triangle                |
| Pause   | Enter or Esc      | Enter             | Start                       |
| Back (menus) | K or Esc     |                   | A / Cross, or Back          |
| Full screen | F11 or Alt+Enter |                |                             |

- Joypad 1 controls player 1 and joypad 2 controls player 2.
- **Arcade** mode sends you around the world to beat every other fighter on his home stage. **Versus** mode is for two players; F2 switches player 2 between the CPU and a human.
- **Options** (title screen): CPU level (Easy, Normal, Hard), window or full screen, music and sound volume. They are remembered between runs.
- **Special:** Down, Down-Forward, Forward + Punch, or the Special button. It has a short cooldown.
- **Kick special:** Down, Down-Forward, Forward + Kick, or Forward + Special.
- **Ultra:** the blue meter under your health fills as you hit, get hit and block. When it reads ULTRA READY, press Ultra.
- **Block:** hold away from your opponent, standing or crouching; every attack can be blocked. Your fighter raises a guard when an attack is coming. Blocked hits do 10% damage.
- **Air attacks:** press Punch or Kick during a jump.
- **Jump over:** jump towards your opponent to sail over his head and land behind him.
- The fighters can't walk through each other; they push each other along instead.
- The full list of controls and moves is in **HOW TO PLAY**, on the title screen and in the pause menu.
- **Throw:** up close, Forward + Punch. The fighter seizes his opponent, heaves him overhead and slams him down. Throws can't be blocked.
- **Leaping move:** Down + Special, for the four fighters who have one: Rustam's **Simurgh Rising** and Finn's **Emerald Uppercut** (leaping uppercuts that also knock a jumper out of the air), Jameel's **Caucasus Knee** (a flying knee) and Baba Sher's **Markhor Charge** (a flying headbutt across the floor).
- **Story:** in Arcade every fighter has a story told in painted pictures: before the first fight, before each opponent, and at the end. Punch or Enter turns the page, Kick skips.
- **The last fight:** beat all nine and the White Demon is waiting on Mount Damavand. He is nearly twice your size and hits twice as hard, cannot be thrown and shrugs off light blows, but he is slow and never jumps. Arcade only.
- **Continues:** an arcade run has three continue diamonds. After a lost match you have ten seconds to spend one and fight the same opponent again.
- **Combos:** hits that land while the opponent is still reeling count towards a combo.

Matches are best of three rounds, with 99 seconds per round. Before each match the two fighters call each other out in close-up. The round winner strikes his own victory pose, the announcer calls **YOU WIN** or **YOU LOSE** (or **PLAYER 1 / 2 WINS** in versus), and the winner taunts the beaten loser. Press Punch or Enter to skip either screen.

## Project layout

```
assets/<fighter>/   sprite sheets + <fighter>_sprites.json (frame size, fps, feet anchor)
assets/stage/       stage backgrounds (still images + looping .ogv videos)
assets/vfx/         effect sheets drawn with additive blending (chi orb, fire burst, rocks, lightning)
assets/portraits/   close-ups for the versus and victory screens, and the small select-screen faces
assets/title/       logo and one title-screen picture per fighter
assets/audio/       announcer, fighter voices, sfx, music (.ogg)
scripts/
  characters.gd     roster: stats, attacks, specials (add new fighters here)
  controls.gd       keyboard + joypad input map (autoload)
  sound.gd          sfx, voices, announcer, music (autoload)
  sprite_library.gd builds SpriteFrames from the sheets
  fighter.gd        movement, attacks, hitboxes, blocking, combos, CPU
  fireball.gd       special-move projectiles (fireball, shockwave)
  ultra_fx.gd       ultra moves (beams, ground waves, charges)
  ambience.gd       small code-drawn details over some stages (kites, birds, petals)
  vfx.gd            additive effect animations
  prop.gd           breakable / movable stage props (+ prop_piece.gd fragments)
  main.gd           title, options, character + stage select, world map, rounds, pause, HUD
tools/              the sprite pipeline (frame extraction, background removal, packing)
```

## Adding a fighter

1. Generate the animations (idle, walk, jab, roundhouse, crouch_punch, crouch_kick, jump, jump_punch, jump_kick, special, kick_special, ultra, block, crouch_block, hit, knockdown) as short clips on a plain background. Each clip should start from the same reference image.
2. Run `tools/cut_move.py` for each clip, then `tools/pack_char.py` to build the sheets in `assets/<id>/` (it trims and packs them with `tools/trim_sheets.py`).
3. Put the voice lines in `assets/audio/<id>/`, the close-ups (`<id>_callout.jpg`, `<id>_win.jpg`, `<id>_beaten.jpg`) in `assets/portraits/` and the title picture in `assets/title/<id>.jpg`. Add the fighter to `tools/make_faces.py` and run it to cut the select-screen face.
4. Add an entry to `Characters.DATA` and its id to `Characters.ROSTER`.

## Releasing

Bump `config/version` in `project.godot` and the two version lines in `export_presets.cfg`, and write the notes in `release_notes/v<version>.md` (first line `# Title`). Then push the tag `v<version>`, or run the *Build and release* workflow by hand with the tag filled in. GitHub Actions tests the game, exports the Linux and Windows builds and attaches them to the release. A run without a tag is a test build with screenshots.

## License

Apache-2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
