# mdterm

mdterm is a Rust terminal Markdown viewer. This guide covers Ubuntu 24.04 and 26.04.1 LTS with Ghostty, and macOS with Rex. The pinned revision was tested in Rex on 2026-11-11.

## Install the tested revision

mdterm needs Rust and Cargo 1.85 or newer. Install them with `rustup`, the Rust project's [recommended method](https://www.rust-lang.org/tools/install), on both macOS and Linux.

First install the build prerequisites.

macOS:

```sh
xcode-select --install   # skip if the command line tools are already installed
```

Ubuntu 24.04 and 26.04.1:

```sh
sudo apt install git curl build-essential
```

Then, on either system, run the `rustup` installer and load Cargo into the current shell:

```sh
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
. "$HOME/.cargo/env"
```

The installer adds `~/.cargo/bin` to your `PATH` for new shells. If you already have `rustup`, run `rustup update stable` instead. If you installed Rust through Homebrew or apt, remove it or keep using it, but don't mix it with `rustup`.

Then clone and build the tested upstream revision:

```sh
git clone https://github.com/bahdotsh/mdterm.git ~/github/mdterm
git -C ~/github/mdterm checkout 5560db756e60
cargo install --path ~/github/mdterm
```

Cargo installs the `mdterm` executable under `~/.cargo/bin` by default. To try another upstream revision, check it out and rebuild with `cargo install --path ~/github/mdterm --force`.

## Usage

Open a Markdown file with:

```sh
mdterm "/path/to/note.md"
```

mdterm watches the open file and reloads it after changes are saved. Use `j`/`k` or the arrow keys to scroll, `o` to open the table of contents, and `/` to search.

### Ghostty

No setup is needed. mdterm detects Ghostty and uses Kitty graphics automatically.

### Rex (macOS)

Rex can display Kitty graphics, but mdterm does not identify Rex automatically. In Rex, automatic image mode falls back to Unicode half-blocks, which makes photos look blocky. Force Kitty graphics only in Rex by adding this to `~/.zshrc`:

```zsh
if [[ -n "${REX_SESSION:-}" ]]; then
  export MDTERM_IMAGE_PROTOCOL=kitty
fi
```

Reload the shell with `source ~/.zshrc` or open a new Rex shell. To force the protocol for one launch only:

```sh
MDTERM_IMAGE_PROTOCOL=kitty mdterm "/path/to/note.md"
```

## Mermaid and image limitations

- Mermaid flowcharts render as terminal box-drawing characters. They do not use Kitty graphics, and mdterm has no diagram zoom or pan controls.
- Inline photos render through Kitty graphics in Ghostty, and in Rex when the override is active. For native-size inspection, use `xdg-open "/path/to/image.png"` on Ubuntu. On macOS, use `open -a Preview "/path/to/image.png"` and choose View > Actual Size.
- Leave automatic image protocol detection enabled outside Rex unless the terminal is known to support Kitty graphics.

These behaviors were checked in Rex with an actual photo and a Mermaid flowchart on 2026-11-11. mdterm was also checked in Ghostty on Ubuntu 24.04 on 2026-12-10 and displayed well; Mermaid was not checked separately there. It was also checked in Ghostty on Ubuntu 26.04.1 on 2026-12-12 and worked.
