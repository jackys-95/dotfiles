# Neovim

This directory holds the portable Neovim config:

- `init.lua` - editor options and plugin list
- `lua/notes.lua` - Markdown keymaps and Obsidian setup
- `lua/whitespace.lua` - highlights trailing whitespace
- `nvim-pack-lock.json` - exact commit of every plugin, written by `vim.pack`

This repo is a recipe, not a backup. Neovim itself and the plugin code are
downloaded again on a new machine; the lockfile makes the plugin versions match.

## Setup on a new machine

1. Install the tools Neovim depends on.

   **macOS**

   ```sh
   brew install neovim ripgrep
   brew install --cask font-meslo-lg-nerd-font
   ```

   Then select **MesloLGS Nerd Font Mono** as the font in your terminal
   (needed for file icons in oil and telescope).

   Optional:

   ```sh
   brew install fd                    # silences a telescope health warning
   brew install pngpaste imagemagick  # for :Obsidian paste_img
   ```

   **Ubuntu 24.04 and 26.04.1 LTS with Ghostty**

   Don't use `apt install neovim`: Ubuntu 24.04 ships 0.9.5 and 26.04.1 ships 0.11.6, both too old for this config. The Neovim project has no apt repository of its own, and does not maintain the `neovim-ppa` PPAs ([INSTALL.md](https://github.com/neovim/neovim/blob/master/INSTALL.md)). When checked on 2026-12-10, the stable PPA had no 24.04 build and the unstable PPA had daily development builds. Use the upstream release instead (x86_64). These steps were checked on 26.04.1 on 2026-12-12:

   ```sh
   sudo apt install git curl build-essential ripgrep
   mkdir -p ~/.local/opt ~/.local/bin
   curl -L https://github.com/neovim/neovim/releases/download/v0.12.6/nvim-linux-x86_64.tar.gz |
     tar -xz -C ~/.local/opt
   mv ~/.local/opt/nvim-linux-x86_64 ~/.local/opt/nvim-v0.12.6
   ln -sfn ~/.local/opt/nvim-v0.12.6/bin/nvim ~/.local/bin/nvim
   ```

   No font setup is needed: Ghostty has Nerd Font icons built in.

   Optional:

   ```sh
   sudo apt install fd-find       # silences a telescope health warning
   sudo apt install wl-clipboard  # for :Obsidian paste_img (Wayland; xclip on X11)
   sudo apt install ffmpeg        # lets md-render convert non-PNG images
   ```

2. Clone this repo and symlink the portable files into place:

   ```sh
   git clone git@github.com:jackys-95/dotfiles.git ~/github/dotfiles
   R=~/github/dotfiles/nvim
   mkdir -p ~/.config/nvim/lua
   for f in init.lua nvim-pack-lock.json lua/notes.lua lua/whitespace.lua; do
     ln -sfn "$R/$f" ~/.config/nvim/$f
   done
   ```

   The links keep `~/.config/nvim` pointing at the repo, so edits there are edits to
   the repo. `local.lua` is not linked; create it by hand (see below).

3. Start `nvim`. `vim.pack` asks to confirm the main plugin list, then installs
   the plugins at the commits recorded in the lockfile. `md-render.nvim` is
   added separately with confirmation disabled for that plugin only.

4. Run `:checkhealth` to confirm everything is found.

## Machine-specific settings (private)

Anything private or machine-specific lives in `~/.config/nvim/local.lua`, which is **not** part of this repo (it is listed in `.gitignore` and is not one of the symlinked files).

Currently it holds the Obsidian vault paths. Create the file by hand on each machine. For one vault:

```lua
-- ~/.config/nvim/local.lua
return {
  vault = "~/path/to/your/vault",
}
```

For several vaults, use `vaults` instead. If both are set, `vault` is ignored. `name` defaults to `notes`, so give each vault its own:

```lua
-- ~/.config/nvim/local.lua
return {
  vaults = {
    { name = "personal", path = "~/path/to/personal/vault" },
    { name = "work", path = "~/path/to/work/vault" },
  },
}
```

Then restart nvim. The Obsidian plugin is only configured when this file exists and at least one vault folder in it exists; folders that don't exist are skipped. Otherwise the plugin installs but stays unconfigured, and the `<leader>o` keys are not defined. Check with `:checkhealth obsidian`.

## Keeping the repo in sync

The portable files in `~/.config/nvim` are symlinks into this repo, so editing them
edits the repo directly. After changes, including the lockfile rewritten by
`vim.pack.update()`, review and commit in the repo:

```sh
cd ~/github/dotfiles && git status nvim
```

If you add a new portable file to the config, link it the same way and add it to
the list in the setup step.

## Plugins

| Plugin | Purpose |
|---|---|
| telescope.nvim (+ plenary.nvim) | fuzzy finder |
| oil.nvim | edit the filesystem like a buffer |
| obsidian.nvim | work with an Obsidian vault |
| md-render.nvim | render Markdown inside Neovim |
| tokyonight.nvim | colorscheme |
| nvim-web-devicons | file icons |

Key bindings (leader is space): `<leader>ff` find files, `<leader>fg` search
text, `<leader>fb` buffers, `<leader>fh` help, `-` open oil, `<leader>mp` Markdown
preview, `<leader>ms` source and preview split, and `<leader>o` followed by
`n`/`s`/`q`/`b`/`t` for Obsidian new/search/quick-switch/backlinks/today.

## Markdown preview limitations

`md-render.nvim` requires Neovim 0.12 or newer. It renders Markdown text in
Neovim. Inline images use Kitty graphics; Mermaid diagrams rendered as images
depend on the same image output path.

### Rex limitation (macOS, checked 2026-11-11)

In Rex, a shell can display the Kitty checkerboard test image, but Neovim cannot:

- Sending the same Kitty commands through `nvim_ui_send()` in a clean Neovim
  session produced no visible image.
- Opening `/dev/tty` from Neovim failed with `E5108: Device not configured`.
- `md-render.nvim` does not detect `TERM_PROGRAM=rex`; forcing its detector did
  not make the image appear.

Markdown text preview works in Rex; inline images and Mermaid image output do not.
This appears to be a Rex/Neovim UI integration limitation to investigate with the
Rex, Neovim, and md-render.nvim maintainers. No workaround has been verified.
