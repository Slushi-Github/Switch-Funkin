<h1 align="center">
  <img src="art/switchAssets/GitHubSwitchFunkinLogo.png" alt="Switch Funkin' GitHub Logo">
</h1>

<h3 align="center">Real FNF' for Nintendo Switch, just, why not?</h3>

So yeah… this is [Psych Engine 1.0.4](https://github.com/ShadowMario/FNF-PsychEngine) for Nintendo Switch. It’s not a recreation or an inspiration, this is the real [HaxeFlixel](https://haxeflixel.com) running on Switch! So yes, we have Friday Night Funkin' on Nintendo Switch!

This is possible thanks to [lime-switch](https://github.com/Slushi-Github/lime-switch), which adds the Nintendo Switch target to Lime using DevKitPro and DevKitA64, meaning <ins>**homebrew stuff**</ins>, so you need a modified Nintendo Switch running Atmosphère to play this game!

That’s it, there’s not much more to say. Enjoy the real Friday Night Funkin' experience on Nintendo Switch now!

Everything in Psych Engine works on the Switch target: videos, HScript and Lua, shaders, and even mod folder support.

If you think you can play with a keyboard or mouse... Well yes! You can play with a keyboard and mouse! Just connect a keyboard and mouse on the dock of the console and you will be able to play with them.

## Considerations

The engine **CANNOT** cache *ALL* assets, so loading screens can be slow, and even loading the game over screen a second time can be slow. This seems to be a limitation of how the game is compiled for this platform. It might have a solution by not depending on OpenFL for that, but it’s not something I want to modify at the moment, Loading times will also depend on your microSD card.

Also keep something in mind: The Nintendo Switch is hardware from around 2016, and Psych Engine is apparently not the best FNF engine for this console. This may require optimizing the engine or the mod, but in the end we are dealing with a mid-2016 device with 4 GB of RAM, so you can’t expect miracles on this platform, okay? From what I saw, [V-Slice](https://github.com/FunkinCrew/Funkin) should perform better than Psych, but it has a complexity that make it impossible for me mantain it for Nintendo Switch, but I have [a port of V-Slice 0.8.7 to Switch](https://github.com/Slushi-Github/funkin-nx). Even with that, I prefer Psych Engine, besides it being the FNF engine I know the most and that I like.

Even though it may sound obvious, mods that use special mechanics requiring extra keys will need modifications to support controllers.

The comsole it's overcloked when you are loading a song and when you are in the gameplay (PlayState).

Don't expect this engine to compile to other platforms. Although I have tried to maintain compilation with at least Linux, this engine is modified to work well with the Nintendo Switch.

## Installation

Download the latest version:
- From [GitHub](https://github.com/Slushi-Github/Switch-Funkin/releases/latest).
- From [GitHub Actions](https://github.com/Slushi-Github/Switch-Funkin/actions).
- From Gamebanana:
	> [![](https://gamebanana.com/tools/embeddables/21807?type=large)](https://gamebanana.com/tools/21807)
- From [Homebrew App Store For Nintendo Switch](https://hb-app.store/switch/FNFSwitchFunkin)

The Homebrew App Store option allows you to download the game directly to your console! It's the easiest way to get the game and future updates. To do this, search for the game in the HBAS client on your Switch and download it.

The game downloads the assets on the first run. The NRO shows a download screen and stores everything in `sdmc:/switch/Switch-Funkin/APP_CONTENT/`.

But if you want to skip the download screen, you can copy the files from the downloaded ZIP into the `sdmc:/switch/Switch-Funkin/APP_CONTENT/` folder.

But if you prefer the other options...

Inside the downloaded ZIP you will find:

- **`SwitchFunkin.nro`**: copy it into the `switch` folder on your SD card (`sdmc:/switch/`).

Again, the game downloads the assets on the first run, but you can skip it by copying the files from the downloaded ZIP `SwitchFunkin-assets.zip` into the `sdmc:/switch/Switch-Funkin/APP_CONTENT/` folder.

Open the Homebrew Menu **from an official game** (usually by holding the **R** button while launching a game from the HOME menu), look for **"FNF: Switch Funkin'"**, open it, and enjoy! The game has to run in application mode, so launching it from the album is not enough.

For now, I do not offer an NSP file to install it directly on the console and skip the Homebrew Menu step.

If you're still having trouble understanding, feel free to check out this tutorial on how to install it (although the option through the Home App Store is the simplest and most straightforward):

[*"**UPDATED TUTORIAL** Friday Night Funkin' On Nintendo Switch + Mods"*](https://youtu.be/N1KKi4veVg0?si=yU9ZIL0Ibev-X68z) by [@j4mesw0ng](https://www.youtube.com/@j4mesw0ng) on Youtube.

## Mods and others

Once you open the game at least once, and after it has downloaded the assets, the SD card looks like this:

```text
sdmc:/switch/Switch-Funkin/
├── APP_CONTENT/          General Lime program content (Downloaded or copied from the ZIP)
│   ├── assets/           The assets of the engine
│   ├── manifest/         Lime's assets data
│   ├── mods/             Your mods, exactly like Psych Engine
│   ├── crash/            Haxe crash logs
│   ├── shaderCrashes/    Shader error logs
│   ├── do NOT readme.txt Original old FNF' thing
│   └── modsList.txt      Psych Engine's own mods list thing
├── LimeSwitchData/       Writable data root (Lime)
├── Slushi/
│   └── SwitchFunkin/     save data (Standard HaxeFlixel .sol files)
└── nativeCrashes/        native crash reports
```

Installing a mod is the same as in Psych Engine: drop its folder inside `APP_CONTENT/mods/`. The engine reads `mods/` from `APP_CONTENT`, so the folder structure is identical to a normal Psych install (`data/`, `images/`, `songs/`, ...).

Saves use the standard [HaxeFlixel save files](https://haxeflixel.com/documentation/flxsave/) and live in `sdmc:/switch/Switch-Funkin/Slushi/SwitchFunkin/`. When the game updates its assets, only the files that come in the new archive are overwritten, so your `mods/` and saves are kept.

## Compiling the engine

First, follow the [Psych Engine](https://github.com/ShadowMario/FNF-PsychEngine) setup **but using the setup files of [this repository](./setup/)**. On Linux/macOS run `setup/unix.sh`; on Windows run `setup/windows.bat`. They install the whole Switch stack:

- `libhxcpp` + `HxNXRuntime` instead of stock `hxcpp`
- `lime` from the `openfl/lime` develop branch
- `lime-switch`, the Nintendo Switch target handler
- `hx_libnx`

Build the native runtime once per Lime checkout:

```bash
haxelib run lime rebuild switch
```

Install the DevKitPro Lua 5.1 library if you want to use Lua in this engine (otherwise, remove or comment the define `LUA_ALLOWED` from the `Project.xml` file):

(If you are on Linux/macOS, you will most likely need to use `sudo dkp-pacman` instead of `pacman`)

```bash
pacman -S switch-liblua51
```

Change the `<config:switch ip="192.168.1.140"/>` in the `Project.xml` file to the IP of your Switch.

And that’s it! If you did everything correctly, you should be able to compile the engine with `lime build switch`, or build and send it to the console with `lime run switch`.

## Contributing

If you want to contribute to this project, you can do it by creating a pull request on this repository, test that your changes work __**on the real hardware**__, I would recommend attaching images if it is a change that can be shown.

## Credits

* [Psych Engine](https://github.com/ShadowMario/FNF-PsychEngine): The base for Switch Funkin'.

* [P-Slice](https://github.com/Psych-Slice/P-Slice): Where I took the code used to implement the hitbox for playing with the Nintendo Switch touchscreen.

* Roxy (On Discord): It helped me discover performance issues in the Weekend songs (it turned out that the **original** rain shader and Nene's speaker visualizer were too much for the Switch's CPU and GPU).

* [@doggywatty](https://github.com/doggywatty): For initially creating the entire integration between [MPV](https://github.com/mpv-player/mpv) and [HaxeFlixel](https://haxeflixel.com) to enable video playback on [Switch Funkin'](https://github.com/Slushi-Github/Switch-Funkin) as described in PR [#21](https://github.com/Slushi-Github/Switch-Funkin/pull/21), which led to the creation of [HxSwitchVideo](https://github.com/Slushi-Github/HxSwitchVideo), literally did everything I didn't dare to do, heh, also for optimizing the ABot Speaker and the rain shader used in Weekend 1 so that it would work well on the Switch as described in PR [#22](https://github.com/Slushi-Github/Switch-Funkin/pull/22), And finally, for fixing the issue where the audio would crash in Lime-NX! - Now the video work it's under Lime-Switch with `lime.media.VideoSource` API, still inspired on HxSwitchVideo.

## Other information

This engine uses code from [Vupx Engine (My framework engine for the Nintendo Switch)](https://slushi-github.github.io/Vupx-Engine) and also from [Slushi Engine](https://github.com/Slushi-Github/Slushi-Engine) (only the Slushi Freeplay).

... [This](https://www.youtube.com/watch?v=8RBJdMUOzrE) is no longer a meme XDD.

FNF' V-Slice 0.8.7 for the console [here](https://github.com/Slushi-Github/funkin-nx).

Old FNF' vanilla for the console [here](https://github.com/FunkinNXTeam/FunkinLegacy).

## Screenshots

![Title State screenshot](./art/switchAssets/Screenshots/TitleStateScreenshot.png)

![Freeplay State screenshot](./art/switchAssets/Screenshots/FreeplayStateScreenshot.png)
