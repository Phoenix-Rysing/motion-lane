---
name: motion
description: Motion-graphics lane for Claude Code and Codex. Make launch videos, showreels, product reels, animated explainers, motion ads, kinetic type, UI-morph films, logo stings and social clips rendered from code (seek(t) HTML -> MP4) with synthesized music/SFX and a self-critique loop. Use for "make a video / motion graphics / reel / promo / launch film / animated ad / hero video for the site", "animate this UI", "in the style of this video", "storyboard a video".
---

# motion: the motion-graphics lane

A film is a folder with one `index.html` whose `window.seek(t)` paints any moment. The `motion` CLI
renders it frame by frame in headless Chromium, synthesizes the score from `FILM.cues`, mixes to
-14 LUFS and checks its own frames. Same lane from Claude Code and Codex. The method comes from
Lukas Margerie's walkthrough and Movez's motion design course; the intake interview and storyboard
gate come from a Chase AI video. Prompt library: `references/prompts.md`. House rules every film obeys:
the template's `AGENTS.md` (copied into each film; `CLAUDE.md` imports it).

The prompt is 10%; the harness is 90%. The harness = real assets + a reference + a state list on a
beat grid + the seek(t) engine + looking at your own frames until every score is 8+.

Settings (environment):
- `MOTION_REVIEW_DIR`: where gate outputs are copied for the person to look at. Unset: `<film>/out/review/`.
- `MOTION_CHROME` or `CHROME_PATH`: a Chromium binary, when Playwright's cached headless shell is missing.

## Effort
New film: the strongest model at high reasoning (max when the first 3 s carry a launch). Fixes and
re-renders: medium. Iteration is the method, not a failure.
A weak film is a brief problem before it is an effort problem: the same one-liner made solid reels at
low and high effort (20-30 min); max effort was best but took 8 h. Fix the brief, references and storyboard first.

## 0. Intake interview (one round, then defaults)
Run it for every new film. Skip it only when the request says "just go" or the run is unattended
(overnight, a background goal); then the table below fills every gap. If the subject is missing, ask
for it in plain text first. Then ask only what the request hasn't answered, in ONE round: Claude = one
`AskUserQuestion` call (up to 4 questions, the default first as "(Recommended)"); Codex = one message
listing the questions with their defaults, then wait.
1. **Length + format**: 15 s 9:16 · 30 s 16:9 explainer · 1:1 social clip.
2. **Look**: a named style (kinetic type, UI-morph product film, 3Blue1Brown-style explainer, cut paper,
   risograph, sketchbook, cross-hatch, isometric) or a reference video/image (step 3).
3. **Sound**: licensed track · synth score (drafts) · narration-first (the VO drives the picture, see
   Voice) · silent.
4. **Recurring hero**: a character, object or shape that carries from the first shot to the last, or none.
The answers go into `docs/brief.md` at step 1.

| Input | Default |
|---|---|
| Subject / product + URL | required, the one thing to ask for if absent |
| Duration | 15 s (6-8 shots) |
| Formats | 1080x1920 first; 1:1 and 16:9 from the same timeline if asked |
| Brand | gathered from the URL (step 2) |
| Reference | none → pick a named style; whatships.com, Dribbble motion, competitors' launch films |
| Music | synthesized in code, 120 BPM; a supplied file goes in `audio/` and gets measured |
| Voiceover | none (see Voice) |
| Where | `<project>/motion/<slug>/` inside a project, else `~/Videos/motion/<slug>/` |

## Approval gates (every film)
Every film reaches the person in four stages, and each stage waits for their approval before the
next one starts.
1. **Hero still** (step 3a): one fully rendered main image at final quality: final size, final look,
   real assets, the hero in place. It settles the look before anything is built around it.
2. **Storyboard** (step 5a): one key pose per shot plus the shot list. It settles story, framing and text.
3. **720p preview** (step 8a): the whole film at 720p with sound. Every change round iterates here and
   re-renders at 720p, never at final quality, until they say the cut is right.
4. **Final** (step 8b): the highest-quality render (full size, full sub-samples, every format asked
   for) starts only after they approve the 720p cut.

Each stage's output goes to the review folder (`$MOTION_REVIEW_DIR`) under a dated name that says the
stage (`<slug>-1-hero-<date>.png`, `-2-storyboard-`, `-3-preview-720p-v<n>-`, `-4-final-<size>-`), then
STOP and wait. Log every verdict in `docs/review_log.md`. A change asked at a gate redoes that stage and
shows it again. Cost is why: a change at gates 1-2 costs seconds, at gate 3 under an hour, at gate 4
hours on a long 1080p film. Unattended runs and "just go" requests skip the intake interview, not the
gates: they do the work up to the next gate, queue it and stop, and never start a final render on their
own. Skip a gate only when the person says so for that film. Fixes to a delivered film re-enter at gate 3.

## Pipeline
1. **Scaffold**: `motion new <dir>`. Write `docs/brief.md` from the director's brief in
   `references/prompts.md`, scaled to the job (a 15 s reel needs ~10 lines, a 2 min film all of it).
2. **Assets** (branded work): screenshot the real pages with your browser tool (full page when
   useful) into `<dir>/assets/<name>.png`, and read the page source to find logo, colors and font
   names. Download direct asset files (logo SVG/PNG, woff2 fonts) into `assets/` and declare fonts with
   local `@font-face`. List what you found before animating. Never redraw product UI from imagination.
   Local design exports (Claude Design HTML, Figma exports) can be rendered with the lane's own headless
   Chromium (playwright-core in this repo) to crop UI face-on, e.g. flatten a perspective `matrix3d` and
   element-screenshot at 2x.
3. **Reference** (optional): `yt-dlp -o refs/ref.mp4 <url>` (X and YouTube work), then
   `motion sheet --video refs/ref.mp4 --every 0.5` and study `refs/ref-contact.png`. Write
   `docs/style_guide.md`: palette (hex), type (family, weight, tracking), shot lengths, transition
   types, camera moves, texture/grain, how text enters and exits. Grammar only, never content.
   Image references: read them directly; copy their look, or use them as assets if the person says so.
3a. **Hero still (gate 1)**: make `seek(t)` paint the film's main image (the hero at its best moment,
   in the final palette, type, assets and lighting) and render it full size at final quality:
   `motion sheet --poster <t>` → `out/poster.png`. Look at it yourself first and fix anything off-brief
   or off-brand, then copy it to the review folder and STOP. The approved still is the look every later
   shot matches. A good gate-1 set: the hero, one alternate look of the same frame (`-1-hero-alt-<look>-`),
   and two detail stills (`-1-detail-<what>-`), so the person picks a look and sees close-up quality
   before the storyboard.
   Real hardware: model it 1:1 from the person's photos, and repaint the product's own screen from the
   photo with every label and readout transcribed. A concept look over real hardware: keep the real
   frame as the visible structure and put the concept's skin inside it.
4. **Beat grid**: synthesized score: analytic grid (`M.grid(120, DUR)`). Real track (better than synth
   for anything client-facing; synth scores read as cheap): cut the excerpt on a downbeat with ffmpeg into
   `audio/track.wav` (end on the song's real ending when you can, or bake an `afade`), then
   `motion beats audio/track.wav > beats.json` (fits a steady grid for produced music). Author the picture on a
   nominal grid and retime it: `R = M.retime(beats, 0.5)`, `seek(t) => draw(R.toNominal(t))`, cue times
   `R.toReal(n)`. Line up big picture moments with the song's own crashes and final hit. Pick tracks within ~5% of
   the nominal tempo so springs keep their feel; check tags for "ai generated" and skip "corporate/inspiring".
5. **Story + state list**: the logline and what the viewer should feel at the end go at the top of
   `docs/shotlist.md`; under them, a table on the beat grid (beat/time · shot/state · camera ·
   on-screen text · SFX) with one key time per shot (the moment its state has fully landed).
5a. **Storyboard (gate 2)**: before any motion, make `seek(t)` paint each shot's key pose as a still:
   real layout, type, assets, palette, the hero; no springs yet. `motion sheet --at <key times>` →
   `out/storyboard.png` (numbered tiles = shotlist rows). Look at it yourself first and fix anything
   off-brief, then copy it to the review folder, post the shot list next to it and STOP. Changes here
   cost seconds; after animation each one costs a render loop. Unattended runs: critique it against the
   brief yourself, queue it and stop (see Approval gates). The approved poses become the frames the
   animation lands on.
5b. **Footage** (stock, B-roll, screen recordings): `motion clip <video> --size WxH --from S --to S
   --vf "<grade>"` writes a frame sequence; in the film `c = await M.clip('assets/clips/<name>')`, make `seek`
   async and draw `await c.frame(t - start)` into a canvas. Frame-accurate and codec-free. Stock video:
   Pexels; music: Pixabay. Log every source + license in `docs/SOURCES.md`; never caption stock people
   as the client's customers.
6. **Build**: edit `index.html`: scenes on the grid, springs from `lib/motion.js`, layout in
   `M.layout` units, cues pushed on the same events (click per cursor press, whoosh per morph,
   thump on the logo, music voices per beat). Long films: write `docs/ANIMATION_GUIDE.md` first and
   split chapters across subagents so they code in one style.
7. **Critique loop**: `motion check` (must pass: contract, determinism, readability, clipping), then `motion sheet [--strip T]`, then LOOK at
   `out/contact.png`, `out/phone.png`, `out/strip.png` (Claude: Read the PNG; Codex: view_image).
   Run the critique pass in `references/prompts.md`, log scores + 3 worst problems in
   `docs/review_log.md`, fix, repeat. 3 rounds minimum; stop when every score is 8+.
   `motion preview` serves a live scrub view if the person wants to watch.
8. **Render**: `motion render` (`--from/--to` for section previews, `--size 1080x1080` /
   `1920x1080` for more formats, `--sub 1 --fps 30` for a quick draft), then
   `motion sheet --poster <best t>`. Final contact sheet: `motion sheet --video out/final.mp4`.
   Rough timing on a laptop: canvas-only films ~5 s per film-second; DOM + CSS-3D films ~40 s per
   film-second at `--sub 4` (a 16 s reel: about 11 min), so run finals in the background. Sound changes
   after picture lock: `motion render --audio-only` (seconds, keeps the rendered picture).
8a. **720p preview (gate 3)**: once the critique loop passes, render the whole film with sound at
   720p: `motion render --size 1280x720` (vertical `720x1280`, square `720x720`) →
   `out/final-1280x720.mp4`, plus `motion sheet --video` of it. Heavy films (path-traced, CSS-3D at
   length) belong on the strongest machine you have, under `nice`. Watch it yourself for timing and
   obvious glitches, then copy the MP4 and its contact sheet to the review folder and STOP. Change rounds
   loop here: fix, re-render 720p (a `--from/--to` section when only one shot changed, then the whole cut
   once more), show again, bump `v<n>`.
8b. **Final (gate 4)**: only after the 720p cut is approved: run the final render at the highest
   quality (full size, full `--sub`, every format asked for). For long renders, check free disk and
   that nothing else is using the GPU first.
9. **Deliver**: copy `out/final.mp4` (+ formats) and `out/contact.png` to the review folder.
   Report: path, final scores, what you'd improve next.

## Pacing
Readability beats density. Independent headlines, callouts and labels need 1 s + 0.25 s per word.
Narration captions use persistent phrases with word highlighting, not isolated flashing words: their
timing follows speech, so the independent-label hold rule does not apply (a sane floor: each phrase at
least 0.55 s, at most ~26 characters/s, and a look at phone size). `motion check` measures DOM text
against the independent-label rule; canvas speech captions need their own timing check.
It also fails any visible DOM text cut for 0.3 s or more by the frame, an `overflow: hidden` card, or its own
`clip-path` edge (script and italic glyphs overhang their box: reveal wipes must run past both edges and end at
`none`). Long lines shrink to fit inside their container; slams and pops must start small enough to stay in frame;
moving labels fade out before they reach an edge.
Fixes, in order: fewer words, fewer items per shot, longer shots. On a fixed beat grid, author the motion
without pauses and add read holds: `HOLDS = [[n, extra]]`, `n = toOld(R.toNominal(t))`, where each hold freezes
the choreography at a moment its text is fully on screen (springs settled, before any exit fade). Keep hold
lengths in whole beats and their total in whole bars, then start the music excerpt that many bars earlier so the
ending still lands. Real-time elements (flag wind, footage, a slow float) keep moving through holds.

## Sound
`FILM.cues` = `[{ t, type, f?, len?, gain? }]`, synthesized deterministically at render time.
Voices: `kick snare hat bass(f) pluck(f) tone(f)` for music, `click pop thump whoosh riser` for UI.
Write the score as code over the beat grid (bassline as frequencies, plucks for melody/chords)
so picture and sound share one timeline. Extra audio (supplied music, voiceover) goes in
`FILM.tracks = [{ src, at, gain }]`. `motion sfx <dir> out.wav` renders the score alone to audition.

## Voice
Any TTS you have (a voice-cloning service through its MCP connector works well). Save to
`audio/vo.wav`, add to `FILM.tracks`, retime shots to the VO. Without one: no voiceover.
Narration-first (a supplied VO file, or one from TTS): record the VO before the shot list,
get word times with `uvx whisper-ctranslate2 audio/vo.wav --model small.en --word_timestamps True
--output_format json --output_dir audio`, and put every shot change and caption on the word that names it.
`espeak-ng` is for timing scratch tracks only, never a deliverable.

## Routes
- **A (default)**: one `index.html`, canvas/SVG/DOM, zero dependencies. Opus picks this unprompted
  and it gives the best results; everything above assumes it. DOM films are fine: set transforms
  (including CSS 3D with `perspective`) and text inside `seek(t)`, never via CSS transitions.
- **B (only when asked by name)**: HyperFrames (`npx hyperframes init`, HTML+GSAP) or Remotion
  (React). Not bundled; the critique loop and rules still apply (`motion sheet --video`).
- **Mixed**: video-model base shots traced over in code (generate-then-trace).
- **Path-traced product films** (three-gpu-pathtracer inside `seek(t)`), lessons learned:
  - Same frame, same pixels on every page load: the tracer orders meshes, materials, textures and lights by
    three.js uuid, which is random per page, so each page samples the lights in its own order and traces its own
    grain (`motion check` fails determinism). Number every uuid in scene order before `pt.setScene`.
  - Black bands that come back on the same frames every run are not a GPU dropout: with fixed seeds a NaN/Inf
    sample lands on the same pixel each time and the bloom blur smears it into bands. Zero NaN/Inf before bloom.
  - A GPU can drop out (Vulkan "device lost") and return a blank white frame with exit 0, or leave a pure-black
    block in a frame rendered at the same time on another GPU. Check every batch for white frames and black tiles.
  - Basic-material meshes become one-sided emitters in the tracer: a backdrop seen from inside needs its
    normals flipped (`geometry.scale(-1, 1, 1)`).
  - Look-dev at 96-128 spp and 960x540 to 1600x900 is enough to judge; finals much higher.
  - A part that reads fake is modelled from photos, not memory. Write the visible features down (shapes,
    counts, colours, labels, marks) and model each one. Small real-world marks sell it: marker lines, tally
    marks, data-matrix labels, paint dots, zip ties, warning labels. Paint per-unit variation into one canvas
    atlas spread over all units. The tracer packs textures at `pt.textureSize` (2048): larger canvases are downscaled.
  - Check decals and labels are not hidden under other geometry. Punched sheet steel gets real openings
    (`ExtrudeGeometry` holes): hole walls catch light, painted dots never do. Rounded edges on every moulded part.
  - Zinc/steel hardware under a strong softbox blows out: base colour ~`#76797d`, roughness ~0.5. Black product
    panels: satin (roughness ~0.43) plus a strip softbox above the front. Change one light at a time with exposure fixed.
  - A `//` comment appended to a line of statements silently disables everything after it.
  - Blender Cycles is a solid offline alternative for product shots when the browser tracer is too slow.

## Hard rules
- Real product UI and real logos only. Never invent screens or claims; metrics come from the person or the site.
- No Math.random, timers, clocks, CSS transitions/animations in film code (`motion check` enforces).
- Banned looks: centered title on gradient, everything fading in, corner labels, frame borders,
  glow on UI chrome, generic particles. Something new every 2-4 s, hook in the first 2 s.
- API keys only in `.env` by name; never in prompts, film code or screenshots.
- No paid APIs or purchases without the person's OK. No paid motion kit is needed.

## Cross-agent use
The same skill folder works for Claude Code (`~/.claude/skills/motion`) and Codex (`~/.codex/skills/motion`).
Good fits for a second agent: long critique loops and multi-format batches.
