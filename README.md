# ConvCalc

A multi-tool widget for the [Omarchy](https://omarchy.org) bar: unit converters and everyday calculators behind a single click.

[![Built for Omarchy: Plugin](https://raw.githubusercontent.com/tcballard/omarchy-badges/75975e5b5bf75e7ede3764bcd2950046f7abfe2c/badges/v1/omarchy-plugin.svg)](https://github.com/tcballard/omarchy-badges)

## Preview

![ConvCalc preview](preview.png)

## Features

**Converters** — 10 categories with live two-way conversion:

| Area | Electric current | Force | Length | Power |
|------|------------------|-------|--------|-------|
| **Speed** | **Temperature** | **Time** | **Volume** | **Weight** |

**Calculators:**

- **Alcohol dilution** — compute the final strength or required water volume.
- **Fuel cost** — metric (L/100 km) or US (mpg) with distance-based cost.
- **Electricity cost** — pick a preset appliance or enter watts; daily and yearly estimates.

*Fully local* — no network calls, no API keys, no external dependencies.

Tested on Omarchy 4.5.0 (Quattro shell, Qt 6.12).

## Install

Install the plugin either way:

**Via the Omarchy menu:** open the launcher (`Super` + `Space`), go to
**Setup → Plugins → Add Plugin**, and enter the GitHub link:

```
https://github.com/nico-m-dev/omarchy-convcalc.git
```

**Or via the command line:**

```sh
omarchy plugin add https://github.com/nico-m-dev/omarchy-convcalc.git --enable
```

## Update

```sh
omarchy plugin update io.github.nico-m-dev.convcalc
```

## Usage

1. Click the icon in the bar to open the panel.
2. Use the **Converters / Calculators** buttons at the top to switch mode.
3. **Converter mode** — pick a category from the strip above the fields, enter a value in either field; the other updates instantly.
4. **Calculator mode** — select a calculator from the same strip and fill in the fields.

The panel can also be driven from the shell. These routes go through the bar,
so on a multi-monitor setup they pick the focused monitor:

```sh
omarchy-shell shell toggle io.github.nico-m-dev.convcalc '{}'
omarchy-shell shell summon io.github.nico-m-dev.convcalc '{}'
omarchy-shell shell hide io.github.nico-m-dev.convcalc
```

The direct `omarchy-shell io.github.nico-m-dev.convcalc toggle` form also works,
but reaches whichever bar instance registered its IPC handler first.

The last-used mode, category, chosen units, and dropdown selections are stored
in this widget's inline entry in `~/.config/omarchy/shell.json` and restored
after a restart. Free-text calculator inputs are deliberately not saved.

Numeric inputs are read-only to Qt and are edited from physical key events.
These fields never read the system clipboard, so paste, cut, undo and redo are
intentionally unavailable in them; navigation, selection and copy still work.

## Configure

```sh
omarchy bar move io.github.nico-m-dev.convcalc --section center
```

## Remove

**Via the Omarchy menu:** open the launcher (`Super` + `Space`), go to
**Setup → Plugins → Remove Plugin** and select this plugin.

**Or via the command line:**

```sh
omarchy plugin remove io.github.nico-m-dev.convcalc
```

## Security

ConvCalc runs entirely as QML + JavaScript inside your existing Omarchy shell. It makes no network requests, needs no API keys, and uses no elevated privileges. All state is stored in your local shell configuration.

## Development

Run the read-only numeric-editor regression tests:

```sh
tests/run
```

## License

[MIT](LICENSE)