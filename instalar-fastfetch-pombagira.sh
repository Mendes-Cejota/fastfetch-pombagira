#!/usr/bin/env bash
# ╭──────────────────────────────────────────────────────────────────╮
# │  fastfetch · Pombagira                                           │
# │  Instala e configura o fastfetch com uma arte de Pombagira       │
# │  pintada nas cores da sua distro (Solus, Ubuntu, Fedora,         │
# │  openSUSE, NixOS, Arch, Debian, Mint, Pop!_OS e outras).         │
# │                                                                  │
# │  Uso:  bash instalar-fastfetch-pombagira.sh [opções]             │
# │     --distro NOME    força as cores de uma distro (ex.: fedora)  │
# │     --listar         mostra as distros com cores próprias        │
# │     --sem-auto       não abre o fastfetch sozinho no terminal    │
# │     --remover        desinstala (mantém o pacote fastfetch)      │
# ╰──────────────────────────────────────────────────────────────────╯
set -euo pipefail

VERSAO="1.0"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch"
BACKUP="$HOME/.config-backup/fastfetch-$(date +%Y%m%d-%H%M%S)"
OS_RELEASE="${OS_RELEASE:-/etc/os-release}"     # pode ser trocado para testes
MARCA="# fastfetch-pombagira"

# ── Mensagens ─────────────────────────────────────────────────────
cor()  { printf '\e[38;2;%sm' "$1"; }
r=$'\e[0m'
passo() { printf '\n%s==>%s %s\n' "$(cor '203;166;247')" "$r" "$*"; }
ok()    { printf '   %s✓%s %s\n' "$(cor '166;227;161')" "$r" "$*"; }
aviso() { printf '   %s!%s %s\n' "$(cor '249;226;175')" "$r" "$*"; }
erro()  { printf '%s✗ %s%s\n' "$(cor '243;139;168')" "$*" "$r" >&2; exit 1; }

# ── Paletas por distro: "destaque secundária nome" ────────────────
# Destaque = cor principal da marca (vestido, títulos).
# Secundária = segunda cor da marca, clareada quando preciso para
# continuar legível em terminal escuro.
declare -A PALETA=(
  [solus]="#5294e2 #a3c4f3 Solus"
  [ubuntu]="#e95420 #c1569f Ubuntu"
  [fedora]="#51a2da #8cb8f0 Fedora"
  [opensuse]="#73ba25 #35b9ab openSUSE"
  [nixos]="#7ebae4 #5277c3 NixOS"
  [arch]="#1793d1 #7ccbf0 Arch"
  [debian]="#d70a53 #f06292 Debian"
  [linuxmint]="#87cf3e #b6e388 Linux Mint"
  [pop]="#48b9c7 #faa41a Pop!_OS"
  [elementary]="#64baff #a7d7ff elementary OS"
  [manjaro]="#35bf5c #8fe3a6 Manjaro"
  [endeavouros]="#7f3fbf #c54b8c EndeavourOS"
  [cachyos]="#00ccff #33e0a1 CachyOS"
  [garuda]="#ff2f87 #a0f3ff Garuda"
  [zorin]="#15a6f0 #7fd0f8 Zorin OS"
  [kali]="#367bf0 #9ec0ff Kali"
  [gentoo]="#9e8fd8 #dddfff Gentoo"
  [void]="#5aa97f #a5d6b5 Void"
  [alpine]="#3fa8dc #8fd0ef Alpine"
  [rhel]="#ee0000 #ff7b7b Red Hat"
  [centos]="#c94fb1 #9ccd2a CentOS"
  [rocky]="#10b981 #6ee7b7 Rocky Linux"
  [almalinux]="#ffcb12 #0f9ee3 AlmaLinux"
  [slackware]="#7b8bb8 #b9c3e6 Slackware"
  [bazzite]="#9a5ce6 #ff74b8 Bazzite"
  [tux]="#f9c935 #e6e6e6 Linux"
)
# Apelidos de ID (os-release) para as paletas acima
declare -A APELIDO=(
  [opensuse-tumbleweed]=opensuse [opensuse-leap]=opensuse [opensuse-slowroll]=opensuse [suse]=opensuse [sles]=opensuse
  [nix]=nixos [archarm]=arch [artix]=arch [mint]=linuxmint [pop_os]=pop [popos]=pop
  [neon]=ubuntu [kubuntu]=ubuntu [xubuntu]=ubuntu [lubuntu]=ubuntu [ubuntu-studio]=ubuntu
  [fedora-asahi-remix]=fedora [nobara]=fedora [ultramarine]=fedora [silverblue]=fedora
  [redhat]=rhel [centos-stream]=centos [rocky-linux]=rocky [alma]=almalinux
  [voidlinux]=void [endeavour]=endeavouros [garuda-linux]=garuda
)

# ── Opções ────────────────────────────────────────────────────────
FORCAR=""; AUTO=1; REMOVER=0
while [ $# -gt 0 ]; do
  case "$1" in
    --distro) FORCAR="${2:-}"; shift ;;
    --distro=*) FORCAR="${1#*=}" ;;
    --sem-auto) AUTO=0 ;;
    --remover) REMOVER=1 ;;
    --listar)
      for k in $(printf '%s\n' "${!PALETA[@]}" | sort); do
        read -r p s n <<<"${PALETA[$k]}"
        printf '  %-12s %s██%s %s██%s  %s\n' "$k" "$(cor "$((16#${p:1:2}));$((16#${p:3:2}));$((16#${p:5:2}))")" "$r" \
          "$(cor "$((16#${s:1:2}));$((16#${s:3:2}));$((16#${s:5:2}))")" "$r" "$n"
      done; exit 0 ;;
    -h|--help) sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) erro "Opção desconhecida: $1 (use --help)" ;;
  esac
  shift
done
[ "$(id -u)" -eq 0 ] && erro "Rode como seu usuário, não como root (o script pede sudo quando precisa)."

# ── Remoção ───────────────────────────────────────────────────────
if [ "$REMOVER" -eq 1 ]; then
  passo "Removendo fastfetch-pombagira"
  for f in "$HOME/.bashrc" "$HOME/.zshrc"; do
    [ -f "$f" ] && grep -q "$MARCA" "$f" && sed -i "/$MARCA/d" "$f" && ok "linha removida de $f"
  done
  rm -f "${XDG_CONFIG_HOME:-$HOME/.config}/fish/conf.d/fastfetch-pombagira.fish"
  if [ -d "$CFG" ]; then mkdir -p "$BACKUP"; mv "$CFG" "$BACKUP/" && ok "configuração movida para $BACKUP"; fi
  ok "Pronto. O pacote fastfetch continua instalado."
  exit 0
fi

# ── 1. Detecta a distro ───────────────────────────────────────────
passo "Detectando a distribuição"
[ -r "$OS_RELEASE" ] || erro "Não achei $OS_RELEASE"
ID=""; ID_LIKE=""; PRETTY_NAME=""; NAME=""
# shellcheck disable=SC1090
. "$OS_RELEASE"
DISTRO_ID="${ID,,}"
escolher_paleta() {
  local c
  for c in "$@"; do
    c="${c,,}"; c="${APELIDO[$c]:-$c}"
    if [ -n "${PALETA[$c]:-}" ]; then echo "$c"; return; fi
  done
  echo tux
}
if [ -n "$FORCAR" ]; then
  CHAVE=$(escolher_paleta "$FORCAR")
  [ "$CHAVE" = tux ] && [ "${FORCAR,,}" != tux ] && aviso "Não conheço '$FORCAR'; usando as cores padrão (Tux)."
else
  # shellcheck disable=SC2086
  CHAVE=$(escolher_paleta "$DISTRO_ID" ${ID_LIKE:-})
fi
read -r DESTAQUE SECUNDARIA NOME_PALETA <<<"${PALETA[$CHAVE]}"
ok "${PRETTY_NAME:-${NAME:-$DISTRO_ID}}  →  cores de ${NOME_PALETA} ($DESTAQUE / $SECUNDARIA)"

# ── 2. Instala o fastfetch ────────────────────────────────────────
SUDO=""; command -v sudo >/dev/null && SUDO="sudo"; command -v doas >/dev/null && [ -z "$SUDO" ] && SUDO="doas"
tem() { command -v "$1" >/dev/null 2>&1; }
baixar_binario() {   # plano B: versão oficial do GitHub em ~/.local/bin
  local arq url tmp
  case "$(uname -m)" in x86_64) arq=amd64 ;; aarch64|arm64) arq=aarch64 ;; armv7l) arq=armv7l ;; *) return 1 ;; esac
  url="https://github.com/fastfetch-cli/fastfetch/releases/latest/download/fastfetch-linux-$arq.tar.gz"
  tmp=$(mktemp -d)
  { tem curl && curl -fsSL "$url" -o "$tmp/ff.tgz"; } || { tem wget && wget -qO "$tmp/ff.tgz" "$url"; } || return 1
  tar -xzf "$tmp/ff.tgz" -C "$tmp" || return 1
  mkdir -p "$HOME/.local/bin"
  install -m 755 "$(find "$tmp" -type f -name fastfetch -perm -u+x | head -1)" "$HOME/.local/bin/fastfetch"
  rm -rf "$tmp"
  export PATH="$HOME/.local/bin:$PATH"
}
instalar_fastfetch() {
  case "$CHAVE:$DISTRO_ID" in
    *) ;;
  esac
  if tem eopkg;        then $SUDO eopkg install -y fastfetch
  elif tem apt-get;    then $SUDO apt-get update -qq && $SUDO apt-get install -y fastfetch
  elif tem dnf;        then $SUDO dnf install -y fastfetch
  elif tem zypper;     then $SUDO zypper --non-interactive install fastfetch
  elif tem pacman;     then $SUDO pacman -S --needed --noconfirm fastfetch
  elif tem xbps-install; then $SUDO xbps-install -Sy fastfetch
  elif tem apk;        then $SUDO apk add fastfetch
  elif tem emerge;     then $SUDO emerge --ask=n app-misc/fastfetch
  elif tem nix;        then nix profile install nixpkgs#fastfetch 2>/dev/null || nix-env -iA nixpkgs.fastfetch 2>/dev/null || nix-env -iA nixos.fastfetch
  else return 1; fi
}
passo "Instalando o fastfetch"
if tem fastfetch; then
  ok "já instalado ($(fastfetch --version | head -1))"
else
  if instalar_fastfetch 2>/dev/null && tem fastfetch; then
    ok "instalado pelo gerenciador de pacotes"
  else
    aviso "não veio pelo gerenciador de pacotes; baixando a versão oficial do GitHub…"
    baixar_binario && tem fastfetch && ok "instalado em ~/.local/bin" || erro "Não consegui instalar o fastfetch. Instale manualmente e rode de novo."
  fi
fi
[ "$DISTRO_ID" = nixos ] && aviso "No NixOS o ideal é pôr 'fastfetch' em environment.systemPackages ou no home-manager."

# ── 3. Fonte com ícones (Nerd Font) ───────────────────────────────
passo "Conferindo fonte com ícones"
if tem fc-list && fc-list | grep -qi "nerd"; then
  ok "Nerd Font encontrada"
else
  aviso "nenhuma Nerd Font encontrada; instalando FiraCode Nerd Font só para o seu usuário…"
  FONTES="$HOME/.local/share/fonts/FiraCodeNerd"; mkdir -p "$FONTES"
  url="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/FiraCode.tar.xz"
  zip=$(mktemp --suffix=.tar.xz)
  if { tem curl && curl -fsSL "$url" -o "$zip"; } || { tem wget && wget -qO "$zip" "$url"; }; then
    tar -xJf "$zip" -C "$FONTES"; rm -f "$zip"
    if tem fc-cache; then fc-cache -f >/dev/null 2>&1 || true; fi
    ok "FiraCode Nerd Font instalada"
    aviso "Escolha 'FiraCode Nerd Font' nas preferências do seu terminal para ver os ícones."
  else
    aviso "não consegui baixar a fonte; os ícones podem aparecer como quadradinhos."
  fi
fi

# Quem usa o Noctalia com template de fastfetch: o template sobrescreveria esta config
NOCT="${XDG_CONFIG_HOME:-$HOME/.config}/noctalia"
if grep -qs "fastfetch" "$NOCT"/*.toml 2>/dev/null; then
  aviso "O Noctalia tem um template que gera o config do fastfetch e vai sobrescrever este."
  aviso "Remova a seção [theme.templates.user.fastfetch] de $NOCT/theme.toml para usar as cores da distro."
fi

# ── 4. Backup ─────────────────────────────────────────────────────
if [ -d "$CFG" ]; then
  mkdir -p "$BACKUP"; cp -a "$CFG" "$BACKUP/"
  ok "backup da config antiga em $BACKUP"
fi
mkdir -p "$CFG/scripts" "$CFG/logo"

# ── 5. Arte da Pombagira com as cores da distro ───────────────────
passo "Pintando a Pombagira com as cores de $NOME_PALETA"
cat > "$CFG/logo/pombagira.txt" <<'ARTE'
................................
.............MM........k..k..k..
.........MMMMMMMMMM....k..k..k..
.......MMMMHHHHHHMMMM..k..k..k..
..s...MMMMHHHHHHHHMMMM.k..k..k..
.....MMMMHHHHHHHHHHMMMMk..k..k..
....MMMMHHHGHHHHHHHHMMMk..k..k..
....MMMMRRRHHHHHHRRRMMMkkkkkkk..
...MMMMMRLRRHHHHHHRHHMMMM.k.....
...MMMMHRRRHHHHHHHHHHMMMM.k.....
...MMMMGGHHKKKKKKHHHHMMMM.k.....
...MMMMHHHHKKKKKKHHHHMMMM.k.....
..MMMMMHHHHKEKKEKHHHHMMMMMk.....
..MMMMMHHHHKKKKKKHHHHMMMMMk.....
...MMMMHHHYKKKKKKYHhHMMMM.k.....
...MMMMHhHYHKLLKHYHhHHMMM.k..s..
...MMMHHhHHHHKKHHHHhHHMMM.k.....
...MMMhhhHHHHKKHHHHhHhMMM.k.....
....MMhhhHHHHKKHHHHhHhMM..k.....
....MMhHhHHHHKKHHHHhHhMM.KKK....
.....MhKKKHHKKKKHHKKhhM.KKKK....
......hKKKKKKKKKKKKKKHHKKKk.....
.....HKKKKKKKKKKKKKKKKKKK.k.....
......KKPPKKKPPKKKPPKKKK..k.....
......KKPPPPPPPPPPPPKKK...k.....
......KKPPPPPPQPPPPPHH....k.....
...s..KKPPPPPPQPPPPHHH....k.....
......KKHPPPPPQPPPPHHH....k.....
......KK.PPPPPQPPPP.HH....k.....
......KKKPPPPPQPPPP.H.....k.....
.......KKPPPPPPPPP........k.....
........KKPDPDPDPPD.......k.....
.........PPDPPPDPDD.......k.....
.........PPDPPPDPDP.......k...s.
........PPPPDPPDPDPD......k.....
........PPDPDPPDPDPD......k.....
........PPDPDPPDPDPDP.....k.....
.......PPPDPDPPDPPPPP.....k.....
.s.....RRPPPDPPDPPDPDP....k.....
......PRRDPPDPPDPPDPDP....k.....
......PPPDPPDPPDPPDPDP....k.....
......PPPDPPPPPDPPDPDPP...k.....
......PPPPPDPPPDPPDPPDP...k.....
.....PPPDPPDPPPDPPPDPDP...k.....
.....PPPDPPDPPPDPPPDPDPP..k.....
....QQQQQQQQQQQQQQQQQQQQ..k.....
....QQQQQQQQQQQQQQQQQQQQQ.k.....
...QQQQQQQQQQQQQQQQQQQQQQ.k.....
....PPPDPPPDPPPDPPPDPPDPP.k.....
....PPPDPPDDPPPDPPPPDPDPP.k.....
...PPPDDPPDPPPPDPPPPDPPDP.k.....
...PPPDPPPDPPPPDPPPRDPPDPPk.....
...PPPDPPPDPPPPDPPRRRPPDPPk.....
...PPPDPPPDPPPPDPPPRDPPDPPk.....
..PPPDDPPPRRPPPDPPPPDPPPDPk.....
..PPPDPPPPRRPPPDDPPPDDPPDPk.....
..PPPDPPPDDPPPPDDPPPPDPPDPk.....
..PPPDPPPDDPPPPDDPPPPDPPDPk.....
..PPDDPPPDPPPPPDDPPPPDPPPDk.....
.QQQQQQQQQQQQQQQQQQQQQQQQQkQ....
.QQQQQQQQQQQQQQQQQQQQQQQQQkQ....
.QQQQQQQQQQQQQQQQQQQQQQQQQkQ....
QQQQQQQQQQQQQQQQQQQQQQQQQQkQQ...
...Q.Q.Q....Q.Q.Q....Q.Q.Qk.....
ARTE

rgb() { local h="${1#\#}"; printf '%d;%d;%d' "$((16#${h:0:2}))" "$((16#${h:2:2}))" "$((16#${h:4:2}))"; }
mistura() {   # mistura #a com #b na proporção t (0-100)
  local a="${1#\#}" b="${2#\#}" t="$3" i o=""
  for i in 0 2 4; do
    local x=$((16#${a:i:2})) y=$((16#${b:i:2}))
    o+=$(printf '%02x' $(( x + (y - x) * t / 100 )))
  done
  printf '#%s' "$o"
}
declare -A TINTA=(
  [P]="$DESTAQUE" [Q]="$SECUNDARIA" [D]="$(mistura "$(mistura "$DESTAQUE" "$SECUNDARIA" 50)" "#000000" 25)"
  [R]="#d6304f" [L]="#a3123a" [G]="#7fbf6a" [Y]="#f2c96d"
  [M]="#4a4d5e" [s]="#d9dce8" [H]="#3b3048" [h]="#5a4a6e" [K]="#f2cdcd" [E]="#11111b" [k]="#bac2de"
)
declare -A FG BG
for c in "${!TINTA[@]}"; do v=$(rgb "${TINTA[$c]}"); FG[$c]=$'\e[38;2;'"$v"'m'; BG[$c]=$'\e[48;2;'"$v"'m'; done
mapfile -t linhas < "$CFG/logo/pombagira.txt"
: > "$CFG/logo/pombagira.ansi"
for ((y = 0; y < ${#linhas[@]}; y += 2)); do
  a="${linhas[y]}"; b="${linhas[y+1]:-}"; saida=""
  for ((x = 0; x < 32; x++)); do
    t="${a:x:1}"; u="${b:x:1}"; [ "$t" = "." ] && t=""; [ "$u" = "." ] && u=""
    if [ -n "$t" ] && [ -n "$u" ]; then saida+="${FG[$t]}${BG[$u]}▀"$'\e[0m'
    elif [ -n "$t" ]; then saida+="${FG[$t]}▀"$'\e[0m'
    elif [ -n "$u" ]; then saida+="${FG[$u]}▄"$'\e[0m'
    else saida+=" "; fi
  done
  printf '%s\n' "$saida" >> "$CFG/logo/pombagira.ansi"
done
ok "arte gerada"

# ── 6. Scripts auxiliares (rápidos; o lento usa cache) ────────────
passo "Criando scripts"
cat > "$CFG/scripts/atualizacoes.sh" <<'FIM'
#!/usr/bin/env bash
# Atualizações pendentes. Mostra o valor do cache na hora e atualiza
# o cache em segundo plano a cada 3 h (o terminal nunca espera).
cache="${XDG_CACHE_HOME:-$HOME/.cache}/fastfetch/atualizacoes"
mkdir -p "$(dirname "$cache")"
tem() { command -v "$1" >/dev/null 2>&1; }
contar() {
  if   tem eopkg;   then LC_ALL=C eopkg list-upgrades 2>/dev/null | grep -c ' - '
  elif tem apt;     then apt list --upgradable 2>/dev/null | grep -c upgradable
  elif tem dnf;     then dnf -q --cacheonly check-update 2>/dev/null | grep -cE '^[[:alnum:]_.+-]+\.[[:alnum:]_]+[[:space:]]'
  elif tem zypper;  then zypper -q --no-refresh list-updates 2>/dev/null | grep -c '^v '
  elif tem checkupdates; then checkupdates 2>/dev/null | wc -l
  elif tem pacman;  then pacman -Qu 2>/dev/null | wc -l
  elif tem xbps-install; then xbps-install -Mun 2>/dev/null | wc -l
  elif tem apk;     then apk version -l '<' 2>/dev/null | tail -n +2 | wc -l
  else echo "-"; fi
}
verificar() {
  local s f=0; s=$(contar)
  tem flatpak && f=$(timeout 20 flatpak remote-ls --updates --app 2>/dev/null | wc -l)
  if [ "$s" = "-" ] && [ "$f" -eq 0 ]; then printf 'gerenciado pelo sistema'
  elif [ "${s/-/0}" -eq 0 ] && [ "$f" -eq 0 ]; then printf 'sistema em dia ✓'
  else out="${s/-/0} sistema"; [ "$f" -gt 0 ] && out+=" · $f flatpak"; printf '%s pendentes' "$out"; fi
}
idade=$(( $(date +%s) - $(stat -c %Y "$cache" 2>/dev/null || echo 0) ))
if [ "$idade" -gt 10800 ]; then
  ( verificar > "$cache.tmp" && mv "$cache.tmp" "$cache" ) >/dev/null 2>&1 &
  disown 2>/dev/null || true
fi
cat "$cache" 2>/dev/null || printf 'verificando…'
FIM

cat > "$CFG/scripts/recentes.sh" <<'FIM'
#!/usr/bin/env bash
# Últimos 3 pacotes instalados ou atualizados.
tem() { command -v "$1" >/dev/null 2>&1; }
if   [ -d /var/lib/eopkg/package ]; then l=$(ls -t /var/lib/eopkg/package | head -3 | sed -E 's/-[^-]+-[0-9]+$//')
elif [ -r /var/log/dpkg.log ];      then l=$(grep -E ' (install|upgrade) ' /var/log/dpkg.log | tail -3 | awk '{print $4}' | cut -d: -f1 | tac)
elif [ -r /var/log/pacman.log ];    then l=$(grep -E '\[ALPM\] (installed|upgraded)' /var/log/pacman.log | tail -3 | awk '{print $4}' | tac)
elif tem rpm;                       then l=$(rpm -qa --last 2>/dev/null | head -3 | awk '{print $1}' | sed -E 's/-[^-]+-[^-]+$//')
else l=""; fi
s=$(printf '%s\n' "$l" | sed '/^$/d' | paste -sd '|' | sed 's/|/ · /g')
[ ${#s} -gt 48 ] && s="${s:0:47}…"
printf '%s' "${s:-—}"
FIM

cat > "$CFG/scripts/instalado.sh" <<'FIM'
#!/usr/bin/env bash
# Data de instalação do sistema e há quantos dias.
d=$(stat -c %W / 2>/dev/null || echo 0)
if [ "${d:-0}" -le 0 ]; then
  d=$(stat -c %Y /lost+found 2>/dev/null || stat -c %Y /etc/hostname 2>/dev/null || date +%s)
fi
dias=$(( ($(date +%s) - d) / 86400 ))
data=$( { LC_TIME=pt_BR.UTF-8 date -d @"$d" "+%d %b %Y"; } 2>/dev/null || date -d @"$d" "+%d %b %Y")
printf '%s  ·  há %s dias' "$data" "$dias"
FIM

cat > "$CFG/scripts/apps.sh" <<'FIM'
#!/usr/bin/env bash
# Apps gráficos instalados (os que aparecem no menu), por origem.
conta() { local n=0 f; for f in "$@"; do [ -f "$f" ] || continue
  grep -qiE '^NoDisplay=true|^Hidden=true' "$f" || n=$((n+1)); done; echo $n; }
shopt -s nullglob
sis=$(conta /usr/share/applications/*.desktop ~/.local/share/applications/*.desktop \
            /run/current-system/sw/share/applications/*.desktop ~/.nix-profile/share/applications/*.desktop)
fp=$(conta /var/lib/flatpak/exports/share/applications/*.desktop ~/.local/share/flatpak/exports/share/applications/*.desktop)
sn=$(conta /var/lib/snapd/desktop/applications/*.desktop)
ai=0; for d in ~/Applications ~/AppImages ~/.local/bin; do [ -d "$d" ] && ai=$((ai + $(find "$d" -maxdepth 1 -iname '*.appimage' | wc -l))); done
det="$sis sistema"; [ "$fp" -gt 0 ] && det+=" · $fp flatpak"; [ "$sn" -gt 0 ] && det+=" · $sn snap"; [ "$ai" -gt 0 ] && det+=" · $ai appimage"
printf '%s  ·  %s' "$((sis + fp + sn + ai))" "$det"
FIM

cat > "$CFG/scripts/hora.sh" <<'FIM'
#!/usr/bin/env bash
{ LC_TIME=pt_BR.UTF-8 date '+%H:%M  ·  %a, %d %b %Y  ·  semana %V'; } 2>/dev/null || date '+%H:%M  ·  %a, %d %b %Y  ·  semana %V'
FIM

cat > "$CFG/scripts/semana.sh" <<'FIM'
#!/usr/bin/env bash
# Mini calendário da semana com hoje destacado. Uso: semana.sh <destaque> <texto> <apagada>
rgb() { local h="${1#\#}"; printf '%d;%d;%d' "$((16#${h:0:2}))" "$((16#${h:2:2}))" "$((16#${h:4:2}))"; }
E=$'\e'
d=$(rgb "${1:-#b4befe}"); t=$(rgb "${2:-#11111b}"); a=$(rgb "${3:-#6c7086}")
hoje=$(date +%F); dow=$(date +%u); nomes=(seg ter qua qui sex sáb dom); linha=""
for i in 0 1 2 3 4 5 6; do
  dia=$(date -d "$hoje -$((dow-1)) days +$i days" +%d)
  if [ $((i+1)) -eq "$dow" ]; then linha+="$E[48;2;${d}m$E[38;2;${t}m ${nomes[$i]} $dia $E[0m"
  else linha+="$E[38;2;${a}m ${nomes[$i]} $dia $E[0m"; fi
done
printf '%s' "$linha"
FIM
chmod +x "$CFG"/scripts/*.sh
ok "scripts prontos"

# ── 7. Configuração do fastfetch ──────────────────────────────────
passo "Escrevendo a configuração"
P="$DESTAQUE"; S="$SECUNDARIA"; A="#6c7086"; T="#11111b"
GR="#a6e3a1"; YE="#f9e2af"; RE="#f38ba8"
k() {   # chave alinhada (conta caracteres, não bytes, por causa de á, ç, õ)
  local n; n=$(printf '%s' "$2" | LC_ALL=C tr -d '\200-\277' | wc -c)
  printf '│ %s  %s%*s' "$1" "$2" $(( n < 13 ? 13 - n : 1 )) ''
}
I_DISTRO='󰻀'; I_KERNEL='󰪫'; I_UPTIME='󰅐'; I_CAL='󰃭'
I_UPD='󰚰'; I_PKG='󰏖'; I_APPS='󰀻'; I_REC='󰋚'
I_CLOCK='󰥔'; I_WEEK='󰃰'; I_BOARD='󰨎'; I_CPU='󰻠'
I_GPU='󰢮'; I_RAM='󰍛'; I_DISK='󰋊'; I_TELA='󰍹'
I_SOM='󰕾'; I_WM='󰕮'; I_DE='󰍹'; I_TEMA='󰏘'
I_ICON='󰥶'; I_CUR='󰆿'; I_TERM='󰆍'; I_FONT='󰉶'
I_SHELL='󱆃'; I_MUS='󰝚'; I_SIS='󰌽'; I_HW='󰻠'; I_VIS='󰏘'
cab() { local t="$1─ $2  $3 "; printf '%s' "$t"; printf '─%.0s' $(seq 1 $((44 - ${#t}))); }
cmd() { printf '{ "type": "command", "key": "%s", "keyColor": "%s", "shell": "/bin/bash", "text": "bash ~/.config/fastfetch/scripts/%s" }' "$1" "$2" "$3"; }

cat > "$CFG/config.jsonc" <<JSON
// fastfetch · Pombagira v$VERSAO — cores de $NOME_PALETA ($P / $S)
// Gerado por instalar-fastfetch-pombagira.sh. Para trocar as cores, rode o instalador de novo
// (ex.: --distro fedora). Para remover: --remover.
{
  "\$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
  "logo": {
    "type": "file-raw",
    "source": "~/.config/fastfetch/logo/pombagira.ansi",
    "width": 32, "height": 32,
    "padding": { "top": 1, "left": 2, "right": 3 }
  },
  "display": {
    "separator": " ",
    "color": { "keys": "$P", "separator": "$A" },
    "percent": { "type": ["num", "num-color"], "color": { "green": "$GR", "yellow": "$YE", "red": "$RE" } },
    "temp": { "color": { "green": "$GR", "yellow": "$YE", "red": "$RE" } },
    "size": { "binaryPrefix": "iec", "ndigits": 1 }
  },
  "modules": [
    { "type": "title", "key": " $I_DISTRO  ", "keyColor": "$P",
      "color": { "user": "$P", "at": "$A", "host": "$S" },
      "format": "{user-name-colored}{at-symbol-colored}{host-name-colored}" },
    "break",
    { "type": "custom", "format": "$(cab ╭ "$I_SIS" sistema)", "outputColor": "$P" },
    { "type": "os",      "key": "$(k "$I_DISTRO" distro)",    "keyColor": "$P", "format": "{pretty-name}" },
    { "type": "kernel",  "key": "$(k "$I_KERNEL" kernel)",    "keyColor": "$P", "format": "{release}" },
    { "type": "uptime",  "key": "$(k "$I_UPTIME" "ligado há")", "keyColor": "$P" },
    $(cmd "$(k "$I_CAL" instalado)" "$P" instalado.sh),
    $(cmd "$(k "$I_UPD" atualizações)" "$P" atualizacoes.sh),
    { "type": "packages", "key": "$(k "$I_PKG" pacotes)", "keyColor": "$P" },
    $(cmd "$(k "$I_APPS" apps)" "$P" apps.sh),
    $(cmd "$(k "$I_REC" recentes)" "$P" recentes.sh),
    { "type": "custom", "format": "$(cab ├ "$I_CLOCK" tempo)", "outputColor": "$S" },
    $(cmd "$(k "$I_CLOCK" agora)" "$S" hora.sh),
    $(cmd "$(k "$I_WEEK" semana)" "$S" "semana.sh '$P' '$T' '$A'"),
    { "type": "custom", "format": "$(cab ├ "$I_HW" hardware)", "outputColor": "$P" },
    { "type": "host",   "key": "$(k "$I_BOARD" máquina)", "keyColor": "$P", "format": "{name}" },
    { "type": "cpu",    "key": "$(k "$I_CPU" cpu)",      "keyColor": "$P", "temp": true, "format": "{name}  ·  {temperature}" },
    { "type": "gpu",    "key": "$(k "$I_GPU" gpu)",      "keyColor": "$P", "temp": true, "driverSpecific": true,
      "format": "{name}  ·  {temperature}  ·  {dedicated-used} / {dedicated-total}" },
    { "type": "memory", "key": "$(k "$I_RAM" memória)",  "keyColor": "$P", "format": "{used} / {total}  ({percentage})" },
    { "type": "disk",   "key": "$(k "$I_DISK" disco)",   "keyColor": "$P", "folders": "/",
      "format": "{size-used} / {size-total}  ({size-percentage})  ·  {filesystem}" },
    { "type": "display", "key": "$(k "$I_TELA" tela)",   "keyColor": "$P", "format": "{width}×{height} · {refresh-rate} Hz · {name}" },
    { "type": "sound",  "key": "$(k "$I_SOM" som)",      "keyColor": "$P", "format": "{name:-32}  ·  {volume-percentage}" },
    { "type": "custom", "format": "$(cab ├ "$I_VIS" visual)", "outputColor": "$S" },
    { "type": "de",     "key": "$(k "$I_DE" desktop)",   "keyColor": "$S", "format": "{pretty-name} {version}" },
    { "type": "wm",     "key": "$(k "$I_WM" wm)",        "keyColor": "$S", "format": "{pretty-name} {version}" },
    { "type": "theme",  "key": "$(k "$I_TEMA" tema)",    "keyColor": "$S" },
    { "type": "icons",  "key": "$(k "$I_ICON" ícones)",  "keyColor": "$S" },
    { "type": "cursor", "key": "$(k "$I_CUR" cursor)",   "keyColor": "$S", "format": "{theme} · {size}px" },
    { "type": "terminal", "key": "$(k "$I_TERM" terminal)", "keyColor": "$S", "format": "{pretty-name} {version}" },
    { "type": "terminalfont", "key": "$(k "$I_FONT" fonte)", "keyColor": "$S", "format": "{name} · {size}pt" },
    { "type": "shell",  "key": "$(k "$I_SHELL" shell)",  "keyColor": "$S", "format": "{pretty-name} {version}" },
    { "type": "media",  "key": "$(k "$I_MUS" tocando)",  "keyColor": "$S", "format": "{combined:-44}" },
    { "type": "custom", "format": "╰$(printf '─%.0s' $(seq 1 43))", "outputColor": "$A" },
    "break",
    { "type": "colors", "paddingLeft": 3, "symbol": "circle" }
  ]
}
JSON
ok "config.jsonc (cores de $NOME_PALETA)"

# ── 8. Abrir sozinho no terminal ──────────────────────────────────
cat > "$CFG/iniciar.sh" <<'FIM'
# Carregado pelo ~/.bashrc / ~/.zshrc. Janela larga: com a arte; estreita: sem.
command -v fastfetch >/dev/null 2>&1 || PATH="$HOME/.local/bin:$PATH"
ff() {
  local colunas; colunas=$(tput cols 2>/dev/null || echo 120)
  if [ "$colunas" -ge 115 ]; then fastfetch "$@"; else fastfetch --logo none "$@"; fi
}
if [[ $- == *i* && -z "${FASTFETCH_JA_RODOU:-}" ]]; then
  export FASTFETCH_JA_RODOU=1
  ff
  if [ -n "${BASH_VERSION:-}" ]; then   # redesenha se a janela mudar de tamanho antes do 1º comando
    _ff_contar() { _ff_cmds=$(( ${_ff_cmds:--1} + 1 )); }
    _ff_redesenhar() {
      [ "${_ff_cmds:-0}" -gt 0 ] && { trap - WINCH; return; }
      printf '\e[H\e[2J\e[3J'; ff; printf '%s' "${PS1@P}"
    }
    PROMPT_COMMAND="_ff_contar${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
    trap '_ff_redesenhar' WINCH
  fi
fi
FIM

if [ "$AUTO" -eq 1 ]; then
  passo "Configurando para abrir junto com o terminal"
  for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    [ -f "$rc" ] || { [ "$rc" = "$HOME/.bashrc" ] && touch "$rc"; } || continue
    [ -f "$rc" ] || continue
    sed -i "/$MARCA/d" "$rc"
    echo "[ -f \"$CFG/iniciar.sh\" ] && . \"$CFG/iniciar.sh\"  $MARCA" >> "$rc"
    ok "$(basename "$rc")"
  done
  if tem fish; then
    FISH="${XDG_CONFIG_HOME:-$HOME/.config}/fish/conf.d"; mkdir -p "$FISH"
    cat > "$FISH/fastfetch-pombagira.fish" <<'FIM'
if status is-interactive; and not set -q FASTFETCH_JA_RODOU
    set -gx FASTFETCH_JA_RODOU 1
    if test (tput cols) -ge 115; fastfetch; else; fastfetch --logo none; end
end
FIM
    ok "fish"
  fi
fi

# ── 9. Teste ──────────────────────────────────────────────────────
passo "Testando"
bash "$CFG/scripts/atualizacoes.sh" >/dev/null   # já dispara o primeiro cache
if fastfetch --config "$CFG/config.jsonc" --pipe true >/dev/null 2>&1; then ok "fastfetch rodou sem erros"
else aviso "o fastfetch reclamou de algo; rode 'fastfetch' para ver."; fi

passo "Pronto!"
echo "   Abra um terminal novo, ou digite: ff"
echo "   Cores de outra distro:  bash $(basename "$0") --distro fedora   (veja: --listar)"
echo "   Remover:                bash $(basename "$0") --remover"
echo
fastfetch --config "$CFG/config.jsonc" 2>/dev/null || true
