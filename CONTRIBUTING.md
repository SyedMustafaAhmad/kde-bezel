# Contributing

**Report a problem:** open an issue with your computer model, display scale, a screenshot, and the output of `bezel doctor`.

**Change something:**

1. Edit `src/` or `build/`, never `dist/`. Most visual changes are one value in `src/tokens.json`.
2. `pip install shapely resvg-py pillow`
3. `python3 build/build.py && python3 build/site.py && python3 tests/lint.py`
4. Try it: `./install.sh --dark`, and `bezel uninstall` when you are done.
5. Commit the changed `dist/` and `docs/` together with the source.

How everything fits together, and the traps, are in [CLAUDE.md](CLAUDE.md). Every text colour must reach a contrast of 4.5:1;
the check tells you. By contributing you agree to the licences named in the README. Please bring only artwork you made.
