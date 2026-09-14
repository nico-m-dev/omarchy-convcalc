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

## Usage

1. Click the icon in the bar to open the panel.
2. Use the **Conversions / Calculators** tab at the top to switch mode.
3. **Converter mode** — pick a category from the left strip, enter a value in either field; the other updates instantly.
4. **Calculator mode** — select a calculator from the left strip and fill in the fields.

Settings (last-used mode, category, chosen units, and dropdown selections) are kept for the current shell session only. They are deliberately not persisted to disk across restarts — these are lightweight calculations that don't warrant long-term storage.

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

## License

[MIT](LICENSE)