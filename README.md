# GIF Module Tests

<p align="center"><img src=".github/readme/card.png" width="100%" alt="GIF module tests for Blazium Engine"></p>

**GIF:** Import animated GIFs as textures and record the game or editor viewport to GIF.

Main classes: `GIFTexture`, `GIFRecorder`, `ResourceImporterGIF`.

## Watch it run

<a href="https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-gif-walkthrough.mp4"><img src=".github/readme/results.png" width="100%" alt="The GIF tests running on Blazium 0.9.83"></a>

Recorded on 2026-12-19 with the released Blazium 0.9.83 editor for Windows (Godot 4.8 line): **38 tests, 175 checks, none failing.** [Watch the walkthrough](https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-gif-walkthrough.mp4) (28 s). It shows the test files, the code of one test and the real run, with nothing typed by hand.

Run the same tests yourself from this folder. The [Blazium CLI](https://blazium.app/download/cli) downloads the exact editor version and gives you its path, so you test on the same build as the recording:

```bash
blazium-cli install 0.9.83
"$(blazium-cli editors path 0.9.83)" --headless --path . -s run_tests.gd
```

In PowerShell:

```powershell
blazium-cli install 0.9.83
& (blazium-cli editors path 0.9.83) --headless --path . -s run_tests.gd
```

To try another build, install it by version number (`blazium-cli install <version>`) and pass that number to `editors path`. `blazium-cli editors` lists what you have installed.

A standalone Blazium project for validating the native `gif` module.

This project mirrors the other Blazium module test projects. It uses the native `Autowork` test runner and exercises the script-facing API exposed by `GIFAnimation`, `GIFTexture`, `GIFSprite2D`, `GIFRecorder`, and the `Image` / `ResourceLoader` / `ResourceSaver` GIF hooks.

Open `examples/demo.tscn` in the editor for a small playback sample.

## Requirements

- A Blazium editor build that includes the `gif` and `autowork` modules.
- The Blazium executable on your `PATH`, or a direct path to the executable.

## Running Tests

From this project directory:

```bash
blazium --headless -s run_tests.gd
```

On Windows with a local source checkout:

```powershell
path/to/blazium/bin/blazium.windows.editor.x86_64.console.exe --headless -s run_tests.gd
```

The process exits with the Autowork failure count. A successful run exits with `0`.

Filter a single test or file:

```bash
blazium --headless -s run_tests.gd --aw-test=test_gif_animation_loads_handcrafted_still
blazium --headless -s run_tests.gd --aw-file=res://tests/test_gif_animation.gd
```

## Coverage

The suite validates:

- Class registration for `GIFAnimation`, `GIFTexture`, `GIFSprite2D`, and `GIFRecorder`, plus `blazium/gif` project settings.
- `GIFAnimation` authoring, bake/display modes, metadata getters, buffer and path I/O, signals, and corrupt input.
- `Image.save_gif`, `save_gif_to_buffer`, `load_gif_from_buffer`, and `Image.load` / `load_from_file` (first frame only).
- `ResourceSaver` / `ResourceLoader` for `.gif` and `.res`, including still `Image` saves.
- `to_sprite_frames` / `from_sprite_frames` with custom animation names and loop mapping.
- `GIFTexture` and `GIFSprite2D` playback properties (`play`, `pause`, `stop`, speed, frame).
- `GIFRecorder.add_frame`, `save`, `max_size`, `max_frames`, `recording_finished`, and `start_viewport` on a `SubViewport`.

Editor import UI, Movie Maker `--write-movie`, the capture hotkey, and window/screen grab are out of scope for this script suite.

## Troubleshooting

If `ClassDB.class_exists("GIFAnimation")` fails, rebuild Blazium with the `gif` module enabled.

If `ClassDB.instantiate("Autowork")` fails, rebuild Blazium with the `autowork` module enabled.

If file-based tests fail, make sure the project is run from this directory so `res://` resolves to the test project.

## License

MIT License. See `LICENSE`.
