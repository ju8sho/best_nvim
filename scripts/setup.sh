#!/usr/bin/env bash
# Neovim sozlamalarini Fedora va Ubuntu/Debian'da tayyorlash.
#
# Ishlatish:
#   ./scripts/setup.sh          # hamma narsani o'rnatadi
#   ./scripts/setup.sh --check  # faqat tekshiradi, hech narsa o'zgartirmaydi
#
# Muhim: bu skript faqat tizimga paket qo'yadi va state faylini yozadi.
# Sizning tanlagan temangiz (state fayli) bor bo'lsa, u hech qachon o'zgartirilmaydi.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}"
STATE_FILE="$STATE_DIR/nvim/colorscheme"
FONT_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/JetBrainsMono-Nerd-Font"
NVIM_MIN="0.11.0"
FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.gz"

CHECK_ONLY=0

log()  { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Foydalanish: scripts/setup.sh [--check] [--help]

  --check   Faqat muhitni tekshiradi; hech narsa o'rnatmaydi.
  --help    Bu yordamni ko'rsatadi.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --check) CHECK_ONLY=1 ;;
    -h | --help) usage; exit 0 ;;
    *) die "Noma'lum argument: $arg (--check yoki --help ishlating)" ;;
  esac
done

# ── 1. OS va paket menejerini aniqlash ──────────────────────────────────
# Ubuntu/Fedora farqi faqat paket nomlarida; sozlama fayllari bir xil.
[[ -r /etc/os-release ]] || die "/etc/os-release topilmadi — OS aniqlab bo'lmaydi."
# shellcheck disable=SC1091
. /etc/os-release

os_id="${ID:-unknown}"
os_id="${os_id,,}"
os_like="${ID_LIKE:-}"
os_like="${os_like,,}"
case "$os_id" in
  fedora | rhel | centos | rocky | almalinux) PM=dnf ;;
  ubuntu | debian | linuxmint | pop | elementary | zorin | kali) PM=apt ;;
  *)
    case " $os_like " in
      *" fedora "* | *" rhel "*) PM=dnf ;;
      *" debian "* | *" ubuntu "*) PM=apt ;;
      *) die "Bu OS avtomatik qo'llab-quvvatlanmaydi: $PRETTY_NAME" ;;
    esac
    ;;
esac

if [[ "$PM" == "dnf" ]]; then
  PACKAGES=(
    git curl unzip tar ca-certificates neovim ripgrep fd-find
    gcc gcc-c++ make python3 nodejs npm glib2 fontconfig
  )
else
  PACKAGES=(
    git curl unzip tar ca-certificates neovim ripgrep fd-find
    build-essential python3 python3-pip nodejs npm libglib2.0-bin fontconfig
  )
fi

log "OS: ${PRETTY_NAME:-$os_id} | paket menejeri: $PM | repo: $REPO_ROOT"

# ── 2. Versiyalarni solishtirish (sort -V ikki OS'da ham bor) ────────────
version_ge() {
  [[ "$(printf '%s\n' "$1" "$2" | sort -V | head -n1)" == "$2" ]]
}

nvim_version() {
  command -v nvim >/dev/null 2>&1 || return 1
  nvim --version | head -n1 | awk '{print $2}' | sed 's/^v//'
}

# ── 3. Paketlarni o'rnatish ─────────────────────────────────────────────
if [[ $CHECK_ONLY -eq 1 ]]; then
  log "Tekshirish rejimi: paketlar o'rnatilmaydi."
  log "Kerakli paketlar: ${PACKAGES[*]}"
else
  SUDO=()
  if [[ $EUID -ne 0 ]]; then
    command -v sudo >/dev/null 2>&1 || die "sudo topilmadi — paketlarni o'rnatib bo'lmaydi."
    SUDO=(sudo)
  fi

  log "Tizim paketlari o'rnatilmoqda..."
  if [[ "$PM" == "dnf" ]]; then
    "${SUDO[@]}" dnf install -y "${PACKAGES[@]}"
  else
    DEBIAN_FRONTEND=noninteractive "${SUDO[@]}" apt-get update
    DEBIAN_FRONTEND=noninteractive "${SUDO[@]}" apt-get install -y "${PACKAGES[@]}"
  fi
fi

# ── 4. Neovim versiyasi: LazyVim uchun kamida 0.11 ──────────────────────
# Ubuntu 22.04 repositoriesida eski nvim bo'lishi mumkin — rasmiy
# release tarball'ini ~/.local ga qo'yamiz (tizimnichisini buzmaymiz).
install_nvim_release() {
  local arch archive tmp target
  case "$(uname -m)" in
    x86_64 | amd64) arch="x86_64" ;;
    aarch64 | arm64) arch="arm64" ;;
    *) die "$(uname -m) arxitekturasi uchun rasmiy nvim tarball topilmadi." ;;
  esac

  tmp="$(mktemp -d)"
  archive="nvim-linux-${arch}.tar.gz"
  log "Rasmiy Neovim yuklanmoqda: $archive"
  curl -fL --retry 3 "https://github.com/neovim/neovim/releases/latest/download/$archive" \
    -o "$tmp/$archive"
  tar -xzf "$tmp/$archive" -C "$tmp"

  target="$HOME/.local/lib/nvim-official"
  if [[ -e "$target" && ! -L "$target" ]]; then
    die "$target already exists and is not managed by this script."
  fi
  mkdir -p "$HOME/.local/lib" "$HOME/.local/bin"
  rm -f "$target"
  mv "$tmp/nvim-linux-${arch}" "$target"
  ln -sfn "$target/bin/nvim" "$HOME/.local/bin/nvim"
  rm -rf "$tmp"

  export PATH="$HOME/.local/bin:$PATH"
  hash -r

  # Yangi qobiqda ham ~/.local/bin yo'lda bo'lishi uchun.
  if [[ -f "$HOME/.profile" ]] && ! grep -q '\.local/bin' "$HOME/.profile"; then
    printf '\nexport PATH="$HOME/.local/bin:$PATH"\n' >>"$HOME/.profile"
  fi
}

current_nvim="$(nvim_version || true)"
if [[ -z "$current_nvim" ]] || ! version_ge "$current_nvim" "$NVIM_MIN"; then
  if [[ $CHECK_ONLY -eq 1 ]]; then
    warn "Neovim versiyasi eski yoki yo'q: ${current_nvim:-missing} (kerak: >= $NVIM_MIN)"
  else
    [[ -n "$current_nvim" ]] && warn "Neovim $current_nvim eski — rasmiy versiya o'rnatiladi."
    install_nvim_release
  fi
else
  log "Neovim $current_nvim (talab: >= $NVIM_MIN) ✓"
fi

# ── 5. Nerd Font: tab yopish ikonkasi (󰅖) shuningdek ko'rinishi uchun ────
if fc-list 2>/dev/null | grep -qi 'JetBrainsMono Nerd Font'; then
  log "JetBrainsMono Nerd Font o'rnatilgan ✓"
elif [[ $CHECK_ONLY -eq 1 ]]; then
  warn "JetBrainsMono Nerd Font topilmadi (tab ikonkalari to'g'ri chiqmaydi)."
else
  tmp="$(mktemp -d)"
  log "Nerd Font yuklanmoqda..."
  curl -fL --retry 3 "$FONT_URL" -o "$tmp/font.tar.gz"
  mkdir -p "$FONT_DIR"
  tar -xzf "$tmp/font.tar.gz" -C "$FONT_DIR"
  rm -rf "$tmp"
  fc-cache -f >/dev/null
  warn "Terminal fontini 'JetBrainsMono Nerd Font' qilib qo'ying."
fi

# ── 6. State fayli: bor bo'lsa tegmaymiz, yo'q bo'lsa jb/system yozamiz ──
mkdir -p "$(dirname "$STATE_FILE")"
if [[ -f "$STATE_FILE" ]]; then
  log "Tema holati saqlanib qoldi: $STATE_FILE"
elif [[ $CHECK_ONLY -eq 1 ]]; then
  warn "State fayli yo'q — yangi mashinada jb/system yoziladi: $STATE_FILE"
else
  printf 'jb\nsystem\n' >"$STATE_FILE"
  log "Standart tema yozildi: jb / system -> $STATE_FILE"
fi

# ── 7. Konfiguratsiya joyida emas bo'lsa, symlink qilamiz ────────────────
if [[ "$REPO_ROOT" != "$CONFIG_DIR" ]]; then
  if [[ -e "$CONFIG_DIR" || -L "$CONFIG_DIR" ]]; then
    warn "$CONFIG_DIR allaqachon mavjud — uni o'zingiz almashtiring yoki repo'ni to'g'ridan-to'g'ri u yerga clone qiling."
  elif [[ $CHECK_ONLY -eq 1 ]]; then
    warn "$CONFIG_DIR yo'q — symlink yaratiladi: $REPO_ROOT"
  else
    mkdir -p "$(dirname "$CONFIG_DIR")"
    ln -s "$REPO_ROOT" "$CONFIG_DIR"
    log "Symlink: $CONFIG_DIR -> $REPO_ROOT"
  fi
else
  log "Konfiguratsiya o'z joyida: $CONFIG_DIR ✓"
fi

# ── 8. Qo'shimcha vositalar va plaginlar ─────────────────────────────────
for tool in gdbus gsettings rg; do
  if command -v "$tool" >/dev/null 2>&1; then
    log "$tool bor ✓"
  else
    warn "$tool topilmadi — system dark/light kuzatuviga ta'sir qilishi mumkin."
  fi
done

if command -v cargo >/dev/null 2>&1; then
  log "cargo bor ✓ (RustOwl yoqiladi)"
else
  warn "cargo yo'q — RustOwl plagin o'zi o'chadi. Rust kerak bo'lsa: rustup.rs"
fi

if [[ $CHECK_ONLY -eq 1 ]]; then
  log "Tekshirish tugadi. Hech narsa o'zgartirilmadi."
  exit 0
fi

log "Lazy plaginlari o'rnatilmoqda..."
nvim --headless -c 'Lazy! sync' -c 'qa!' || die "Lazy! sync muvaffaqiyatsiz — yuqoridagi xatolarga qarang."
log "Tayyor! Neovimni oching: nvim"
