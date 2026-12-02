<div align="center">

<img src="assets/banner.svg" alt="alienware-m14x-lighting: Full lighting control for the Alienware M14x R3 on Linux." width="100%">

**Every zone, including the alien head on the lid, themed and applied automatically at boot.**

![license: MIT (+ GPL-3.0 file)](https://img.shields.io/badge/license-MIT%20(+%20GPL--3.0%20file)-3fb950?style=flat-square) ![platform: Linux Mint 22](https://img.shields.io/badge/platform-Linux%20Mint%2022-87cf3e?style=flat-square&logo=linuxmint&logoColor=white) ![hardware: Alienware M14x R3](https://img.shields.io/badge/hardware-Alienware%20M14x%20R3-ff3b3b?style=flat-square) ![built on: AlienFX](https://img.shields.io/badge/built%20on-AlienFX-607078?style=flat-square)

[Install](#3-install--set-up) · [Troubleshooting](#8-troubleshooting) · [License](#12-license) · [Issues](https://github.com/AqibTayyab/alienware-m14x-lighting/issues)

</div>

---

## ✨ Highlights

- 👽 **Alien head zone (`0x0080`)** that stock AlienFX does not know for this model, found with a zonescan
- 🎨 **`alienware-fx`:** any color by name, RGB or hex; save your own colors; breathe, pulse, fade, rainbow and police effects
- 🔋 **`alienfx-smart`:** lights follow battery level or CPU temperature, rate-limited to protect the controller's memory
- 🚀 **Theme applied at every boot** by a systemd service, with a health check and one-command reinstall

Only for the M14x R3 lighting controller (USB `187c:0525`).

---

Control of **all lighting zones, including the alien head on the lid**, on an
Alienware M14x R3 running Linux Mint 22 (Ubuntu 24.04 base, Python 3.12),
using the open-source **AlienFX** tool, with the theme **applied automatically at boot**.

Everything here was worked out on a real laptop (`lsusb`: `187c:0525 Alienware Corporation M14x`).
Items that could not be verified are marked **(untested)**. This is for the M14x R3 controller only.

---

## 1. Why this exists

- The Windows program **Alienware Command Center** cannot run on Linux (it needs
  Dell's Windows-only WMI/driver stack). The `.EXE` Dell package is not usable here.
- **AlienFX** (<https://github.com/trackmastersteve/alienfx>) talks to the lighting
  controller directly over USB and works on Linux.
- Out of the box, AlienFX did **not** know the zone that controls the **alien head
  on the lid and the lines around it** for this model. Its device list marks the
  M14x R3 as "needs the correct zone codes". A zonescan found it: **`0x0080`**.
  This repo contains that fix, and a theme that makes everything red.

## 2. What's in this repo

| Path | What it is |
|---|---|
| `README.md` | This document |
| `LICENSE` | MIT license |
| `theme/mytheme.json` | The lighting theme (all red). Edit this to change colors |
| `code/controller_m14xr3.py` | Reference copy of AlienFX's M14x R3 controller **with the Alien Head zone added** |
| `systemd/alienfx-lighting.service` | Applies the theme at every boot |
| `systemd/alienfx-lighting-resume.service` | Optional: re-applies after suspend/hibernate |
| `scripts/install.sh` | One-shot setup (theme + udev check + boot service) |
| `scripts/alienware-fx` | Command: set every light to one color, e.g. `alienware-fx white` (section 5.10) |
| `scripts/alienfx-smart` | Command: lights that follow battery level or CPU temperature (section 5.12) |
| `scripts/install-commands.sh` | Installs/updates `alienware-fx` and `alienfx-smart` into `~/.local/bin` |
| `scripts/apply-lighting.sh` | Apply the theme right now and show the log |
| `scripts/check.sh` | Read-only health check |
| `scripts/reinstall-alienfx.sh` | Reinstall AlienFX from source **and** re-apply the Alien Head patch |
| `scripts/uninstall.sh` | Remove the boot/resume services |

Where things end up after install:

| Thing | Location |
|---|---|
| AlienFX program | `/usr/local/bin/alienfx` (code in `/usr/local/lib/python3.12/dist-packages/alienfx-2.5.0-py3.12.egg`) |
| Source + your patch | `~/alienfx/alienfx/core/controller_m14xr3.py` |
| Active theme | `~/.config/alienfx/mytheme.json` |
| USB permission rule | `/etc/udev/rules.d/10-alienfx.rules` |
| Boot service | `/etc/systemd/system/alienfx-lighting.service` |

---

## 3. Install / set up

```bash
git clone https://github.com/AqibTayyab/alienware-m14x-lighting.git
cd alienware-m14x-lighting
```

On a fresh system (AlienFX not installed yet), do step 3a first. If AlienFX is already
installed with the Alien Head patch, go straight to:

```bash
./scripts/install.sh
```

`install.sh` is safe to run again. It: checks AlienFX and the patch are installed,
confirms the USB controller is present, adds the udev rule only if one mentioning
`0525` doesn't exist, copies the theme to `~/.config/alienfx/` (backing up a
different existing one), installs the services with your username filled in, enables
the **boot** service, and runs it once.

### 3a. Fresh system (nothing installed yet)

```bash
./scripts/reinstall-alienfx.sh     # clones AlienFX, adds the Alien Head zone, installs it
./scripts/install.sh
```

If `reinstall-alienfx.sh` reports the patch "did not apply cleanly", the upstream file
changed. Compare it with `code/controller_m14xr3.py` and add the two Alien Head lines
by hand (see section 7).

---

## 4. How it works after a reboot

Two things keep the lights correct:

1. **The controller remembers.** When AlienFX applies a theme it also writes the
   power-state settings (boot, charging, battery, sleep…) into the lighting
   controller's own memory.
2. **A systemd service re-applies the theme at each boot**
   (`alienfx-lighting.service`, runs `/usr/local/bin/alienfx -t mytheme` as your
   user ~3 seconds after startup). This is the safety net so the lights are right
   even if something reset the controller.

It always uses the full path `/usr/local/bin/alienfx` so a different `alienfx` copy
on your PATH can't interfere (that exact problem happened once; see section 8).

**After suspend/hibernate (optional, untested):** if your lights reset after waking
up, enable the resume service:

```bash
sudo systemctl enable alienfx-lighting-resume.service
```

I left this off by default because every apply writes settings into the controller's
memory. A boot-time apply is rare; a resume-time apply may run many times a day.
I don't know the controller's write endurance, so only enable it if you actually see
the lights reset after sleep.

**To verify the first reboot worked:**

```bash
./scripts/check.sh
systemctl status alienfx-lighting.service
journalctl -u alienfx-lighting.service -b
```

A healthy run shows `Active: inactive (dead)` with `status=0/SUCCESS` (it's a
one-shot job that finishes immediately) and the lights are red.

---

## 5. Changing the lighting (the part you'll use most)

Edit **`~/.config/alienfx/mytheme.json`**, then apply it:

```bash
nano ~/.config/alienfx/mytheme.json
python3 -m json.tool ~/.config/alienfx/mytheme.json > /dev/null && echo VALID   # must print VALID
alienfx -t mytheme
```

(Or `./scripts/apply-lighting.sh`, which validates first.) Because the boot service
runs the same file, **your edit is also what's used on the next boot**. To keep the
copy in this repo in sync, copy it back (from the repo folder):
`cp ~/.config/alienfx/mytheme.json theme/`

**Always keep a backup before editing:**
`cp ~/.config/alienfx/mytheme.json ~/.config/alienfx/mytheme.bak`

### 5.1 File structure

```json
{
  "speed": 200,
  "<State name>": [
    {
      "zones": ["Zone A", "Zone B"],
      "loop": [
        { "type": "fixed", "colours": [ [R,G,B] ] }
      ]
    }
  ]
}
```

- A **state** is when the lights should show something (list below).
- Each state has one or more **blocks**; each block applies its `loop` to the listed `zones`.
- **`speed`**: larger = slower morph/blink. The controller file sets a minimum of 50;
  don't go lower. 200 is the default.

### 5.2 Colors: RGB, 0–15

Each color is `[R, G, B]` with **each value 0–15** (4 bits per channel, not 0–255):

| Color | Value | Color | Value |
|---|---|---|---|
| Red | `[15,0,0]` | Cyan | `[0,15,15]` |
| Green | `[0,15,0]` | Magenta | `[15,0,15]` |
| Blue | `[0,0,15]` | White | `[15,15,15]` |
| Orange/amber | `[15,9,0]` (Dell's default for battery) | Yellow | `[15,15,0]` |
| Dim red | `[4,0,0]` | Off | `[0,0,0]` |

Values above 15 are not valid. If a color looks off, try another mix; I haven't
measured how the LEDs map 0–15 to brightness, only that `[15,0,0]` is red and
`[4,0,0]` is dimmer red.

### 5.3 Effect types (`type`)

| Type | `colours` needs | Behavior |
|---|---|---|
| `fixed` | 1 color | Solid color |
| `morph` | 2 colors, in **two loop entries** (A→B then B→A) | Smoothly fades between them |
| `blink` | 1 color | Blinks that color |

These are the three types used in AlienFX's own default theme. I haven't tested
others. `morph` example (a fade that loops, as used in the sleep states):

```json
"loop": [
  { "type": "morph", "colours": [ [15,0,0], [0,0,0] ] },
  { "type": "morph", "colours": [ [0,0,0], [15,0,0] ] }
]
```

### 5.4 Zones (names you can use in `"zones"`)

Names are case- and spelling-sensitive, e.g. `"Middle-left Keyboard"`.

| Zone name | Code | What lights up (from the zonescan on the author's laptop) |
|---|---|---|
| `Left Keyboard` | `0x0001` | Keyboard, left section |
| `Middle-left Keyboard` | `0x0002` | Keyboard, middle-left |
| `Middle-right Keyboard` | `0x0004` | Keyboard, middle-right |
| `Right Keyboard` | `0x0008` | Keyboard, right section |
| `Right Speaker` | `0x0020` | Indicator on one side* |
| `Left Speaker` | `0x0040` | Indicator on the other side* |
| **`Alien Head`** | **`0x0080`** | **Alien head on the lid and lines around it** (the zone added by this fix) |
| `Logo` | `0x0100` | "ALIENWARE" text below the screen |
| `Touchpad` | `0x0200` | Touchpad light |
| `Status LEDs` | `0x0800` | **Not seen to blink in the zonescan; purpose unconfirmed** |
| `Power Button` | `0x2000` | **Not seen to blink in the zonescan; purpose unconfirmed** |
| `HDD LEDs` | `0x4000` | **Not seen to blink in the zonescan; purpose unconfirmed** |

\* During the zonescan, `0x0020` was reported as the "left indicator" and `0x0040` as the
"right indicator", while AlienFX names them Right Speaker and Left Speaker. If left/right
looks swapped on your laptop, that's why; just use whichever name gives the side you want.

The last three zones are defined in AlienFX's file for this model and are used by the
power-state blocks, but they did not blink during the zonescan, so I can't tell you
which physical LED they control. If you want to know, set one to a very different
color on its own (e.g. `[0,15,0]` green), apply, and look.

### 5.5 States (the top-level names)

| State | When the controller uses it |
|---|---|
| `Boot` | Normal use / startup. This is what you see while the laptop is on and running |
| `AC Sleep` | Sleeping, plugged in |
| `AC Charged` | Plugged in, battery full |
| `AC Charging` | Plugged in, battery charging |
| `Battery Sleep` | Sleeping, on battery |
| `Battery On` | Running on battery |
| `Battery Critical` | Battery critically low |

In the shipped theme, `Boot` colors every zone solid red, and the other states only
touch the power-related zones (red, with a fade for sleep/charging and a blink for
critical battery). Only the power-related zones react to power states
(`Power Button`, `HDD LEDs`, `Status LEDs`, per the controller file).

### 5.6 Worked examples

**Everything blue instead of red** – in `mytheme.json`, replace every `[15,0,0]` with `[0,0,15]`,
and `[4,0,0]` with `[0,0,4]`:

```bash
sed -i 's/\[15,0,0\]/[0,0,15]/g; s/\[4,0,0\]/[0,0,4]/g' ~/.config/alienfx/mytheme.json
```

**Keyboard blue, alien head and logo red** – replace the single `Boot` block with two:

```json
"Boot": [
  {
    "zones": ["Left Keyboard", "Middle-left Keyboard", "Middle-right Keyboard", "Right Keyboard"],
    "loop": [ { "type": "fixed", "colours": [ [0,0,15] ] } ]
  },
  {
    "zones": ["Alien Head", "Logo", "Touchpad", "Left Speaker", "Right Speaker", "Power Button", "HDD LEDs", "Status LEDs"],
    "loop": [ { "type": "fixed", "colours": [ [15,0,0] ] } ]
  }
]
```

**Turn the keyboard off** – give those four keyboard zones `[0,0,0]`.

**Make the alien head breathe** – put `Alien Head` in its own `Boot` block using the two-entry `morph` loop from 5.3.

### 5.7 Safe editing routine

1. `cp ~/.config/alienfx/mytheme.json ~/.config/alienfx/mytheme.bak`
2. Edit.
3. `python3 -m json.tool ~/.config/alienfx/mytheme.json >/dev/null && echo VALID`
   (a missing comma or bracket is the usual mistake; the message names the line).
4. `alienfx -t mytheme`
5. If it looks wrong: `cp ~/.config/alienfx/mytheme.bak ~/.config/alienfx/mytheme.json && alienfx -t mytheme`

Each apply writes to the controller's memory. Don't script rapid repeated applies,
and the AlienFX authors state they take no responsibility for damage to the
controller chip. In practice normal use (a few applies while tuning colors) is fine,
but I have no endurance numbers.

### 5.8 Using a theme with a different name (optional)

You can have several themes: save `~/.config/alienfx/blue.json` and apply with
`alienfx -t blue`. `alienfx -s` lists the themes it finds. The **boot service always
applies the theme named `mytheme`**. To make boot use another, edit the `ExecStart`
line in `/etc/systemd/system/alienfx-lighting.service`, then
`sudo systemctl daemon-reload`.

### 5.9 GUI (untested)

`alienfx-gtk` is installed and might let you pick colors visually. I haven't
confirmed it launches on Python 3.12 here. The JSON file is the reliable method.

### 5.10 Quick color command: `alienware-fx`

For changing *all* lights to one color without editing JSON, and without remembering numbers:

```bash
alienware-fx                  # numbered menu: type a number, press Enter
alienware-fx white            # a color name
alienware-fx light blue       # multi-word names work without quotes
alienware-fx list             # show every name (built-in and your saved ones)
alienware-fx 8 3 0            # R G B, each 0-15 (for colors you invent)
alienware-fx ff8800           # hex (quote it if you add a '#':  alienware-fx '#ff8800')
alienware-fx save sunset      # save the color you used LAST under the name "sunset"
alienware-fx save sunset 15 6 0   # or save specific R G B under a name
alienware-fx forget sunset    # delete a color you saved
alienware-fx restore          # go back to the theme you had before first using it
```

Built-in names: red, green, blue, white, cyan, magenta, yellow, orange, amber, purple,
pink, light blue, violet, acid green, banana, brown, black, off. (`black` and `off`
both turn every light off.) Names ignore capitals, spaces and dashes, so
`Light Blue`, `light-blue` and `lightblue` all work.

**Saving your own colors (so you never need the numbers again):** find a color you
like with three numbers, then name it:

```bash
alienware-fx 12 4 8           # try a mix
alienware-fx save rose        # keep it as "rose"
alienware-fx rose             # use it any time from now on
```

Saved colors live in `~/.config/alienfx/colors.json` (plain JSON, `{"rose": [12,4,8]}`),
so they survive reboots and AlienFX reinstalls. A saved name replaces a built-in one
with the same name. Back that file up with your theme if you care about it.

What it does: it generates a complete theme in the same structure as section 5.1
(every zone solid in that color while running; power button / HDD / status LEDs fade
for sleep and charging and blink at critical battery, using a dimmed version of your color),
writes it to `~/.config/alienfx/mytheme.json`, and applies it. Since the boot service
applies that same file, **the color you choose is also the color you get at the next boot**.

Notes:
- The first time you use it, it saves whatever `mytheme.json` you had as
  `~/.config/alienfx/mytheme.original.json`, and `alienware-fx restore` brings that back.
  Later runs overwrite `mytheme.json` but never that backup. A per-zone design (for
  example blue keyboard, red alien head) is replaced by a single color when you use
  this command, so copy such a theme somewhere safe first.
- Hex and the color names are converted to the controller's 0-15 range, so the LED
  color can differ from what the same value looks like on a screen. The built-in
  values for orange, pink, purple, light blue, violet, acid green, banana and brown
  are my approximations and have not been checked against your LEDs; if one looks off,
  mix your own with three numbers and `save` it under that name.
- Installed to `~/.local/bin/alienware-fx` by `install.sh`. If the command isn't
  found, log out and back in so `~/.local/bin` is added to your PATH, or run it as
  `~/.local/bin/alienware-fx white`.
- No `sudo` is needed (the udev rule lets your user talk to the USB device).
- Each use writes to the controller's memory like any other apply (see 5.7), so
  switching colors a handful of times is fine; don't put it in a fast loop.

### 5.11 Animated effects: `alienware-fx effect`

```bash
alienware-fx effect list                  # names and examples
alienware-fx effect breathe red           # fades one color in and out
alienware-fx effect breathe               # same, using the last color you set
alienware-fx effect pulse white           # blinks
alienware-fx effect fade red to light blue    # morphs between two colors ("to" separates them)
alienware-fx effect rainbow               # red -> green -> blue -> red
alienware-fx effect police                # left and right sides alternate red/blue
alienware-fx --speed 300 effect breathe red   # higher number = slower (50-1000, default 200)
alienware-fx red                          # back to a solid color
```

How it works: the effect is written into the theme as a `morph` or `blink` loop (the
same mechanism as section 5.3), so **the lighting controller itself runs the animation**.
Nothing keeps running on your computer, and the effect also survives reboots, because the
boot service applies the same `mytheme.json`. Power-state zones (sleep, charging, battery
critical) keep using the effect's base color.

Things to know:
- **Not yet tried on the real laptop.** The themes it generates are valid and use only
  the loop types the stock AlienFX theme uses, but I don't know how many loop steps your
  controller accepts. `rainbow` uses 3 steps per zone (the stock theme uses 2). If any effect
  looks wrong, run `alienware-fx red` to return to a solid color.
- How fast `--speed` values look is unmeasured; the controller file says 50 is the lowest
  value that avoids strange behavior.
- `fade` colors use the same names/numbers as everything else, e.g.
  `alienware-fx effect fade 15 0 8 to violet`.
- `police` splits the zones left/right in a way I chose: left keyboard, left speaker and
  logo versus right keyboard, right speaker, touchpad and alien head. The two sides run the
  same fade in opposite phase; whether they stay in step is untested.
- Using an effect replaces your theme just like a solid color does (the first-use backup
  rule from 5.10 still applies, and `alienware-fx restore` still works).

### 5.12 Smart lighting: `alienfx-smart` (battery / temperature)

Makes the lights follow something on the laptop:

```bash
alienfx-smart once battery     # shows what it WOULD do right now; changes nothing
alienfx-smart once temp
alienfx-smart start battery    # run in the background; starts again at every login
alienfx-smart start temp
alienfx-smart status           # running? and its last log lines
alienfx-smart stop             # stop it; lights stay at the last color it set
```

| Mode | Colors |
|---|---|
| `battery` | cyan while charging, green when full, then green at 60% and up, yellow 30-59%, orange 15-29%, red under 15% |
| `temp` | CPU package temperature: blue under 50C, green under 65C, yellow under 75C, orange under 85C, red above |

Run `alienfx-smart once battery` and `once temp` first to see the numbers it reads from
your machine. If a sensor is missing it says so and refuses to start.

**It is deliberately slow, to protect the controller's memory.** Every color change is a
real apply that writes into the lighting controller, and I don't know that memory's write
limit. So: it checks every 30 seconds; a new color band must be seen on 2 checks in a row;
at least 2 minutes must pass between applies; and it never applies more than 10 times per
hour. The temperature mode also has 2C of hysteresis, so a CPU hovering at a boundary
doesn't flicker. Battery mode normally changes color only a few times per hour at most;
temperature mode can change more often during heavy use, which is why the limits exist.

Other notes:
- It runs as a **systemd user service** (`~/.config/systemd/user/alienfx-smart.service`, no
  sudo needed) and starts when you log in, not at the boot screen. At boot the normal boot
  service still applies your saved theme first; smart lighting takes over after login.
- **While it runs it overrides colors you pick by hand** at its next band change. Run
  `alienfx-smart stop` before choosing a color yourself.
- Applies go through `alienware-fx`, so the last smart color also becomes the saved
  `mytheme.json` and the next boot's color.
- Change thresholds or colors by editing the `SETTINGS` block at the top of
  `~/.local/bin/alienfx-smart` (and the copy in this repo's `scripts/`), then
  `alienfx-smart start battery` again to restart it. Keep the temperature limits
  increasing (`TEMP_LIMITS`) and keep 5 colors for 4 limits.
- Logs: `journalctl --user -u alienfx-smart.service -n 20`.
- **Not yet run on a real laptop.** The logic (bands, hysteresis, rate limits, sensor
  reading) was tested with simulated sensors; the sensor files your laptop actually
  exposes (`/sys/class/power_supply/BAT*`, `/sys/class/thermal/thermal_zone*`) are the
  standard Linux ones, but check with `once` first.

---

## 6. Command cheat sheet

```bash
alienware-fx                            # color menu (or: alienware-fx light blue)
alienware-fx effect breathe red         # animated effects (section 5.11)
alienfx-smart once battery              # lights follow battery/temp (section 5.12)
alienfx -t mytheme                      # apply theme
alienfx -s                              # list themes
alienfx -l /tmp/alienfx.log -t mytheme  # apply and log what was sent
grep -n "Alien Head" /tmp/alienfx.log   # confirm a zone was included
which -a alienfx                        # expect /usr/local/bin/alienfx FIRST
lsusb | grep -i 187c                    # controller present?
systemctl status alienfx-lighting.service
journalctl -u alienfx-lighting.service -b
./scripts/check.sh                      # full read-only health check
```

---

## 7. If a light doesn't respond: finding/adding a zone code

This is how the Alien Head was found. It is the one **riskier** operation here.

**What the zonescan does** (from reading AlienFX's `zonescanner.py`): tests the 16
possible zone codes `0x0001, 0x0002, 0x0004 … 0x8000`, one at a time. For each it
resets the lights, writes a white blinking Boot state for that zone into the
controller's saved memory, and asks if anything blinked. It also sends one
hard-coded raw packet that the author's own comment says they don't fully understand.
Re-applying your theme afterwards restores your lighting.

```bash
alienfx -z
```

- Answer the first question `y` (newer controller; this model worked with `y`).
- Watch the laptop (including the back of the lid). Answer `y` only when you see
  something blink, then give it a name.
- When it ends, run `alienfx -t mytheme` to restore your colors.

**Zonescan results on the author's M14x R3** (for the record): blinking at `0x0001, 0x0002,
0x0004, 0x0008, 0x0020, 0x0040, 0x0080, 0x0100, 0x0200`; nothing visible at `0x0010,
0x0400, 0x0800, 0x1000, 0x2000, 0x4000, 0x8000`.

**Adding a newly found code** (example: a zone `0x0400` named "Foo"). Edit
`~/alienfx/alienfx/core/controller_m14xr3.py`:

1. Under `# Zone codes`, add: `    FOO = 0x0400`
2. In `self.zone_map = { … }`, add: `            "Foo": self.FOO,`
3. Reinstall and test:

```bash
cd ~/alienfx
sudo python3 setup.py install
sudo python3 setup.py install_data
```

4. Add `"Foo"` to a zone list in `mytheme.json` and apply. Check the log with
   `alienfx -l /tmp/a.log -t mytheme; grep Foo /tmp/a.log`.

**Important:** also update `scripts/reinstall-alienfx.sh` and `code/controller_m14xr3.py`
in this folder, otherwise a future reinstall will lose your addition.

---

## 8. Troubleshooting

| Symptom | Likely cause / fix |
|---|---|
| `pip install alienfx` → "No matching distribution" | There's no such package on PyPI. Install from source: `./scripts/reinstall-alienfx.sh` |
| README says Python ≥ 3.14 required | `setup.py` declares it, but the `sudo python3 setup.py install` route ignores it and runs fine on Mint's Python 3.12 (confirmed on the author's laptop). Don't use `pip install .` – pip enforces the requirement |
| Alien head/back lines don't change; log lacks `Alien Head` | **Wrong `alienfx` copy** (see next row) or the patch isn't installed. Run `./scripts/check.sh` |
| **Wrong alienfx copy:** `which -a alienfx` lists `~/.local/bin/alienfx` first | An older **pipx** copy (`~/.local/share/pipx/venvs/alienfx`) shadows the real one and has no Alien Head zone. This happened on the author's laptop. Fix: `mv ~/.local/bin/alienfx ~/.local/bin/alienfx.old; hash -r` (or `pipx uninstall alienfx`). Don't `pipx install alienfx` again |
| Permission / "device not found" error | udev rule missing → `grep -s 0525 /etc/udev/rules.d/*.rules`; if empty run `./scripts/install.sh`. Then replug/reboot |
| `invalid theme` / Python JSON error | Run `python3 -m json.tool ~/.config/alienfx/mytheme.json` and fix the line it names; or restore `.bak` |
| Lights right while running, wrong after reboot | Check `systemctl status alienfx-lighting.service` and `journalctl -u alienfx-lighting.service -b`. Is it `enabled`? (`systemctl is-enabled alienfx-lighting.service`) |
| Lights wrong only after suspend | Enable the optional resume service (section 4) |
| After a Mint upgrade/reinstall, alien head stopped working | The patched file was overwritten. `./scripts/reinstall-alienfx.sh` then `./scripts/install.sh` |
| `check.sh` says "cannot import alienfx" | AlienFX not installed for system Python → `./scripts/reinstall-alienfx.sh` |
| Lights keep changing color by themselves | `alienfx-smart` is running. `alienfx-smart stop` |
| An effect looks wrong or the lights act strangely | `alienware-fx red` (solid color) and open an issue naming the effect; see 5.11 |
| `alienfx-smart` can't find `alienware-fx` | `./scripts/install-commands.sh` |
| Left/right speaker lights seem swapped | Naming mismatch noted in 5.4 – use the opposite name |

---

## 9. Uninstall

```bash
./scripts/uninstall.sh          # removes boot/resume services only
```

The controller keeps its last saved lighting. AlienFX, the theme and the udev rule
are left alone; `uninstall.sh` prints the command to remove AlienFX itself.

---

## 10. Known limitations / not verified

- The automatic **boot** service and the **resume** service were written and
  syntax-checked, but **not run on a real laptop** at the time of writing. Reboot once
  and run `./scripts/check.sh` to confirm.
- Effects (5.11) and smart lighting (5.12) were written after the setup above and tested only
  with generated themes and simulated sensors, not on the laptop's LEDs.
- `Status LEDs`, `Power Button` and `HDD LEDs` didn't blink in the zonescan; their
  physical LEDs are unconfirmed (5.4).
- Brightness mapping of the 0–15 color range is unmeasured.
- The udev rule (`MODE:="666"`) lets any local user write to that USB device. Fine on a
  single-user laptop; tighten it (e.g. `MODE="0660"` and your group) if that matters to you.
- AlienFX's maintainers disclaim responsibility for damage to the lighting controller.
  Nothing here has caused a problem, but it is use-at-your-own-risk.
- Optional: AlienFX's maintainers may want the Alien Head code for this model
  (`187c:0525`, zone `0x0080`); a bug report or pull request at
  <https://github.com/trackmastersteve/alienfx> would help other M14x R3 owners.

---

## 11. History of what was tried (so you don't repeat it)

1. Dell's `Application_DWT9R_WN_3_0_29_0_A01-00.EXE` = Alienware Command Center 3.0.29.0 –
   Windows only, won't work (Wine can't provide the hardware interfaces).
2. `/sys/class/leds` had no Alienware entries → the kernel `alienware-wmi` route doesn't apply to this model.
3. `pip install alienfx` doesn't exist; installed from the GitHub source instead.
4. Default theme worked for most zones; four blocks logged an empty `ZONE` (unknown codes).
5. `Status LEDs` (`0x0800`) was tried for the alien head: no effect.
6. Zonescan found `0x0080`. Added as "Alien Head", reinstalled.
7. Still no change until the shadowing pipx copy in `~/.local/bin` was moved aside → working.

---

## 12. License

The scripts, theme and documentation are MIT (see [LICENSE](LICENSE)).

`code/controller_m14xr3.py` is a patched copy of a file from [AlienFX](https://github.com/trackmastersteve/alienfx) and stays under AlienFX's license, GPL-3.0, as its header says. AlienFX itself is a separate project.

---

---

---

<div align="center">

<sub>Made by [Muhammad Aqib Tayyab](https://github.com/AqibTayyab) · Something behave differently on your laptop? [Open an issue](https://github.com/AqibTayyab/alienware-m14x-lighting/issues) · ⭐ A star helps other Mint users find it</sub>

</div>
