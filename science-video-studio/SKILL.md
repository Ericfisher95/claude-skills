---
name: science-video-studio
description: Build code-driven popular science and explainer animations in Google Antigravity using a staged workflow (prototype, visual realism upgrade, unified documentary voiceover with audio-driven timeline sync, and localized rendering/export) powered by Remotion (for multi-chapter and long-form videos) or HTML5 Canvas (for fast short prototypes). Use whenever the user asks to create a science video, popular science animation, explainer short or long video, Remotion video project, or storyboarded educational MP4.
---
# science-video-studio

Produce popular science and explainer videos by combining code-controlled motion (Remotion React compositions or HTML5 Canvas), photorealistic generated/stock textures, and unified documentary narration in a staged, reviewable workflow. Humans direct content, style, and sign-off while Antigravity handles coding, asset integration, audio-driven timing, and localized segment re-renders.

## When to Use

- The user wants to create a popular science, educational, or explainer video from a topic, article, outline, or multi-shot storyboard.
- The user wants a controllable Remotion or Canvas workflow where camera motion, diagrams, subtitles, and individual shots can be edited precisely without regenerating the whole video.
- The user wants to follow the staged production method: script freeze -> prototype/style test -> visual realism compositing -> voiceover and audio-driven timeline sync -> localized revision and MP4 or timeline export.

## Project Mode Selection

- **Short video (< 2 min) or quick concept test**: Build either a lightweight Remotion composition or a self-contained HTML5 Canvas studio preview.
- **Mid/Long-form video (2+ min, multi-chapter, charts/typography/3D)**: Default to a **Remotion** project (`npx create-video@latest --skills`) so every shot or chapter lives in an isolated React component and can be previewed in Remotion Studio, rendered in parallel chunks, or exported to OpenTimelineIO for final assembly in CapCut/Jianying, DaVinci Resolve, or Premiere.

## Steps

### Stage 1: Freeze Script and Build a Runnable Prototype

1. Convert reference articles, notes, or outlines into conversational spoken narration. Cut dense tables, long equations, and citations out of the spoken script and assign visual data to on-screen graphics instead.
2. Break the script into numbered shots (`shots.json` or `src/data/shots.ts`) with each shot's `id`, `title`, `narration`, and concise `visualDirection`.
3. Scaffold the runnable prototype:

   - For **Remotion**: initialize with `npx create-video@latest --skills` (or `npx remotion skills add` inside an existing project so official Remotion rules are active), create one component per shot under `src/shots/ShotXX.tsx`, wire a master `<Series>` composition in `src/Root.tsx`, and launch `npx remotion studio` for live scrubbing and single-shot review.
   - For **HTML5 Canvas**: build a single self-contained HTML studio with a 16:9 viewport, deterministic seeded randomness, multi-segment timeline scrubber, single-shot loop toggle, subtitle toggle, and keyframe PNG export.

4. For long-form videos, test the hardest 30-60 second sequence first as a style audition before building all chapters. Pause for user review on structure and pacing.

### Stage 2: Upgrade Visual Realism and Freeze Style

1. Let code control geometry, camera push/pull, parallax, diagrams, particles, typography, and transitions; use generated or curated 16:9 images to supply photorealistic textures and focal art where procedural graphics fall short.
2. Composite textures cleanly using camera zoom/pan interpolation (`interpolate()` / `spring()` in Remotion), screen/overlay blend modes, and radial feathered masks so edges vanish into the scene.
3. Render and inspect keyframe stills (`npx remotion still` or Canvas PNG export) for each shot to confirm the visual meaning matches the narration before polishing motion. Freeze the visual style guide (palette, typography, subtitle layout, transition rhythm).

### Stage 3: Unified Voiceover and Audio-Driven Timeline Sync

1. Once narration wording is frozen, generate or import one audio clip per shot (`public/audio/shot_01.mp3`, etc.) using a **single consistent narrator voice** across the entire project so tone and timbre never drift between shots.
2. Trim excess leading and trailing silence with `ffmpeg` and measure exact per-shot audio durations with `ffprobe`:

   ```bash
   ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 public/audio/shot_01.mp3
   ```

3. Let sound drive duration: compute each shot's frame count from `Math.ceil((leadIn + realAudioDuration + breathingPause) * fps)` (typical `leadIn`: 0.25-0.30s; `breathingPause`: 0.55-1.20s). Store exact durations in `shots.json` and use Remotion's `calculateMetadata` (or proportional timeline segments in Canvas) so every visual cue and transition shifts automatically when a line changes.
4. Add a subtle ambient sound bed or licensed background music track ducked during speech (-20 dB to -26 dB) so the voiceover stays crystal clear.

### Stage 4: Localized Revisions, Segment Rendering, and Release Checks

1. Keep revisions localized: when the user requests changes to a single shot (visuals, timing, or narration), update only that shot's component, asset, or audio file and re-render only the affected segment, then shift downstream clips automatically.
2. For long-form videos, render chapter-by-chapter or segment-by-segment MP4s and concatenate with `ffmpeg`, or export an editable OpenTimelineIO timeline for final finishing in CapCut/Jianying, Premiere, or DaVinci Resolve:

   ```bash
   npx remotion render src/index.ts MainVideo out/final.mp4 --codec=h264 --pixel-format=yuv420p
   ```

3. Track every review note (script, visuals, audio, factual accuracy) in a `REVIEW.md` checklist until every item is closed.
4. Before publishing, verify commercial/platform licensing for all music, fonts, maps, stock footage, and cloned voices, and disclose AI-generated content where required by the target platform.

## Gotchas

- Never hardcode equal fixed shot durations once voiceover exists; always derive frame counts from `ffprobe`-measured trimmed audio durations.
- Keep one consistent narrator voice across every shot in a project; if regenerating one line later, match the exact voice, speed, and loudness (`loudnorm` in `ffmpeg`).
- In Remotion, avoid `Math.random()` inside render loops; always use Remotion's deterministic `random(seed)` so parallel multi-frame rendering never flickers.
- Keep intermediate renders and review frames separate from `out/` so final shareable MP4 files are never confused with stale drafts.
- Remind the user to pair this skill with official Remotion skills (`npx skills add remotion-dev/skills`) when working inside a Remotion workspace.
