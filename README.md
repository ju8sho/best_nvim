# Neovim (LazyVim) — Fedora va Ubuntu uchun

> Til: **O'zbekcha** · [English](README.en.md)

Bu repo `~/.config/nvim` ichida yashaydigan shaxsiy LazyVim konfiguratsiyasi. Ikki asosiy maqsad:

1. Tanlangan **tema oilasi** va uning **rejimi** (`system | dark | light`) har bir mashinada saqlanadi.
2. Bir xil sozlamalar **Fedora** va **Ubuntu/Debian**'da ishlaydi; OS farqi faqat paket nomlarida.

---

## 1. Tez boshlash

```bash
git clone git@github.com:ju8sho/best_nvim.git ~/.config/nvim
cd ~/.config/nvim
./scripts/setup.sh --check   # ixtiyoriy: faqat tekshiradi, hech narsa o'zgartirmaydi
./scripts/setup.sh           # paketlar, shrift, state va plaginlar
nvim
```

Agar SSH kaliti bu mashinada sozlanmagan bo'lsa, birinchi buyruqni HTTPS bilan bajaring:

```bash
git clone https://github.com/ju8sho/best_nvim.git ~/.config/nvim
```

Keyingi bo'limlarda har bir qadam nima uchun qilingani tushuntirilgan.

---

## 2. Bu repo nima qiladi?

| Xususiyat | Tushuntirish |
|---|---|
| **Tema tanlovi saqlanadi** | `<leader>uC` bilan tanlagan oilangiz `~/.local/state/nvim/colorscheme` ga yoziladi. Neovim qayta ochilganda shu tema tiklanadi. |
| **`system` rejimi** | Desktop dark/light rejimi o'zgarganda (Noctalia, GNOME va boshqa freedesktop portal'lar) Neovim rangi **jonli** yangilanadi. |
| **`jb` temasi** | RustRover / IntelliJ New UI ko'rinishiga yaqinlashtirilgan: Rust sintaksisi, inlay hint'lar, terminal rangi, tab yopish tugmalari. |
| **IntelliJ uslubidagi joylashuv** | Breadcrumbs kod **ustida** (winbar), tablar kvadrat, chap gutter barqaror, o'ng chegara faqat Rust/Lua'da, statuslineda `jb · system` indikatori bor. |
| **Rust asboblari** | `rustaceanvim` (rust-analyzer), Mason orqali LSP'lar, ixtiyoriy RustOwl (faqat `cargo` bor bo'lsa). |
| **Har mashina mustaqil** | State fayli git'ga kirmaydi — Ubuntu va Fedora bir-birining themesini o'zgartirmaydi. |

> Eslatma: `system` — bu endi to'g'ri rejim nomi. Eski konfiguratsiyalardagi `auto` ham o'qiladi, lekin `system` sifatida qabul qilinadi.

---

## 3. Talablar

| Narsa | Fedora | Ubuntu / Debian | Nega kerak |
|---|---|---|---|
| Neovim ≥ **0.11** | `dnf install neovim` | Skript rasmiy tarballni oladi | LazyVimning minimal versiyasi |
| `git`, `curl`, `unzip`, `tar` | bor | bor | lazy.nvim va plaginlarni yuklash |
| `ripgrep` | `ripgrep` | `ripgrep` | Tezkor matn qidiruv |
| `gcc`, `make`, `python3`, `nodejs`, `npm` | `gcc gcc-c++ make python3 nodejs npm` | `build-essential python3 nodejs npm` | Treesitter parser'lari va Mason LSP'lari |
| `gdbus`, `gsettings` | `glib2` | `libglib2.0-bin` | Tizim dark/light rejimini kuzatish |
| Nerd Font | Skript o'rnatadi | Skript o'rnatadi | Tablardagi `󰅖` yopish ikonkasi |
| `cargo` (ixtiyoriy) | `rustup` | `rustup` | RustOwl faqat shundagina yoqiladi |

Bularning hammasini `scripts/setup.sh` o'zi o'rnatadi — jadval faqat nima uchun kerakligini ko'rsatish uchun.

---

## 4. O'rnatish — bosqichma-bosqich

### 4.1. Papkani tayyorlash

Neovim sozlamalari **aynan** `~/.config/nvim` yo'lida bo'lishi kerak. Agar u yerda eski papka bo'lsa, avval uni saqlab qo'ying (o'chirmang):

```bash
mv ~/.config/nvim ~/.config/nvim.backup.$(date +%F)
```

### 4.2. Reponi klonlash

```bash
git clone git@github.com:ju8sho/best_nvim.git ~/.config/nvim
```

Yoki HTTPS (SSH sozlanmagan bo'lsa):

```bash
git clone https://github.com/ju8sho/best_nvim.git ~/.config/nvim
```

### 4.3. Avval tekshirish (ixtiyoriy, xavfsiz)

```bash
cd ~/.config/nvim
./scripts/setup.sh --check
```

Bu rejim **hech narsa o'zgartirmaydi**: faqat OSni, Neovim versiyasini, shriftni, state faylini va vositalar bor-yo'qligini ko'rsatadi. Agar nimadir yetishmayotgan bo'lsa, oldindan ko'rib olasiz.

### 4.4. To'liq tayyorgarlik

```bash
./scripts/setup.sh
```

Skript navbat bilan quyidagilarni qiladi:

1. **OSni aniqlaydi** — `/etc/os-release` ga qarab Fedora/RHEL'da `dnf`, Ubuntu/Debian'da `apt` ishlatadi. Sozlama fayllari ikkisida bir xil.
2. **Paketlarni o'rnatadi** — yuqoridagi jadvaldagi ro'yxat. `sudo` paroli so'ralishi mumkin; bu normal.
3. **Neovim versiyasini tekshiradi** — agar 0.11 dan eski bo'lsa, rasmiy release'ni `~/.local/lib/nvim-official` ga qo'yadi va `~/.local/bin/nvim` orqali ishlatadi. Tizimdagi eski nvim o'chirilmaydi.
4. **Nerd Font o'rnatadi** — `JetBrainsMono` Nerd Font `~/.local/share/fonts` ga tushadi va `fc-cache` yangilanadi.
5. **State faylini himoya qiladi** — fayl bor bo'lsa **hech narsa yozmaydi**; faqat yo'q bo'lsa `jb\nsystem\n` yaratadi. Ya'ni tanlagan temangiz yo'qolmaydi.
6. **Kerak bo'lsa symlink yaratadi** — repo boshqa joyga klonlangan bo'lsa, `~/.config/nvim` ni shu repo'ga bog'laydi. Agar joy band bo'lsa, xabar beradi va hech narsani almashtirmaydi.
7. **Plaginlarni o'rnatadi** — `nvim --headless -c 'Lazy! sync' -c 'qa!'`.

Oxirida `Tayyor! Neovimni oching: nvim` degan xabar chiqadi.

### 4.5. Terminal shriftini tanlash

Skript shrift **fayllarini** o'rnatadi, lekin terminal qaysi shriftni ishlatishini o'zi hal qiladi. Kitty, Ghostty, Foot yoki boshqa terminal sozlamasida quyidagi nomni tanlang:

```
JetBrainsMono Nerd Font
```

Tekshirish uchun:

```bash
fc-list | grep -i 'JetBrainsMono Nerd Font'
```

Agar shrift tanlanmasa, tablardagi yopish tugmasi `󰅖` o'rniga kvadrat ko'rinadi. Bu tema xatosi emas, faqat shrift muammosi.

### 4.6. Birinchi ishga tushirish

```bash
nvim
```

Ichida quyidagilarni tekshiring:

| Buyruq | Kutiladigan natija |
|---|---|
| `:lua print(vim.version())` | Kamida `0.11.0` bo'lishi tavsiya etiladi |
| `:Lazy` | Plaginlar ro'yxati, xatolarsiz |
| `:lua print(vim.g.colors_name)` | `jb` yoki siz tanlagan tema |
| `<leader>uC` | Tema tanlash oynasi ochiladi |

---

## 5. Tema boshqarish

| Kalit / buyruq | Nima qiladi |
|---|---|
| `<leader>uC` | Tema picker'i. Ustiga kelganingizda ranglar **darhol** ko'rinadi; `Esc` — bekor qilish, `Enter` — tanlab saqlash. |
| `:ThemeSystem` | Tema oilasini tizim rejimiga bog'laydi (Noctalia/GNOME bilan sinxron). |
| `:ThemeDark` | Dark rejimni qulflash — tizim o'zgarsa ham o'zgarmaydi. |
| `:ThemeLight` | Light rejimni qulflash. |
| `:colorscheme catppuccin-mocha` | Aniq variant tanlash va uni saqlash. |

### 5.1. State fayli

Fayl: `~/.local/state/nvim/colorscheme` (agar `$XDG_STATE_HOME` berilgan bo'lsa, `$XDG_STATE_HOME/nvim/colorscheme`).

Misol:

```
jb
system
```

| Qator | Ma'nosi |
|---|---|
| 1 | Tema oilasi: `jb`, `catppuccin`, `tokyonight`, `kanagawa`, `nightfox`, `rose-pine`, `gruvbox`, `vscode` |
| 2 | Rejim: `system`, `dark` yoki `light` |
| 3 | Aniq variant — faqat qo'lda tanlanganda yoziladi (masalan `catppuccin-mocha`) |

Eski bitta qatorli fayllar ham o'qiladi: `auto` → `system` deb tushuniladi.

Bu fayl **git'da yo'q**: klonlash state'ni o'chirmaydi, setup skript esa bor faylga tegmaydi.

### 5.2. `system` rejimi qanday ishlaydi

1. Neovim ishga tushganda `gdbus monitor` orqali freedesktop portalga ulanadi.
2. Noctalia yoki GNOME tema o'zgartirganda portal signal yuboradi:
   - `uint32 1` = **dark**
   - `uint32 2` = **light**
3. Signal kelganda Neovim 100 ms ichida ranglarni qayta qo'llaydi.
4. Agar `gdbus monitor` ishlamasa, har 5 sekundda portal so'raladi (poll fallback).
5. Hech qanday ma'lumot bo'lmasa, **dark** deb qabul qilinadi.

---

## 6. Yangilash

```bash
cd ~/.config/nvim
git pull
nvim --headless -c 'Lazy! update' -c 'qa!'
```

`lazy-lock.json` repositoriyada saqlanadi — plagin versiyalari mashinalar o'rtasida mos qoladi.

---

## 7. Muammo bo'lsa

### Tema tizimga ergashmayapti

```bash
gdbus call --session \
  --dest org.freedesktop.portal.Desktop \
  --object-path /org/freedesktop/portal/desktop \
  --method org.freedesktop.portal.Settings.Read \
  org.freedesktop.appearance color-scheme
```

Natija `uint32 1` yoki `uint32 2` bo'lishi kerak. Agar buyruq topilmasa, `glib2` / `libglib2.0-bin` o'rnatilganligini tekshiring yoki `./scripts/setup.sh` ni qayta ishga tushuring.

### Ikonalar kvadrat ko'rinishida

Nerd Font o'rnatilmagan yoki terminal uni ishlatmayapti. 4.5-bo'limga qarang.

### RustOwl yuklanmayapti

`cargo` yo'q bo'lsa, plagin **ataylab o'chiriladi** — bu xato emas. Rust kerak bo'lsa [rustup.rs](https://rustup.rs/) o'rnating va Neovimni qayta oching.

### Neovim eski

`nvim --version` kamida `0.11.0` bo'lishi kerak. `./scripts/setup.sh` rasmiy versiyani o'zi qo'yadi.

### Push qilishda `Permission denied (publickey)`

Ikki sabab bo'lishi mumkin:

1. **Kalit parol bilan himoyalangan va agent ishlamayapti.** O'z terminalingizda:
   ```bash
   mkdir -p ~/.ssh/agent
   eval "$(ssh-agent -a ~/.ssh/agent/sock -s)"
   ssh-add ~/.ssh/id_ed25519      # parol shu yerda so'raladi
   ssh -T git@github.com
   ```
   `Hi ju8sho! You've successfully authenticated, but GitHub does not provide shell access.` — bu **muvaffaqiyat**, xato emas. Keyin:
   ```bash
   SSH_AUTH_SOCK=$HOME/.ssh/agent/sock git -C ~/.config/nvim push
   ```
2. **Public kalit GitHub'ga qo'shilmagan.** `cat ~/.ssh/id_ed25519.pub` natijasini *Settings → SSH and GPG keys → New SSH key* ga joylashtiring.

**GPG kalit push uchun kerak emas.** GitHub'dagi bo'lim "SSH and GPG keys" deb ataladi, lekin GPG faqat commit'larga imzo qo'yish uchun; oddiy `git push` faqat SSH kalitdan foydalanadi.

---

## 8. Fayl tuzilishi

```
~/.config/nvim/
├── init.lua                  # Kirish nuqtasi: theme.setup() + lazy.nvim
├── lazyvim.json              # Qaysi LazyVim extra'lari yoqilgani (Rust, DAP, JSON, ...)
├── lazy-lock.json            # Plagin versiyalari (qulflash)
├── lua/
│   ├── config/
│   │   ├── theme.lua         # Tema state'i, system kuzatuv, picker, jb ranglari
│   │   ├── keymaps.lua       # <leader>uC va tema buyruqlari
│   │   ├── winbar.lua        # Yuqori breadcrumbs (navic)
│   │   ├── autocmds.lua      # Fayl turi bo'yicha o'ng chegara
│   │   ├── lazy.lua          # lazy.nvim bootstrap
│   │   ├── options.lua       # Neovim sozlamalari
│   │   └── terminal.lua      # Terminal oynasi va ranglar
│   └── plugins/
│       ├── colorscheme.lua   # Tema plaginlari
│       ├── ui.lua            # Bufferline: tab yopish tugmalari
│       ├── rust.lua          # rustaceanvim / rust-analyzer
│       └── rustowl.lua       # Ixtiyoriy RustOwl (cargo bo'lsa)
├── after/ftplugin/rust.lua   # Rust fayllari uchun qo'shimcha sozlamalar
└── scripts/setup.sh          # Fedora/Ubuntu avtomatik tayyorgarlik
```

---

## 9. Maxfiylik

- Repo'da **token, parol yoki shaxsiy kalit yo'q**.
- State fayli (tema tanlovi) git'da saqlanmaydi.
- `.agent/` papkasi `.gitignore` da — mahalliy agent xotirasi GitHub'ga chiqmaydi.
- Skript faqat rasmiy manbalardan (GitHub releases, distro repository'lari) paket/shrift oladi.
- SSH parolingizni hech qayerga, jumladan bu README'ga yozmang.

---

**Xulosa:** klonlang → `./scripts/setup.sh` → terminalda Nerd Font tanlang → `nvim`. Tema endi har ikki OS'da saqlanadi va `system` rejimida desktop bilan birga o'zgaradi.
