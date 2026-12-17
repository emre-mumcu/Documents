# yt-dlp

[yt-dlp](https://github.com/yt-dlp/yt-dlp) is a feature-rich command-line audio/video downloader with support for thousands of sites. The project is a fork of youtube-dl based on the now inactive youtube-dlc.

## Installation

### Linux / macOS: Precompiled Binary (Recommended)

The standalone binary avoids dependency issues and is the most up-to-date. Install it into a folder in your `PATH`:

```bash
# For all users
sudo curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o /usr/local/bin/yt-dlp
sudo chmod a+rx /usr/local/bin/yt-dlp

# Only for the current user (~/.local/bin must be in PATH, see below)
mkdir -p ~/.local/bin
curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o ~/.local/bin/yt-dlp
chmod a+rx ~/.local/bin/yt-dlp

yt-dlp --version
```

`wget -O <target> <url>` or `aria2c <url> --dir ~/.local/bin -o yt-dlp` can be used instead of `curl`.

Update a binary installation:

```bash
yt-dlp -U
sudo yt-dlp -U     # if installed in /usr/local/bin
```

### Python pip

```bash
python3 -m pip install -U "yt-dlp[default]"
```

> On Ubuntu 23.04+ installing with `pip` into the system Python is blocked (PEP 668). Use `pipx install yt-dlp` or the binary instead.

### Package Managers

```bash
# Homebrew (macOS / Linux)
brew install yt-dlp
brew upgrade yt-dlp

# Snap
sudo snap install --edge yt-dlp
sudo snap refresh --edge yt-dlp
```

```powershell
# Windows
winget install yt-dlp.yt-dlp
winget upgrade yt-dlp.yt-dlp
```

Package manager versions may lag behind the latest release; sites change frequently, so keep yt-dlp up to date.

### FFmpeg

FFmpeg is required for merging video and audio and for converting audio:

```bash
sudo apt install ffmpeg      # Ubuntu / Debian
brew install ffmpeg          # macOS
winget install Gyan.FFmpeg   # Windows
```

## How to Use

```bash
# MP4, best video and best audio quality
yt-dlp -f "bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]" -o "%(title)s.%(ext)s" <video_url>

# MP4, max. 1080p
yt-dlp -f "bestvideo[ext=mp4][height<=1080]+bestaudio[ext=m4a]/best[ext=mp4][height<=1080]" -o "%(title)s.%(ext)s" <video_url>

# MP4, max. 720p
yt-dlp -f "bestvideo[ext=mp4][height<=720]+bestaudio[ext=m4a]/best[ext=mp4][height<=720]" -o "%(title)s.%(ext)s" <video_url>

# Best audio as MP3
yt-dlp -f "bestaudio" --extract-audio --audio-format mp3 -o "%(title)s.%(ext)s" <video_url>

# List available formats
yt-dlp -F <video_url>
```

**Explanation of the command**

* `-f`: specifies the format.
    * `bestvideo[ext=mp4]+bestaudio[ext=m4a]`: downloads the best MP4 video and the best M4A audio, then merges them (requires FFmpeg).
    * `/best[ext=mp4]`: falls back to the best single MP4 file if separate streams aren't available.
* `-o "%(title)s.%(ext)s"`: output file name = video title + extension.
* `<video_url>`: the URL of the video.

## Download Scripts

Ready-made scripts in this repository:

| Script | Result |
|---|---|
| [yt-mp3](../Files/yt-dlp/yt-mp3) | Best audio as MP3 |
| [yt-720](../Files/yt-dlp/yt-720) | MP4, max. 720p |
| [yt-1080](../Files/yt-dlp/yt-1080) | MP4, max. 1080p |
| [yt-best](../Files/yt-dlp/yt-best) | MP4, best quality |

Each script takes the video URL as its argument and needs the execute permission:

```bash
chmod +x yt-best
./yt-best "https://www.youtube.com/watch?v=..."
```

### Add the Scripts to PATH

To run the scripts from any directory, move them to a folder in your `PATH`:

```bash
# For all users
sudo mv yt-best /usr/local/bin/

# Or only for the current user: ~/.local/bin (or e.g. ~/Scripts)
mkdir -p ~/.local/bin
mv yt-* ~/.local/bin/
chmod +x ~/.local/bin/yt-*
```

If the folder is not yet in `PATH`, add it to your shell configuration. Check your shell with `echo $SHELL`:

```bash
# zsh (macOS default): ~/.zshrc     bash: ~/.bashrc (macOS: ~/.bash_profile)
export PATH="$HOME/.local/bin:$PATH"
```

Apply the change:

```bash
source ~/.zshrc     # or: source ~/.bashrc
```

> On Ubuntu, `~/.local/bin` is added to `PATH` automatically by `~/.profile` if the folder exists at login.

## References

* <https://github.com/yt-dlp/yt-dlp>
* <https://github.com/yt-dlp/yt-dlp/wiki/Installation>
