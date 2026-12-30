#!/usr/bin/env bash
# setup.sh <project-folder>: installs everything the skill needs: missing programs and the Python side once, Remotion per project.
set -euo pipefail
P="${1:?usage: setup.sh <project-folder>}"; HERE="$(cd "$(dirname "$0")/.." && pwd)"
HOME_DIR="${DEMO_VIDEO_HOME:-$HOME/.showreeler}"; V="$HOME_DIR/venv"
BIN="$HOME_DIR/bin"; mkdir -p "$P" "$BIN"; export PATH="$BIN:$PATH"
have() { command -v "$1" >/dev/null 2>&1; }
need() { have "$1" || { echo "MISSING: $1. This is needed first; install it with your system's package manager."; exit 1; }; }
need curl; need tar
# Japanese voices need pyopenjtalk, which PyPI ships only as source, so building it needs a C++ compiler.
# Macs with the Xcode command line tools have one; many Linux desktops (Fedora Workstation, Ubuntu desktop) don't.
{ have c++ || have g++ || have clang++; } && have make || { echo "MISSING: a C++ compiler and make, needed to build Japanese voice support. Fedora: sudo dnf install gcc-c++ make   Debian or Ubuntu: sudo apt install build-essential. Then run setup again."; exit 1; }
# Anything missing goes in $HOME_DIR as a private copy: no admin password, and nothing on the computer is replaced.
if ! have uv; then
  echo "Installing uv"; curl -LsSf https://astral.sh/uv/install.sh -o "$HOME_DIR/uv-install.sh"
  UV_INSTALL_DIR="$BIN" UV_NO_MODIFY_PATH=1 sh "$HOME_DIR/uv-install.sh" >/dev/null 2>&1; rm "$HOME_DIR/uv-install.sh"; have uv || { echo "uv did not install. See https://docs.astral.sh/uv/"; exit 1; }
fi
if ! have npm || ! have node || [ "$(node -p 'process.versions.node.split(".")[0]')" -lt 18 ]; then
  case "$(uname -s)-$(uname -m)" in Darwin-arm64) A=darwin-arm64;; Darwin-x86_64) A=darwin-x64;; Linux-aarch64|Linux-arm64) A=linux-arm64;; Linux-x86_64) A=linux-x64;; *) echo "Install Node.js 18 or newer from https://nodejs.org, then run setup again"; exit 1;; esac
  U=https://nodejs.org/dist/latest-v22.x; T="$HOME_DIR/node-download"; mkdir -p "$T"
  L="$(curl -fsSL "$U/SHASUMS256.txt" | grep " node-v.*-$A.tar.gz$")"; F="${L##* }"; echo "Installing Node.js ($F)"; curl -fsSL "$U/$F" -o "$T/$F"
  if have sha256sum; then S="$(sha256sum "$T/$F")"; else S="$(shasum -a 256 "$T/$F")"; fi
  [ "${S%% *}" = "${L%% *}" ] || { echo "The Node.js download is damaged (its checksum is wrong). Run setup again."; exit 1; }
  mkdir -p "$HOME_DIR/node"; tar -xzf "$T/$F" -C "$HOME_DIR/node" --strip-components 1; rm "$T/$F"; rmdir "$T"
  for t in node npm npx; do ln -sf "$HOME_DIR/node/bin/$t" "$BIN/$t"; done
fi
if [ ! -x "$V/bin/python" ]; then uv venv --seed --python 3.12 "$V"; fi
# torch is pinned because newer releases broke a Kokoro dependency when this was first built
# UV_TORCH_BACKEND=auto: on Linux with no NVIDIA card, the CPU build of torch instead of 15 CUDA and Triton packages.
# The variable, not --torch-backend, so an older uv that doesn't know it carries on as before.
UV_TORCH_BACKEND=auto uv pip install --python "$V/bin/python" -q -r "$HERE/scripts/requirements.txt"
# Japanese needs a dictionary: use the small one that is already installed instead of a 500 MB download.
"$V/bin/python" -c "import os, unidic, unidic_lite; os.path.lexists(unidic.DICDIR) or os.symlink(unidic_lite.DICDIR, unidic.DICDIR)"
# filming encodes with libx264, which some Linux ffmpeg builds leave out (Fedora's ffmpeg-free); those get the private copy too.
# grep > /dev/null, not grep -q: with pipefail, -q can stop reading early and fail the pipe even when libx264 is there.
if ! have ffmpeg || ! have ffprobe || ! ffmpeg -hide_banner -encoders 2>/dev/null | grep libx264 >/dev/null; then
  echo "Installing ffmpeg"; uv pip install --python "$V/bin/python" -q static-ffmpeg==3.0
  "$V/bin/python" - "$BIN" <<'X' || { echo "ffmpeg did not install. Install it with your system's package manager, then run setup again"; exit 1; }
import os, sys
from static_ffmpeg import run
for name, path in zip(('ffmpeg', 'ffprobe'), run.get_or_fetch_platform_executables_else_raise()):
    link = os.path.join(sys.argv[1], name)
    if os.path.lexists(link): os.remove(link)
    os.symlink(path, link)
X
fi
"$V/bin/python" -m playwright install chromium
"$V/bin/python" -c "from playwright.sync_api import sync_playwright as s
with s() as p: p.chromium.launch().close()" || { echo "Chromium can't start. On Debian or Ubuntu run: sudo $V/bin/python -m playwright install-deps chromium. On other Linux systems, install the libraries Chromium needs with your package manager, then run setup again"; exit 1; }
if [ ! -d "$P/remotion/src" ]; then cp -R "$HERE/assets/remotion" "$P/remotion"
elif ! grep -q useShape "$P/remotion/src/ui.tsx"; then   # made by an older version: keep that copy beside the new one
  mv "$P/remotion/src" "$P/remotion/src-old"; cp -R "$HERE/assets/remotion/src" "$P/remotion/src"; echo "Updated remotion/src. The old one is remotion/src-old, in case it had changes of yours."
fi
(cd "$P/remotion" && npm install --no-audit --no-fund --loglevel=error)
# sign-in state, raw footage and media never belong in a repository
[ -f "$P/.gitignore" ] || printf '%s\n' '*' > "$P/.gitignore"
echo "READY. Python: $V/bin/python   Project: $P"
