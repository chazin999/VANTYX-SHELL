#!/usr/bin/env bash
set -euo pipefail

REPO="${VANTYX_REPO:-chazin999/VANTYX-SHELL}"
REF="${VANTYX_REF:-main}"
ROOT="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/vantyx"
BIN="${XDG_BIN_HOME:-$HOME/.local/bin}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

say() { printf '\033[1;32m[vantyx]\033[0m %s\n' "$*"; }
fail() { printf '\033[1;31m[vantyx]\033[0m %s\n' "$*" >&2; exit 1; }

[[ "${EUID}" -ne 0 ]] || fail "Execute como usuário normal; o instalador pede sudo só para dependências."
command -v curl >/dev/null || fail "Instale curl e tente novamente."
command -v tar >/dev/null || fail "Instale tar e tente novamente."

if ! command -v quickshell >/dev/null; then
  if [[ "${1:-}" == "--no-deps" ]]; then
    fail "Quickshell não encontrado. Instale-o segundo https://quickshell.org/docs/v0.3.2/guide/install-setup/"
  fi
  . /etc/os-release
  case "${ID:-}" in
    arch|endeavouros|manjaro)
      sudo pacman -S --needed quickshell qt6-wayland
      ;;
    fedora)
      sudo dnf -y copr enable errornointernet/quickshell
      sudo dnf -y install quickshell
      ;;
    ubuntu|linuxmint|pop)
      sudo apt-get update
      sudo apt-get install -y software-properties-common
      sudo add-apt-repository -y ppa:avengemedia/danklinux
      sudo apt-get update
      sudo apt-get install -y quickshell
      ;;
    debian)
      sudo apt-get update
      sudo apt-get install -y quickshell
      ;;
    *)
      fail "Instale Quickshell manualmente para ${ID:-sua distribuição}; detalhes no README."
      ;;
  esac
fi

mkdir -p "$TMP/src" "$BIN" "${XDG_CONFIG_HOME:-$HOME/.config}/vantyx"
curl -fsSL "https://github.com/${REPO}/archive/refs/heads/${REF}.tar.gz" -o "$TMP/vantyx.tar.gz"
tar -xzf "$TMP/vantyx.tar.gz" -C "$TMP/src" --strip-components=1

mkdir -p "$(dirname "$ROOT")"
rm -rf "$ROOT.new"
mkdir -p "$ROOT.new"
cp "$TMP/src"/*.qml "$ROOT.new/"
mkdir -p "$ROOT.new/assets"
cp "$TMP/src"/assets/*.svg "$ROOT.new/assets/"
rm -rf "$ROOT.old"
[[ ! -d "$ROOT" ]] || mv "$ROOT" "$ROOT.old"
mv "$ROOT.new" "$ROOT"

cat > "$BIN/vantyx" <<'EOF'
#!/usr/bin/env sh
set -eu
case "${1:-start}" in
  start) shift 2>/dev/null || true; exec quickshell --config vantyx "$@" ;;
  launcher) exec qs ipc call vantyx toggleLauncher ;;
  settings) exec qs ipc call vantyx toggleSettings ;;
  stop) exec quickshell kill vantyx ;;
  doctor)
    command -v quickshell >/dev/null || { echo "Quickshell ausente" >&2; exit 1; }
    printf 'VANTYX instalado em %s\n' "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/vantyx"
    printf 'Sessão: %s\n' "${XDG_CURRENT_DESKTOP:-Wayland}"
    ;;
  *) echo "Uso: vantyx [start|stop|doctor]"; exit 2 ;;
esac
EOF
chmod 755 "$BIN/vantyx"

mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
cp "$TMP/src/systemd/vantyx.service" "${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/vantyx.service"
if command -v systemctl >/dev/null && systemctl --user >/dev/null 2>&1; then
  systemctl --user daemon-reload
  systemctl --user enable --now vantyx.service
fi

if command -v iris >/dev/null; then
  say "IRIS já está instalado e pertence à família VANTYX."
else
  say "Instalando o componente IRIS da família VANTYX."
  curl -fsSL https://raw.githubusercontent.com/versenilvis/IRIS/main/scripts/install.sh | sh
fi

say "Shell instalada em $ROOT"
say "Adicione 'vantyx start' ao autostart de Umbriel ou Niri."
say "Atalhos: Super+Espaço abre o launcher; Super+, abre configurações."
say "Se ~/.local/bin não estiver no PATH, inclua esse diretório."
