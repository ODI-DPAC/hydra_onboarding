#!/usr/bin/env bash
# Render onboarding.md to revealjs HTML with Quarto, export the slides to PDF
# and per-slide PNG screenshots with decktape, extract speaker notes to text
# files, build a Markdown document page (doc_output/onboarding_page.md),
# synthesize per-slide narration audio with kokoro-tts, and assemble the final
# video with ffmpeg at video_output/onboarding.mp4.
#
# Requirements: quarto, decktape, python3, kokoro-tts, and ffmpeg on PATH, plus
# the Kokoro v1.0 model files (kokoro-v1.0.onnx and voices-v1.0.bin) either in
# the repo root or pointed to via KOKORO_MODEL and KOKORO_VOICES env vars:
#   curl -LO https://github.com/nazdridoy/kokoro-tts/releases/download/v1.0.0/kokoro-v1.0.onnx
#   curl -LO https://github.com/nazdridoy/kokoro-tts/releases/download/v1.0.0/voices-v1.0.bin
#
# Locally quarto, decktape, and ffmpeg live in the "quarto" mamba env:
#   mamba create -n quarto -c conda-forge quarto nodejs ffmpeg
#   mamba run -n quarto npm install -g decktape
# then run:  mamba run -n quarto ./render_onboarding_outputs.sh
set -euo pipefail

cd "$(dirname "$0")"

AUDIO_FORMAT="${AUDIO_FORMAT:-mp3}"
VOICE="${VOICE:-am_echo}"
SLIDE_PAUSE="${SLIDE_PAUSE:-0.5}"
SILENT_SLIDE_DURATION="${SILENT_SLIDE_DURATION:-3}"

mkdir -p slide_outputs
rm -rf slide_outputs/slide_images
mkdir -p slide_outputs/slide_images

rm -rf video_output/narration_text video_output/audio_outputs
mkdir -p video_output/narration_text video_output/audio_outputs

# 1. Build the revealjs slides (a single self-contained HTML file) and move it
#    into slide_outputs/ (Quarto's --output-dir only applies to Quarto projects
#    with a _quarto.yml, and --output does not accept directory paths).
quarto render onboarding.md --to revealjs
mv onboarding.html slide_outputs/onboarding.html

# 2. Export each slide to a PDF page and a PNG screenshot in
#    slide_outputs/slide_images/ (reveal.js default slide size is 1050x700).
#    --no-sandbox is needed on GitHub's Ubuntu runners.
decktape reveal --size 1050x700 --chrome-arg=--no-sandbox \
  --screenshots \
  --screenshots-directory slide_outputs/slide_images \
  --screenshots-format png \
  slide_outputs/onboarding.html slide_outputs/onboarding.pdf

# 3. Strip the trailing _<width>x<height> dimensions from decktape's filenames
#    (e.g. onboarding_1_1050x700.png -> onboarding_1.png).
for f in slide_outputs/slide_images/onboarding_*_*x*.png; do
  [ -e "$f" ] || continue
  mv "$f" "${f%_*.png}.png"
done

# 4. Extract <aside class="notes"> for each slide to video_output/narration_text/#.txt.
python3 extract_narration.py \
  --input slide_outputs/onboarding.html \
  --output-dir video_output/narration_text

# 5. Build a Markdown page pairing each slide image with its narration text.
mkdir -p doc_output
slide_images=()
while IFS= read -r line; do
  slide_images+=("$line")
done < <(printf '%s\n' slide_outputs/slide_images/onboarding_*.png | sort -V)

{
  first=true
  for img in "${slide_images[@]}"; do
    [ -e "$img" ] || continue
    base="$(basename "$img" .png)"
    slide_num="${base#onboarding_}"
    txt="video_output/narration_text/${slide_num}.txt"

    if [ "$first" = true ]; then
      first=false
    else
      printf '\n---\n\n'
    fi

    printf '![Slide %s](../%s)\n' "$slide_num" "$img"
    if [ -f "$txt" ]; then
      printf '\n'
      cat "$txt"
    fi
  done
} > doc_output/onboarding_page.md

# 6. Synthesize narration audio for each slide with kokoro-tts.
KOKORO_ARGS=(--voice "${VOICE}" --format "${AUDIO_FORMAT}")
if [ -n "${KOKORO_MODEL:-}" ]; then
  KOKORO_ARGS+=(--model "${KOKORO_MODEL}")
fi
if [ -n "${KOKORO_VOICES:-}" ]; then
  KOKORO_ARGS+=(--voices "${KOKORO_VOICES}")
fi

for txt in video_output/narration_text/*.txt; do
  [ -e "$txt" ] || continue
  slide_num="$(basename "$txt" .txt)"
  kokoro-tts "$txt" "video_output/audio_outputs/onboarding_${slide_num}.${AUDIO_FORMAT}" \
    "${KOKORO_ARGS[@]}"
done

# 7. Combine each slide image + narration audio into an intermediate clip, then
#    concatenate in natural slide order into video_output/onboarding.mp4.
tmp_clips_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_clips_dir"' EXIT
concat_list="${tmp_clips_dir}/concat.txt"

for img in "${slide_images[@]}"; do
  [ -e "$img" ] || continue
  base="$(basename "$img" .png)"
  audio="video_output/audio_outputs/${base}.${AUDIO_FORMAT}"
  clip="${tmp_clips_dir}/${base}.mov"

  if [ -f "$audio" ]; then
    ffmpeg -y -v error \
      -loop 1 -framerate 30 -i "$img" \
      -i "$audio" \
      -vf "pad=ceil(iw/2)*2:ceil(ih/2)*2" \
      -af "apad=pad_dur=${SLIDE_PAUSE}" \
      -c:v libx264 -tune stillimage -pix_fmt yuv420p \
      -c:a pcm_s16le -ar 44100 -ac 2 \
      -shortest "$clip"
  else
    ffmpeg -y -v error \
      -loop 1 -framerate 30 -i "$img" \
      -f lavfi -i anullsrc=channel_layout=stereo:sample_rate=44100 \
      -vf "pad=ceil(iw/2)*2:ceil(ih/2)*2" \
      -c:v libx264 -tune stillimage -pix_fmt yuv420p \
      -c:a pcm_s16le -ar 44100 -ac 2 \
      -t "${SILENT_SLIDE_DURATION}" "$clip"
  fi

  printf "file '%s'\n" "$clip" >> "$concat_list"
done

ffmpeg -y -v error \
  -f concat -safe 0 -i "$concat_list" \
  -c:v copy \
  -c:a aac -b:a 192k \
  -movflags +faststart \
  video_output/onboarding.mp4
