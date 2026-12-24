[![Windows build](https://github.com/Stux0day/blip-blop/actions/workflows/windows.yml/badge.svg)](https://github.com/Stux0day/blip-blop/actions/workflows/windows.yml)
[![Linux build](https://github.com/Stux0day/blip-blop/actions/workflows/linux.yml/badge.svg)](https://github.com/Stux0day/blip-blop/actions/workflows/linux.yml)

# Quick start

Download the game from the
[latest release](https://github.com/Stux0day/blip-blop/releases/latest):

- **Windows** (`BlipnBlop-<version>-win64.zip`): unzip it, open the `BlipnBlop`
  folder and double-click `blipblop.exe`. Nothing else to install.
- **Linux** (`BlipnBlop-<version>-linux-x64.tar.gz`): it needs glibc 2.34 or later
  and the SDL2 and SDL2_mixer libraries
  (`sudo apt install libsdl2-2.0-0 libsdl2-mixer-2.0-0` on Debian or Ubuntu), then:

  ```sh
  tar -xzf BlipnBlop-*-linux-x64.tar.gz
  cd BlipnBlop && ./blipblop
  ```

To build it yourself instead, run `windows\build.ps1` on Windows or
`linux/build.sh` on Linux from the repository root (requirements below), then
start the game from `windows\BlipnBlop` or `linux/BlipnBlop`:

```powershell
powershell -ExecutionPolicy Bypass -File windows\build.ps1
```

```sh
linux/build.sh
cd linux/BlipnBlop && ./blipblop
```

Always start the game from its own folder: it looks for its `data` folder in the
current directory, so started from anywhere else it stops with a "Cannot open the
file data/..." error. From a terminal, `cd` into that folder first. For a shortcut,
set the working directory ("Start in" on Windows) to that folder.

| Action    | Player 1   | Player 2                      |
|-----------|------------|-------------------------------|
| Move, aim | Arrow keys | Q up, S down, D left, F right |
| Fire      | Left Ctrl  | Tab                           |
| Jump      | Left Alt   | G                             |
| Cow bomb  | Space      | H                             |
| Pause     | Esc        | Esc                           |

The cow bomb unlocks after the first level. Keys can be changed in OPTIONS >
PLAYER 1 CONTROL and PLAYER 2 CONTROL, and OPTIONS > TOGGLE FULLSCREEN switches
to fullscreen. Command-line options: `/safe` starts in a window whatever the
settings, `/quiet` turns the music off.

# Building on Windows (Visual Studio)

You need Visual Studio 2022 or 2026, or its Build Tools, with the "Desktop
development with C++" workload. `windows\build.ps1` downloads the official SDL2
and SDL2_mixer Visual C++ builds, compiles the game (x64, Release) and installs
it in `windows\BlipnBlop`; add `-Prefix <folder>` to install it elsewhere.

The C/C++ runtime is linked statically: to play on another PC, copy the whole
`BlipnBlop` folder, there is nothing else to install.

GitHub Actions builds every push to `master` the same way on a clean Windows
machine, and keeps the built game as a downloadable artifact of the run for 30 days.

# Building on Linux

You need a C++ compiler, CMake, and the SDL2 and SDL2_mixer development files. On
Debian or Ubuntu:

```sh
sudo apt install build-essential cmake libsdl2-dev libsdl2-mixer-dev
```

On other distributions, install their equivalent packages. Then run
`linux/build.sh`: it compiles the game (Release) and installs it in
`linux/BlipnBlop`; pass another folder as argument to install it elsewhere.

GitHub Actions builds every push to `master` on Ubuntu 22.04 and on the latest
Ubuntu, starts the game on a virtual screen, and keeps the built game
(`BlipnBlop-linux-x64.tar.gz`) and a screenshot as artifacts for 30 days. The
Ubuntu 22.04 build needs glibc 2.34 or later (Ubuntu 22.04, Debian 12, Fedora 35
and later) and the SDL2 and SDL2_mixer libraries
(`sudo apt install libsdl2-2.0-0 libsdl2-mixer-2.0-0` on Debian or Ubuntu).

# Changes in this fork

- MSVC build: missing `#include <cstdio>` in `fake_fmod.cpp`.
- Pause menu: `PauseMenu::ProcessEvent()` returned no value when no key was pressed.
- Player 1 jumps with Left Alt by default, as in 2002 (the SDL port had mapped
  it to the Menu key, missing on many keyboards).
- `data/bb.cfg` removed: it used an older format without the fullscreen flag,
  which shifted every key binding. The game writes a new one when it exits.
- Fullscreen no longer changes the screen resolution, the window can be resized,
  and the 640x480 picture keeps its aspect ratio.
- Build scripts and GitHub Actions builds for Windows and Linux.
- No more GCC warnings: the reads of `bb.cfg` and `bb.scr` are checked (an
  incomplete file falls back to the defaults), and `Precache()` lost a read that
  never ran (it took `fseek()`'s return value for the file size).
- No more Visual C++ warnings: bounded, portable string functions
  (`bb_string.h`) replace `strcpy`, `strcat`, `sprintf`, `strtok` and `fopen`,
  which also fixes a few buffer overflows and a memory leak in the text display;
  a second gamepad is no longer read as the keyboard (operator precedence).
- Very short key presses and releases are no longer lost: a key changes state at
  most once per game update, so a quick tap on jump always counts.
- Windows: while the game has the keyboard, it asks Windows to ignore the global
  hotkeys of other programs, such as Ctrl+Alt+Space (fire + jump + cow bomb).
- The keyboard layout is read once at startup: switching it by accident while
  playing (Alt+Shift, Ctrl+Shift) no longer changes the keys or leaves one stuck.

# Forker's notes

I am mainly trying to modernize the code. Both in terms of C++ features, and
features (mainly trying not to lock the game in 640x480, adding a few shaders
and stuff).

As the code is kinda old, there's a lot of revamping to do, and a lot of
optimizations done back in the days shouldn't be relevant anymore. The code
contains a FUCKTON of global variables, to the point where I'm in awe that
somehow the game works flawlessly. The quantity of global variables declared
and handled all over the places is truly unmanageable.

As a french, I can work my way through the code, and although I'll be
translating comments as I skim through it, there are some really funny gems
that I'd rather not translate as they'd break the stupidity that made Blip'n
Blop famous. I would rather have a separate lexicon for the fellas that can't
french.

This project is HUGE for two students. Kudos to you guys, it's a LOT of work,
and even if the quality is, uh, debatable, the game actually works flawlessly
and you undeniably got the work done. I can hardly believe every single error
has been handled, even memory allocation failures, so that the game wouldn't
crash (some, including me, would say that it's easier for a developper to
handle a crash, rather than propagating / circumventing silently an error that
would still disallow the gamer to properly play the game). Congrats and thanks!

## Lexicon

- Couille: testicle. That's what the players are, and the code is in
  couille.{cpp,h}
- schnuff: "thing". It's not french, it's a made up word, don't look at me like
  that
- snuf: Smurf?
- Tête de turc: a person that gets all the hate. In the game engine, the
  enemies are fighting one of the two couilles at a time, who is then called
  "la tête de turc". See `Game::tete_turc`

## When I laughed

- "couille" in the code
- "schnuff"
- Tête de turc. That's kinda informal and slang.
- `SuperListe` (=AwesomeList). And it's actually really not awesome, it's a
  `void*` based linked list with an embedded STATEFUL iterator. I'm sad I have
  to remove it to use actual vectors.
- `SuperListe::vide_porc`: empty (like a?) pork, meaning "in an unclean way".
  IDK why, the code is exactly the same as the unporked version.
- `SuperListe::supprime_porc`: removes an element of the list without freeing
  its memory (ie, it's a non-owning list)
- 'Gère les messages. Eh oui, Windows pue du cul' (Handles messages. Yeah,
  Windows' ass stinks, nota: Ben Karaban apparently works for MS now)
- A variable is named 'glorf'.
- "Gère le scrolling avec le super buffer qui marche bizarrement sur cette
  merde de GeForce." (Handles scrolling with the awesome buffer that works
  weirdly on this shitty GeForce)
- After a failed `new`, in a log message: "Nani? Not enough memory???"
- "Affiche les têtes de con" (Show the fucktard' faces)
- "Destructeur -> On est pas des Brujahs..."

## Significant differences

- The menus were a big pile of switch case in a single class. The pause menu
  and the title screen menu were just a big copy paste. I cleaned up all that.
  Take a look at `menus/`. Pause menu and title screen menu are now the same
  thing
- Added a "TOGGLE FULLSCREEN" option.
- Fixed a bug that prevented unix like os from playing. Some level descriptions
  contained path containing backslashes that failed. Now backslashes are
  handled.
- MusicBank has been reworked a lot
- For some reasons, there were (and still are) too many nonsensical bridges in
  this code. There's a Direct3D simulated API implented in SDL, a FMOD fake API
  implemented in SDL mixer, and a windows API implemented with Linux syscalls.
  I guess those came from the first revamping of the code in 2014; the
  developper must have thought that implementing a bridge would be easier than
  manipulating the code.

# Blip'n Blop
This is the source code of Blip'n Blop, a free video game for the PC released in 2002. Years after the game got released, some enthusiastic programmers asked us to open source it and here we are!

A few things to keep in mind:
- this was writen when we were still students so the code quality and the (lack of) architecture can be disturbing
- the code is mostly written in a terrible mix of french and english, which should be kind of akward to read for non french speaking people (actually, it's kind of awkward even for french people! :p )
- the various editors can be quite complicated to get working because they relied on various cryptic INI files

