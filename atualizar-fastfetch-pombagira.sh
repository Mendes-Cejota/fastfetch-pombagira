#!/usr/bin/env bash
# ╭──────────────────────────────────────────────────────────╮
# │  Atualiza o fastfetch para a versão compacta com o       │
# │  retrato da Pombagira (Solus + Hyprland + Noctalia).     │
# │  É só executar: se não estiver num terminal, ele abre    │
# │  o kitty sozinho e faz tudo.                             │
# ╰──────────────────────────────────────────────────────────╯

# Se foi aberto fora de um terminal (duplo clique, launcher), reabre no kitty
if [ ! -t 1 ] && [ -z "${FF_NO_TERMINAL:-}" ]; then
  for t in kitty foot alacritty wezterm gnome-terminal konsole xterm; do
    command -v "$t" >/dev/null || continue
    case "$t" in
      gnome-terminal) exec gnome-terminal -- bash "$0" --janela ;;
      wezterm)        exec wezterm start -- bash "$0" --janela ;;
      *)              exec "$t" -e bash "$0" --janela ;;
    esac
  done
fi

set -e
c(){ printf '\e[38;2;%sm' "$1"; }; r=$'\e[0m'
passo(){ printf '\n%s==>%s %s\n' "$(c '180;190;254')" "$r" "$*"; }
ok(){ printf '   %s✓%s %s\n' "$(c '166;227;161')" "$r" "$*"; }
aviso(){ printf '   %s!%s %s\n' "$(c '249;226;175')" "$r" "$*"; }
fim(){ if [ "${1:-}" = "--janela" ]; then printf '\nAperte Enter para fechar…'; read -r _; fi; }
trap 'aviso "algo deu errado na linha $LINENO"; fim "$ARG"' ERR
ARG="${1:-}"

command -v fastfetch >/dev/null || { aviso "fastfetch não está instalado (sudo eopkg it fastfetch)"; fim "$ARG"; exit 1; }
command -v python3  >/dev/null || { aviso "python3 não encontrado"; fim "$ARG"; exit 1; }

passo "Instalando os arquivos"
FF="$HOME/.config/fastfetch"; NT="$HOME/.config/noctalia"
B="$HOME/.config-backup/fastfetch/antes-compacto-$(date +%s)"; mkdir -p "$B"
cp -r "$FF" "$B/" 2>/dev/null || true; cp "$NT/templates/fastfetch.jsonc" "$B/" 2>/dev/null || true
mkdir -p "$FF/logo" "$FF/scripts" "$NT/templates"

cat > "$FF/logo/pombagira.txt" <<'FIM'
.......HHHHH...k.k.k
.....HHHHHHHHH.k.k.k
....HHHhHHHHHHHk.k.k
...HRRhHHHHHHHHkkkkk
...RrRRHHHHHHHHH.k..
...RRRGHHHHHHHHH.k..
.HHGHHHKKKKKHHHH.k..
.HHHHHKKKKKKKHHH.k..
.HHHHKKKKKKKKKHH.k..
.HHHHKEEKKKEEKHH.k..
.HHHHKKKKKKKKKHH.k..
.HHhHKKKKjKKKKHH.k..
.HHhHYKKKKKKKYHhHk..
.HHhHYKKLLLKKYHhHk..
HHHhHHKKKKKKKHHhHk..
HHhHHHHjKKKjHHhHHk..
HHhHHHHHKKKHHHhhHk..
HhHHHHHHKKKHHHhHHk..
HhHHKKKKKKKKKKHhHk..
HhHKKKKKKKKKKKKhHk..
hHKKKKYKYKYKKKKKhk..
HKKKKKKYKYKKKKKKKk..
HKKKPPPPKKKPPPPKKk..
KKKPPPPPPKPPPPPPKk..
KKPPPPPPPQPPPPPPPk..
KKPPDPPPPQPPPPDPPk..
KPPPDPPPPQPPPPDPPk..
KPPPDPPPPQPPPPDPPk..
KPPDPPPRPQPPPPDPPk..
PPPDPPRrRQPPPPPDPk..
PPPDPPPRPQPPPPPDPk..
PPDPPPPPPQPPPPPPDk..
FIM

cat > "$FF/scripts/pombagira.py" <<'FIM'
#!/usr/bin/env python3
# Gera o logo do fastfetch (arte original de Pombagira) com as cores do tema atual.
# Lê a máscara (uma letra por pixel) e as cores do arquivo cores.sh gerado pelo Noctalia.
import os, re
base = os.path.expanduser("~/.config/fastfetch/logo")
mask = [l.rstrip("\n") for l in open(f"{base}/pombagira.txt", encoding="utf-8")]
tema = {}
try:
    for l in open(f"{base}/cores.sh", encoding="utf-8"):
        m = re.match(r'(\w+)="(#[0-9a-fA-F]{6})"', l.strip())
        if m: tema[m[1]] = m[2]
except FileNotFoundError:
    pass
def hx(h): h = h.lstrip("#"); return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))
def mix(a, b, t): return tuple(round(x + (y - x) * t) for x, y in zip(a, b))
P = hx(tema.get("PRIMARIA", "#b4befe")); Q = hx(tema.get("SECUNDARIA", "#89b4fa"))
cores = {
    "P": P, "Q": Q, "D": mix(mix(P, Q, 0.5), (0, 0, 0), 0.22),          # vestido: tons do tema
    "R": mix(hx(tema.get("VERMELHO", "#f38ba8")), (210, 15, 57), 0.45),       # rosas vermelhas
    "L": mix(hx(tema.get("VERMELHO", "#f38ba8")), (150, 10, 40), 0.6),      # batom
    "G": hx(tema.get("VERDE", "#a6e3a1")),    "Y": hx(tema.get("AMARELO", "#f9e2af")),
    "M": hx(tema.get("APAGADA", "#585b70")),  "s": hx(tema.get("TEXTO", "#cdd6f4")),
    "H": (75, 58, 92), "h": (125, 101, 148), "K": (242, 205, 205), "j": (219, 169, 169), "r": (143, 21, 48), "E": (17, 17, 27), "k": (186, 194, 222),
}
def fg(c): return f"\x1b[38;2;{c[0]};{c[1]};{c[2]}m"
def bg(c): return f"\x1b[48;2;{c[0]};{c[1]};{c[2]}m"
largura = max(map(len, mask))
mask += [""] * (len(mask) % 2)
linhas = []
for y in range(0, len(mask), 2):
    a, b = mask[y].ljust(largura, "."), mask[y + 1].ljust(largura, ".")
    s = ""
    for x in range(largura):
        t, u = cores.get(a[x]), cores.get(b[x])
        if t and u:   s += fg(t) + bg(u) + "▀\x1b[0m"
        elif t:       s += fg(t) + "▀\x1b[0m"
        elif u:       s += fg(u) + "▄\x1b[0m"
        else:         s += " "
    linhas.append(s)
open(f"{base}/pombagira.ansi", "w", encoding="utf-8").write("\n".join(linhas) + "\n")
FIM

cat > "$FF/scripts/cpu.sh" <<'FIM'
#!/usr/bin/env bash
# Nome curto do processador (tira "(R)", "(TM)", "12th Gen", "CPU @ ..." etc.)
n=$(grep -m1 'model name' /proc/cpuinfo 2>/dev/null | cut -d: -f2- \
  | sed -E 's/\((R|TM|tm|r)\)//g; s/[0-9]+(st|nd|rd|th) Gen //; s/ CPU//; s/@.*//; s/ [0-9]+-Core Processor//; s/ Processor//; s/Core i/i/; s/ +/ /g; s/^ //; s/ $//')
printf '%s · %s threads' "${n:-CPU}" "$(nproc)"
FIM

cat > "$FF/scripts/semana.sh" <<'FIM'
#!/usr/bin/env bash
# Semana compacta: só os números dos dias, com hoje destacado. Uso: semana.sh <destaque> <texto> <apagada>
rgb() { local h="${1#\#}"; printf '%d;%d;%d' "$((16#${h:0:2}))" "$((16#${h:2:2}))" "$((16#${h:4:2}))"; }
E=$'\e'; d=$(rgb "${1:-#b4befe}"); t=$(rgb "${2:-#11111b}"); a=$(rgb "${3:-#6c7086}")
hoje=$(date +%F); dow=$(date +%u); linha=""
for i in 0 1 2 3 4 5 6; do
  dia=$(date -d "$hoje -$((dow-1)) days +$i days" +%d)
  if [ $((i+1)) -eq "$dow" ]; then linha+="$E[48;2;${d}m$E[38;2;${t}m$dia$E[0m "
  else linha+="$E[38;2;${a}m$dia$E[0m "; fi
done
printf '%s' "${linha% }"
FIM

cat > "$FF/scripts/hora.sh" <<'FIM'
#!/usr/bin/env bash
{ LC_TIME=pt_BR.UTF-8 date '+%H:%M · %a %d %b'; } 2>/dev/null || date '+%H:%M · %a %d %b'
FIM
chmod +x "$FF"/scripts/*.sh

cat > "$NT/templates/fastfetch.jsonc" <<'FIM'
// Template do Noctalia: gera ~/.config/fastfetch/config.jsonc a cada troca de tema.
// Edite ESTE arquivo (não o config.jsonc).
{
  "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
  "logo": {"type": "file-raw", "source": "~/.config/fastfetch/logo/pombagira.ansi", "width": 20, "height": 16, "padding": {"top": 0, "left": 1, "right": 2}},
  "display": {"separator": "  ", "color": {"output": "{{ colors.on_surface.default.hex }}", "separator": "{{ colors.terminal_bright_black.default.hex }}"}, "percent": {"type": ["num", "num-color"], "color": {"green": "{{ colors.terminal_normal_green.default.hex }}", "yellow": "{{ colors.terminal_normal_yellow.default.hex }}", "red": "{{ colors.terminal_normal_red.default.hex }}"}}, "temp": {"color": {"green": "{{ colors.terminal_normal_green.default.hex }}", "yellow": "{{ colors.terminal_normal_yellow.default.hex }}", "red": "{{ colors.terminal_normal_red.default.hex }}"}}, "size": {"binaryPrefix": "iec", "ndigits": 1}},
  "modules": [
    {"type": "title", "format": "{user-name-colored}{at-symbol-colored}{host-name-colored}", "color": {"user": "{{ colors.primary.default.hex }}", "at": "{{ colors.terminal_bright_black.default.hex }}", "host": "{{ colors.secondary.default.hex }}"}},
    {"type": "separator", "string": "─", "outputColor": "{{ colors.terminal_bright_black.default.hex }}"},
    {"type": "os", "key": " 󰻀 ", "keyColor": "{{ colors.primary.default.hex }}", "format": "{name} {version}"},
    {"type": "kernel", "key": " 󰪫 ", "keyColor": "{{ colors.primary.default.hex }}", "format": "{release}"},
    {"type": "uptime", "key": " 󰅐 ", "keyColor": "{{ colors.primary.default.hex }}"},
    {"type": "packages", "key": " 󰏖 ", "keyColor": "{{ colors.primary.default.hex }}", "format": "{all} pacotes"},
    {"type": "command", "key": " 󰚰 ", "keyColor": "{{ colors.primary.default.hex }}", "shell": "/bin/bash", "text": "bash ~/.config/fastfetch/scripts/atualizacoes.sh"},
    {"type": "command", "key": " 󰻠 ", "keyColor": "{{ colors.secondary.default.hex }}", "shell": "/bin/bash", "text": "bash ~/.config/fastfetch/scripts/cpu.sh"},
    {"type": "gpu", "key": " 󰢮 ", "keyColor": "{{ colors.secondary.default.hex }}", "temp": true, "format": "{name}  {temperature}"},
    {"type": "memory", "key": " 󰍛 ", "keyColor": "{{ colors.secondary.default.hex }}", "format": "{used} / {total}"},
    {"type": "disk", "key": " 󰋊 ", "keyColor": "{{ colors.secondary.default.hex }}", "folders": "/", "format": "{size-used} / {size-total}"},
    {"type": "wm", "key": " 󰕮 ", "keyColor": "{{ colors.tertiary.default.hex }}", "format": "{pretty-name} {version}"},
    {"type": "command", "key": " 󰏘 ", "keyColor": "{{ colors.tertiary.default.hex }}", "shell": "/bin/bash", "text": "bash ~/.config/fastfetch/scripts/tema.sh"},
    {"type": "terminal", "key": " 󰆍 ", "keyColor": "{{ colors.tertiary.default.hex }}", "format": "{pretty-name} {version}"},
    {"type": "command", "key": " 󰥔 ", "keyColor": "{{ colors.tertiary.default.hex }}", "shell": "/bin/bash", "text": "bash ~/.config/fastfetch/scripts/hora.sh"},
    {"type": "command", "key": " 󰃰 ", "keyColor": "{{ colors.tertiary.default.hex }}", "shell": "/bin/bash", "text": "bash ~/.config/fastfetch/scripts/semana.sh '{{ colors.primary.default.hex }}' '{{ colors.on_primary.default.hex }}' '{{ colors.terminal_bright_black.default.hex }}'"},
    {"type": "colors", "paddingLeft": 1, "symbol": "circle"}
  ]
}
FIM

# janela larga o suficiente para o desenho: 72 colunas
[ -f "$FF/iniciar.sh" ] && sed -i -E 's/-ge [0-9]+ \]; then fastfetch/-ge 72 ]; then fastfetch/' "$FF/iniciar.sh"

[ -f "$FF/scripts/tema.sh" ] || cat > "$FF/scripts/tema.sh" <<'FIM'
#!/usr/bin/env bash
# Tema ativo do Noctalia.
t=$(timeout 0.5 noctalia msg color-scheme-get 2>/dev/null | sed -E 's/^(custom|builtin|community) //')
printf '%s' "${t:-—}"
FIM
[ -f "$FF/scripts/atualizacoes.sh" ] || cat > "$FF/scripts/atualizacoes.sh" <<'FIM'
#!/usr/bin/env bash
# Atualizações disponíveis. Lê de um cache (instantâneo) e atualiza o cache
# em segundo plano a cada 3 h, para o terminal nunca esperar.
cache="${XDG_CACHE_HOME:-$HOME/.cache}/fastfetch/atualizacoes"
mkdir -p "$(dirname "$cache")"
verificar() {
    e=$(LC_ALL=C eopkg list-upgrades 2>/dev/null | grep -c ' - ')
    f=0; command -v flatpak >/dev/null && f=$(timeout 20 flatpak remote-ls --updates --app 2>/dev/null | wc -l)
    if [ $((e + f)) -eq 0 ]; then printf 'sistema em dia ✓'
    else out="$e eopkg"; [ "$f" -gt 0 ] && out+=" · $f flatpak"; printf '%s pendentes' "$out"; fi
}
idade=$(( $(date +%s) - $(stat -c %Y "$cache" 2>/dev/null || echo 0) ))
if [ "$idade" -gt 10800 ]; then
    ( verificar > "$cache.tmp" && mv "$cache.tmp" "$cache" ) >/dev/null 2>&1 &
    disown 2>/dev/null
fi
cat "$cache" 2>/dev/null || printf 'verificando…'
FIM
chmod +x "$FF"/scripts/*.sh
ok "arquivos no lugar (backup em $B)"

passo "Registrando no Noctalia"
TOML="$NT/theme.toml"; touch "$TOML"
grep -q 'theme.templates.user.fastfetch' "$TOML" || cat >> "$TOML" <<'FIM'

[theme.templates.user.fastfetch]
input_path  = "$XDG_CONFIG_HOME/noctalia/templates/fastfetch.jsonc"
output_path = "$XDG_CONFIG_HOME/fastfetch/config.jsonc"
FIM
grep -q 'theme.templates.user.pombagira' "$TOML" || cat >> "$TOML" <<'FIM'

[theme.templates.user.pombagira]
input_path  = "$XDG_CONFIG_HOME/noctalia/templates/pombagira-cores.sh"
output_path = "$XDG_CONFIG_HOME/fastfetch/logo/cores.sh"
FIM
[ -f "$NT/templates/pombagira-cores.sh" ] || cat > "$NT/templates/pombagira-cores.sh" <<'FIM'
PRIMARIA="{{ colors.primary.default.hex }}"
SECUNDARIA="{{ colors.secondary.default.hex }}"
VERMELHO="{{ colors.terminal_normal_red.default.hex }}"
VERDE="{{ colors.terminal_normal_green.default.hex }}"
AMARELO="{{ colors.terminal_normal_yellow.default.hex }}"
APAGADA="{{ colors.terminal_bright_black.default.hex }}"
TEXTO="{{ colors.on_surface.default.hex }}"
FIM
ok "templates registrados"

passo "Aplicando as cores do tema atual"
if pgrep -x noctalia >/dev/null 2>&1; then
  atual=$(noctalia msg color-scheme-get 2>/dev/null || true)
  fonte=${atual%% *}; nome=${atual#* }
  noctalia msg config-reload >/dev/null 2>&1 || true
  [ -n "$atual" ] && noctalia msg color-scheme-set "$fonte" "$nome" >/dev/null 2>&1 || true
  sleep 2
  ok "tema: ${nome:-?}"
else
  aviso "o Noctalia não está rodando; as cores serão aplicadas quando ele abrir."
fi
python3 "$FF/scripts/pombagira.py" && ok "retrato pintado ($(wc -l < "$FF/logo/pombagira.ansi") linhas)"
if [ ! -f "$FF/config.jsonc" ] || grep -q '{{' "$FF/config.jsonc"; then aviso "o config ainda não foi gerado; troque de tema uma vez no Noctalia (ou rode de novo com ele aberto)."
else ok "config gerado"; fi

passo "Pronto!"
echo
fastfetch
fim "$ARG"
