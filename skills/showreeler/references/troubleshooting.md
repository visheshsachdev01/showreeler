# Troubleshooting

| What you see | What to do |
|---|---|
| Setup stops partway | Usually the connection. Run it again; it carries on from what is done |
| Chromium can't start on Linux | On Debian or Ubuntu, have the user run the `sudo` command setup printed; elsewhere, have them install Chromium's libraries with their package manager |
| Kokoro won't install | It needs Python 3.12 with `torch` 2.8. Let `setup.sh` use `uv`; don't use the system Python |
| First voice run seems stuck | It is downloading models. Later runs take seconds |
| Warnings from torch, `ctranslate2`, or duplicate `libav` classes | Harmless |
| "cue ... is not in the narration" | Copy the cue words exactly from `say` |
| "refused to press" | The guard worked. Ask the user about that button, or use `hover` |
| "refused to type a line break" | Use a `press` step, which needs the user's agreement |
| "blocked POST" and an empty page | `read_only` stopped a request the page needs. See `privacy.md` |
| Signed out | Run `film.py <project> --login` again. Short sessions may need filming in smaller groups |
| Steps run longer than the words | Fewer steps, shorter moves, more narration, or `min_seconds` |
| Pointer covers the words | Add a `hover` somewhere quieter, or `zoom` on the lowest line of the panel; on a heading it covers the line below |
| Page still loading in the picture | Add a `wait`, and put its loading text in `privacy.failed` |
| Voice drifts from the picture | You changed the voice or script and skipped a step. Run `timeline.py`, `mix.py`, film, render |
| Voice changed, picture finished | `voice.py`, `mix.py`, `render.sh <project> --join`, not `timeline.py` |
| "Sped up to fit" above 1.15 times | Shorten that line, or run `timeline.py` and film that shot again |
| Hiss or "shh" after words | `"clean_tail": true` in `voice`, then `mix.py` and `--join` |
| Name said wrongly | See Pronunciation in `voice.md` |
| Voice timing reported about 0.3 s early or late | Usually the listening tool, more so with music. Over 0.5 s is a real fault |
| Long silence reported | Fine if a card is meant to hold; otherwise add narration or shorten the shot |
| Private text reported | Add a rule, film that shot again. If it is harmless, add it to `privacy.fine` |
| The user can't play a file in the chat | Open its folder for them, or use QuickTime or VLC |
| Computer sleeps while filming | Plug it in and keep it awake (`caffeinate -i` on a Mac) |
