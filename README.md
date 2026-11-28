# nomusic

A Claude Code skill that removes background music from a video and **keeps the speaker's voice**. It runs locally and for free, nothing is uploaded, and the video stream is copied untouched.

## What you need
**Only Claude Code.** You do not need to install anything else yourself. On first use the skill makes Claude check your machine and set up whatever is missing, asking your approval first:

| Component | Who installs it |
|---|---|
| ffmpeg | Claude, through your package manager (`winget` / `brew` / `apt` / `dnf`), with your approval |
| Python 3 | Claude, the same way, if you do not have it |
| `audio-separator` + model (~67 MB) | Claude, into a private virtual environment (`~/.cache/nomusic`), so your system Python is untouched |

What it cannot do for you:
- Approve admin prompts (UAC / `sudo` password). You will be asked to confirm those.
- Work offline on the first run. It needs internet access to PyPI and GitHub to download the packages and the model.
- Install system software on a machine with no package manager at all. Claude will then give you the download link.

Expect the first run to take a few minutes (downloads). After that, processing takes roughly twice the length of the clip on a normal CPU. No GPU is needed.

## Install the skill
**Option A: as a Claude Code plugin (recommended).** In Claude Code run:
```
/plugin marketplace add axx-KSA/claude-skill-nomusic
/plugin install nomusic@axx-ksa-skills
```
Then just ask: "remove the music from this video, keep the voice". The skill can also be called as `/nomusic:nomusic`.

**Option B: copy the skill folder.** Copy `skills/nomusic/` to `~/.claude/skills/nomusic/` (all projects) or `.claude/skills/nomusic/` inside a project. Then run `/nomusic`.

## Use without Claude
```bash
./skills/nomusic/scripts/remove_music.sh input.mp4 [output.mp4]
```
Needs `ffmpeg` and Python 3 already installed. It builds its own venv and downloads the model on first run.

## How it works
1. Extract the audio with ffmpeg.
2. Separate vocals from music with [`audio-separator`](https://github.com/nomadkaraoke/python-audio-separator) and the `UVR-MDX-NET-Voc_FT` model.
3. Put the vocals-only track back on the original video (`-c:v copy`, AAC 192k).

## Limitations
- Loud music, music with voice-like instruments or singing, or heavy reverb on the speech can leave traces or artifacts.
- Sound effects are removed together with the music; only human voice is kept.
- The result cannot be verified by Claude by ear. Listen to the output yourself.
- Tested on Linux only. The Windows and macOS commands are standard but have not been verified.

## Credits and licenses
- This skill: MIT (see `LICENSE`).
- `audio-separator` and the UVR models belong to their authors; check their licenses before commercial use.
