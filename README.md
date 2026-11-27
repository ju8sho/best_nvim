# Neovim (LazyVim) — Fedora & Ubuntu

Rust ish oqimiga moslashtirilgan LazyVim konfiguratsiyasi. Asosiy xususiyatlar:

- Tema oilasi va rejimi **saqlanadi** (`~/.local/state/nvim/colorscheme`).
- `system` rejimida desktop/portal dark ↔ light o'zgarishi Neovimga **jonli** yetib keladi
  (Noctalia, GNOME va boshqa freedesktop portal foydalanuvchilari).
- `jb` temasi RustRover / IntelliJ New UI ko'rinishiga yaqinlashtirilgan:
  Rust sintaksisi, inlay hint'lar, terminal rangi, tab yopish tugmalari.
- Yangi mashinada state fayli bo'lmasa — `jb / system` ishlatiladi.

## Talablar

| Narsa | Fedora | Ubuntu / Debian | Nega |
| --- | --- | --- | --- |
| Neovim ≥ 0.11 | `dnf install neovim` | skript rasmiy tarballni oladi | LazyVim talabi |
| `git`, `curl`, `unzip`, `tar` | bor | bor | lazy.nvim / plaginlar |
| `ripgrep` | `ripgrep` | `ripgrep` | tezkor qidiruv |
| `gcc`, `make`, `python3`, `nodejs`, `npm` | `gcc gcc-c++ make python3 nodejs npm` | `build-essential python3 nodejs npm` | treesitter, Mason LSP |
| `gdbus`, `gsettings` | `glib2` | `libglib2.0-bin` | system dark/light kuzatuv |
| Nerd Font | skript o'rnatadi | skript o'rnatadi | tablardagi `󰅖` ikonkasi |
| `cargo` (ixtiyoriy) | rustup | rustup | RustOwl shundagina yoqiladi |

## O'rnatish

### 1. Reponi klonlash

```bash
# Fedorda ham, Ubuntuda ham bir xil yo'l — sozlamalar yo'qolmaydi
git clone https://github.com/ju8sho/best_nvim.git ~/.config/nvim
```

> Agar `~/.config/nvim` allaqachon mavjud bo'lsa, avval uning nusxasini saqlab qo'ying
> (masalan `mv ~/.config/nvim ~/.config/nvim.backup`), keyin klonlang.

### 2. Avtomatik tayyorgarlik

```bash
cd ~/.config/nvim
./scripts/setup.sh
```

Skript qiladi:

1. OSni aniqlaydi (`/etc/os-release`) va `dnf` yoki `apt` bilan kerakli paketlarni qo'yadi;
2. Neovim eski bo'lsa, rasmiy release'ni `~/.local` ga o'rnatadi (tizimnichisini buzmaydi);
3. JetBrainsMono Nerd Font o'rnatadi va `fc-cache` yangilaydi;
4. State fayli **bor bo'lsa tegmaydi**, yo'q bo'lsa `jb\nsystem\n` yozadi;
5. Repo boshqa joyda bo'lsa `~/.config/nvim` ga symlink yaratadi;
6. `nvim --headless 'Lazy! sync'` bilan barcha plaginlarni o'rnatadi.

Faqat muhitni tekshirish uchun (hech narsa o'zgartirmaydi):

```bash
./scripts/setup.sh --check
```

### 3. Terminal shrifti

Terminalda `JetBrainsMono Nerd Font` tanlangan bo'lishi shart — aks holda tab yopish
ikonkasi `󰅖` kvadrat ko'rinishida chiqadi. Kitty/Ghostty/Foot sozlamasida font nomini
shunga o'zgartiring.

## Tema boshqarish

| Buyruq / kalit | Ta'siri |
| --- | --- |
| `<leader>uC` | Tema picker'i; ustiga kelganingizda ranglar darhol ko'rinadi, `Esc` — bekor, `Enter` — saqlash |
| `:ThemeSystem` | Oilani tizim dark/light rejimiga bog'laydi (Noctalia bilan sinxron) |
| `:ThemeDark` / `:ThemeLight` | Rejimni qo'lda qulflash (tizim o'zgarsa ham o'zgarmaydi) |
| `:colorscheme catppuccin-mocha` | Aniq variant tanlash va uni saqlash |

### State fayli

`~/.local/state/nvim/colorscheme` (yoki `$XDG_STATE_HOME/nvim/colorscheme`):

```
jb
system
```

1-qator — tema oilasi, 2-qator — `system | dark | light`, 3-qator — aniq variant
(faqat qo'lda rejimda). Eski bitta qatorli fayllar ham o'qiladi: `auto` → `system`.

Bu fayl **git'da saqlanmaydi** — har mashina o'z tanlovini mustaqil saqlaydi.

## Yangilash

```bash
cd ~/.config/nvim
git pull
nvim --headless -c 'Lazy! update' -c 'qa!'
```

## Muammo bo'lsa

- **Tema o'zgarmayapti**: `gdbus call --session --dest org.freedesktop.portal.Desktop \
  --object-path /org/freedesktop/portal/desktop --method \
  org.freedesktop.portal.Settings.Read org.freedesktop.appearance color-scheme`
  natijasi `uint32 1` (dark) yoki `uint32 2` (light) bo'lishi kerak.
- **Ikonkalar kvadrat**: Nerd Font o'rnatilmagan yoki terminal uni ishlatmayapti.
- **RustOwl yuklanmayapti**: `cargo` yo'q — plagin avtomatik o'chadi; `rustup` o'rnating.
- **Neovim ochilmayapti**: `nvim --version` kamida `0.11.0` bo'lishi kerak; skript buni tuzatadi.
