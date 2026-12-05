# Graphire Tablet

> [!IMPORTANT]
> LLM disclosure: This codebase was written with substantial help from large language models: AI coding agents working from the [`AGENTS.md`](AGENTS.md) brief in this repo.

**Latest release:** v<!-- version -->1.2.1<!-- /version --> · [Download](https://github.com/L-K-M/graphire-tablet/releases/latest)

This is a fork of Walter Tengler’s native macOS driver for Wacom USB tablets. For installation instructions, supported models, and the driver documentation, see the [original Graphire Tablet project](https://github.com/portwally/graphire-tablet).

## Changes in this fork

- **Lift-off height** on the original Graphire ET-0405-U can be set manually or calibrated with a 10-second sweep.
- **Cordless mouse tracking** adds adjustable jitter reduction, stationary calibration, and speeds up to 12×. A regular mouse or trackpad can share the cursor while the Graphire mouse rests on the tablet.
- **Scroll wheel** settings control lines per notch, scroll direction, and the wheel-click action.
- **Settings** are organized into General, Pen, and Mouse tabs with contextual help. General shows the connected tablet or an unplugged USB cable.

[Upstream pull request #1](https://github.com/portwally/graphire-tablet/pull/1) includes screenshots and testing notes.

## License

Graphire Tablet's own code is released under the [MIT License](LICENSE), preserving Walter Tengler's upstream copyright and license. The app bundles no third-party library dependencies; `Third-Party-Notices.txt` in the app bundle records that provenance and the Apple platform/runtime components it relies on.
