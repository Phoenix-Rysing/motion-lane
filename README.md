# motion-lane

Motion graphics made from code. A film is a folder with one `index.html`. The page sets `window.FILM`,
`window.READY` and `window.seek(t)`, and `seek(t)` paints the exact frame for time `t`. The `motion` CLI
opens it in headless Chromium, grabs every frame, writes the score from `FILM.cues`, mixes to -14 LUFS
and checks its own work (determinism, text you can't read in time, text cut off by the frame).

It comes with a skill (`skill/`) so Claude Code or Codex can direct the whole film: intake questions,
hero still, storyboard, 720p preview, final. Each stage stops for your OK.

## Install

You need Node 22+, ffmpeg, and uv (only for `motion beats`).

```sh
git clone <this repo> motion-lane && cd motion-lane
npm install
npx playwright-core install chromium-headless-shell   # or set CHROME_PATH to a Chromium you have
npm link                                              # puts `motion` on your PATH
motion doctor
```

Skill for your agent:

```sh
ln -s "$PWD/skill" ~/.claude/skills/motion    # Claude Code
ln -s "$PWD/skill" ~/.codex/skills/motion     # Codex
```

## Use

```sh
motion new my-film            # scaffold a film
motion preview my-film        # live preview in a browser (space pauses, arrows scrub)
motion check my-film          # render contract, determinism, readability, clipping, fonts
motion sheet my-film          # contact sheet + phone test (--at T1,T2 for a storyboard)
motion render my-film         # MP4 with sound (--size 1280x720, --from S --to S, --silent)
motion clip footage.mp4       # video to frames that M.clip() reads
motion beats track.wav        # bpm, beats, downbeats, hits
```

Or just ask your agent for a video and it uses the skill.

Settings: `MOTION_REVIEW_DIR` is where the agent drops each stage for you to look at (default
`out/review/` in the film). `MOTION_CHROME` or `CHROME_PATH` points at a Chromium if the bundled one
is missing.

## Test

```sh
npm test    # quick parse check, then a 1 second render with audio, loudness and clip checks
```

## License

MIT
