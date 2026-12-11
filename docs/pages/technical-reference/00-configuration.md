---
title: "Configuration Reference"
description: "Reference for dttr.json settings, including schema version, game paths, graphics, audio, controller, logging, crash dumps, and modding options."
seo_type: "article"
---

# Configuration

DttR stores settings in `dttr.json` next to `dttr.exe`. Invalid JSON or a missing `schema_major_version` causes a configuration error.

If `dttr.json` is missing or empty, DttR uses the built-in defaults, creating the file only when it is missing.

Pass a config file to `dttr.exe` to use multiple persistent configurations:

```sh
dttr.exe custom_dttr.json
```

Set string fields to `null` to clear them. DttR treats unknown or mistyped scalar keys as configuration errors.

## Example

```json
{
  "schema_major_version": 1,
  "log_level": "info",
  "minidump_type": "normal",
  "show_crash_popup": true,
  "log_file_path": "dttr.log",
  "pcdogs_path": "",
  "saves_path": "saves",
  "skip_intro_movies": false,
  "prevent_title_exit": true,
  "graphics": {
    "scaling_fit": "letterbox",
    "scaling_method": "logical",
    "graphics_api": "auto",
    "present_scaling_algorithm": "linear",
    "window_width": 640,
    "window_height": 480,
    "msaa_samples": 2,
    "generate_texture_mipmaps": true,
    "vertex_precision": "native",
    "fix_screen_edges": true,
    "sprite_smooth": true,
    "sprite_ps1_brightness": true,
    "fullscreen": false
  },
  "audio": {
    "mss_sample_gain": 1.0,
    "mss_simulate_directsound_delay": false
  },
  "modding": {
    "hot_reload": false,
    "show_loaded_mods": false,
    "disabled_mods": [],
    "mod_configs": {}
  },
  "gamepad": {
    "enabled": true,
    "analog_remap": true,
    "index": 0,
    "axis_stick_x": "axis_left_x",
    "axis_stick_y": "axis_left_y",
    "axis_camera_rz": "axis_right_x",
    "axis_camera_rz_alt": "none",
    "deadzone_stick_x": 333,
    "deadzone_stick_y": 333,
    "deadzone_camera_rz": 600,
    "deadzone_camera_rz_alt": 600,
    "sensitivity_stick_x": 100,
    "sensitivity_stick_y": 100,
    "sensitivity_camera_rz": 100,
    "sensitivity_camera_rz_alt": 100
  },
  "controls": {
    "special_bindings": {
      "start_pause": 1030,
      "menu_confirm": 1040
    }
  }
}
```

Modding builds show a translucent gray `Modding Build (ABI v<version>)` label in the top left. Enable **Show Loaded Mods** in the config menu’s **Modding** tab (`modding.show_loaded_mods`) to display loaded mod names, versions, and time since loading beneath it. The list is hidden by default.

## Mod Configs (`modding.mod_configs`)

Mod settings are stored by stable SDK `mod_id`. Each entry has a `schema_version` and a `values` object. Values may be booleans, integers, floats, or strings; enums are stored as strings. The settings come from mods that export `DTTR_Mod_Config`.

```json
{
  "modding": {
    "mod_configs": {
      "example.author.my_mod": {
        "schema_version": 1,
        "values": {
          "enabled": true,
          "mode": "fast"
        }
      }
    }
  }
}
```

## Fix Screen Edges

`graphics.fix_screen_edges` extends scene polygons to the right and bottom screen edges. Enabled by default. Disable **Fix Screen Edges** in the Graphics tab to restore the original one-pixel border.

## PS1 Sprite Brightness

`graphics.sprite_ps1_brightness` fixes sprite brightness to match the PS1 version and is enabled by default. Disable it to have the original (broken) PC brightness.

## Gamepad Analog Remap

`gamepad.analog_remap` routes left-stick X/Y through PS1-style analog scaling and is enabled by default.

## Control Bindings (`controls.special_bindings`)

`controls.special_bindings` stores extra bindings for inputs that the in-game controls menu does not expose.

Supported entries:

| Key | Native/default source | Notes |
| --- | --- | --- |
| `start_pause` | Escape/gamepad start paths; mask `0x8000` | Extra pause/start mask. |
| `menu_confirm` | Controls-menu Enter path | Confirms menu choices outside control remapping. |

Movement, camera, in-game confirm, and back stay in the in-game Controls menu.
Missing keys keep the game default and are omitted when saving.

```json
{
  "schema_major_version": 1,
  "controls": {
    "special_bindings": {
      "start_pause": 1030,
      "menu_confirm": 1040
    }
  }
}
```
