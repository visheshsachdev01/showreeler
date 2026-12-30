# Tools and setup

## Install

`setup.sh` installs everything. Where `uv`, Node.js 18 or newer, or ffmpeg is missing, it downloads a private copy, so no admin password is needed and nothing already on the computer is changed. Their sources are the official `uv` installer, nodejs.org (checksum verified) and the `static-ffmpeg` package.

- macOS: nothing to install first.
- Linux: `curl`, `tar` and a C++ compiler with `make` first (`gcc-c++ make` on Fedora, `build-essential` on Debian and Ubuntu; Japanese voice support is built from source, and installing these needs an admin password), and for Chinese or Japanese the Noto CJK fonts (`fonts-noto-cjk` on Debian and Ubuntu, `google-noto-sans-cjk-fonts` on Fedora). Chromium may also need system libraries; on Debian and Ubuntu setup prints the one `sudo` command for the user to run, and elsewhere they come from the package manager.
- Windows: use WSL (Ubuntu inside Windows). Not tested.

Programs go in `~/.showreeler` (change with `DEMO_VIDEO_HOME`), shared by all projects, and Remotion in each project. Chromium, the voice and listening models, and `uv`'s own downloads go in their usual shared folders (`ms-playwright`, `huggingface` and `uv`, under `~/Library/Caches`, `~/.cache` or `~/.local/share`). To remove everything, delete `~/.showreeler` and the project; delete those shared folders only if nothing else on the computer uses them. The first voice run downloads the voice and listening models. Allow about 5 GB of free space plus the footage. The scripts were tested on a Mac with Apple silicon. On Fedora 45 (x86_64), setup and a web-page demo from plan.py through check.py, guide.py and walkthrough.py have been run; the recording, slides and translation paths and other Linux systems haven't been tried.

## What each tool does

| Tool | Job | Cost and licence |
|---|---|---|
| Claude | Plans, writes, runs and checks everything | Your Claude plan |
| Playwright and Chromium | Opens the product, moves the pointer, takes one picture per frame at 30 a second | Free, open source |
| Kokoro 0.9 | Speaks the script on your computer | Free, Apache 2.0 |
| faster-whisper | Writes down what was said, to compare with the script | Free, MIT |
| Remotion 4 | Cards, callouts, frame, brand and rendering | Free for individuals and small companies; larger companies need a paid licence. Check remotion.dev/license |
| ffmpeg, ffprobe | Joins, levels and measures | Free. Terms depend on the build |
| RapidOCR | Reads text in pictures: Latin letters and Chinese, not Hindi | Free, Apache 2.0 |
| spaCy, with its small English model | Spots likely people's names | Free, MIT |
| OpenCV | Follows and hides text in recordings | Free, Apache 2.0 |
| python-docx, python-pptx, pypdfium2 | Write guides; read documents and slides | Free, open source |
| NumPy, SoundFile, Pillow | Sound and picture handling | Free, open source |

PowerPoint files are turned into pictures by LibreOffice if it is installed. Without it, export the deck to PDF, and pass the PowerPoint file as `--notes` to keep the speaker notes.

Check licences yourself before commercial use; they change.

Filming one picture per frame is slower than live recording, but the pointer and scrolling are perfectly smooth, however slow the computer is.

## Using the user's own Chrome

If a product refuses the bundled browser, or sign-in needs the real Chrome, start a separate Chrome with its own profile:

```bash
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --remote-debugging-port=9222 --user-data-dir="<project>/chrome-profile"
```

The user signs in there, then film with `--cdp http://127.0.0.1:9222`. Any program on the computer can control that Chrome while it is open, so use a fresh profile, never the everyday one, and close it afterwards.

## Alternatives

- **Claude in Chrome**, or Claude's built-in browser, is handy for looking round the product before writing. It isn't smooth enough to film with.
- **Screen Studio, OBS, QuickTime or Loom** can record what these scripts can't: desktop apps, phone screens, a presenter. Give the file to `recording.py`, which turns it into shots with a new voice, zooms and hidden text.
- **Maya 2, ElevenLabs or a person** can replace the voice. See `voice.md`.
- **DaVinci Resolve, CapCut or Descript** can take the finished MP4 for extra editing.
