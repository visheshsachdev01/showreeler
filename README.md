<p align="center"><img src="docs/banner.png" alt="Showreeler: product demo videos, made by Claude" width="800"></p>

**Showreeler is a free skill that lets Claude make a finished demo video of your product.** You say who it's for. Claude writes the script, records the voiceover, films your product in a real browser, edits it, then watches and listens to the result to check it. No video editor, and your footage stays on your computer.

<p align="center"><a href="https://github.com/visheshsachdev01/showreeler/raw/main/docs/sample.mp4"><img src="docs/sample.gif" alt="Part of the sample video" width="720"></a><br>
<a href="https://github.com/visheshsachdev01/showreeler/raw/main/docs/sample.mp4"><b>Download the sample with sound (MP4, 50 seconds, 1.7 MB)</b></a>. Claude made it with this skill. The product in it, Tidewell, is made up.</p>

## What it makes

| From | You get |
|---|---|
| Any product that opens in a browser | A narrated 1080p video with smooth zooms, title cards, your colours and logo, and subtitles |
| A rough screen recording | The same, with a new script and voice, zooms, and private text covered |
| Slides, a PDF or a Word document | A narrated video |

From the same project it can also make:

- vertical and square versions for social media
- other languages: English, Spanish, French, Italian, Portuguese, Hindi, Japanese and Mandarin
- a step-by-step guide with pictures, in Word, PDF, Markdown and HTML
- a walkthrough people click through themselves, as one file that works offline

It looks for emails, phone and card numbers, keys and likely names before filming and offers to hide them, then reads the finished video to check. It can miss things, so watch the video yourself before sharing it.

## Set it up

You need:

- a Mac or Linux computer. It was built on a Mac with Apple silicon and has also been run end to end on Fedora 45 (x86_64). Other Linux systems should work but haven't been tried. On Windows, use WSL, also untried.
- on Linux, a C++ compiler and `make` (`sudo dnf install gcc-c++ make` on Fedora, `sudo apt install build-essential` on Debian and Ubuntu); setup checks and says so
- [Claude Code](https://code.claude.com/docs), in the terminal or the Claude desktop app, with a paid Claude plan or API account
- about 5 GB of free space and an internet connection for the first run

### 1. Install the skill

In Claude Code, type these two lines, one at a time:

```
/plugin marketplace add visheshsachdev01/showreeler
/plugin install showreeler@showreeler
```

Then start a new session.

<details><summary>Or copy the folder yourself</summary>

```bash
git clone https://github.com/visheshsachdev01/showreeler.git
mkdir -p ~/.claude/skills
cp -R showreeler/skills/showreeler ~/.claude/skills/
```

</details>

### 2. Ask for a video

Open Claude Code in an empty folder, not inside your code repository, and say what you want:

> Use showreeler to make a 1-minute demo of our app at app.example.com for new customers. They should book a trial at the end. Use the demo workspace.

The first time, Claude asks before it installs the free tools it needs, including ffmpeg and Node.js if you don't have them. Most go in `~/.showreeler` as private copies, and no admin password is needed on a Mac. The browser, voice and listening models are large, so the first run takes a while.

### 3. Do your part

1. **Read the script** and correct it. Changes are cheapest now.
2. **Pick a voice** from the samples, and say if it gets your product's name wrong.
3. **Sign in** in the window that opens, if your product needs it. Claude never sees your password.
4. **Watch and listen** to the whole video once before you share it.

More in the [guide](skills/showreeler/references/guide.md). If something goes wrong, see [troubleshooting](skills/showreeler/references/troubleshooting.md).

### Other things to ask

- "Polish this screen recording: better voice, zooms, and hide the customer names."
- "Turn this slide deck into a narrated video."
- "Make a vertical version with subtitles."
- "Make this video in Spanish."
- "Write a step-by-step guide from this demo."

### Remove it

```
/plugin uninstall showreeler@showreeler
```

Then delete `~/.showreeler` and your video project folders. [Setup notes](skills/showreeler/references/tools.md) list the shared download folders too.

## What it won't do

- **Press risky buttons.** Filming refuses buttons such as Send, Approve, Delete and Save unless you agree to that exact one. It judges by the button's words, so use a demo workspace where you can.
- **Film desktop or phone apps.** Record those yourself and give Claude the recording.
- **Avatars, cloned voices, hosting or viewer statistics.**

## Privacy

The voice, filming and editing run on your computer. Claude itself is an online service: the text and screens it reads while working are part of your Claude conversation. Nothing is published or sent unless you ask.

## How it works

Everything about a video lives in one file, `demo.json`: the words, the steps on screen, the brand and what to hide. Scripts turn it into sound, film and a finished video, so changing one sentence doesn't mean starting again.

| Job | Tool |
|---|---|
| Filming | Playwright and Chromium |
| Voice, and listening back | Kokoro, faster-whisper |
| Editing | Remotion, ffmpeg |
| Finding private text | RapidOCR, spaCy |

## Licence

Showreeler is under the [MIT licence](LICENSE). The tools it downloads have their own terms. The one to check is **Remotion**: free for individuals and small companies, but [larger companies need a paid licence](https://www.remotion.dev/license). See [THIRD_PARTY.md](THIRD_PARTY.md).

Showreeler is an independent project, not made or endorsed by Anthropic.
