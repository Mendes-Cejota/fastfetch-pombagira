# fastfetch-pombagira

Um fastfetch bonito com uma arte em pixel de **Pombagira**, com o vestido e os detalhes pintados nas **cores da sua distro**.

![Pombagira nas cores de cada distro](pombagira-por-distro.png)

## Instalar

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Mendes-Cejota/fastfetch-pombagira/main/instalar-fastfetch-pombagira.sh)"
```

Ou baixe o arquivo e rode:

```bash
bash instalar-fastfetch-pombagira.sh
```

O instalador:

- detecta a distro e escolhe as cores (Solus, Ubuntu, Fedora, openSUSE, NixOS, Arch, Debian, Mint, Pop!_OS, Manjaro, CachyOS e outras; as derivadas usam as cores da distro de origem);
- instala o fastfetch pelo gerenciador de pacotes da distro (ou baixa a versão oficial do GitHub);
- instala a FiraCode Nerd Font se você não tiver nenhuma Nerd Font;
- faz backup da sua config antiga;
- configura o fastfetch para abrir junto com o terminal (bash, zsh e fish).

## Opções

| Comando | O que faz |
|---|---|
| `--listar` | mostra as distros e as cores |
| `--distro fedora` | usa as cores de outra distro |
| `--sem-auto` | não abre o fastfetch sozinho no terminal |
| `--remover` | desinstala (o backup fica guardado) |

## O que aparece

Sistema (distro, kernel, tempo ligado, data de instalação, atualizações pendentes, pacotes, apps, últimos pacotes), tempo (hora e calendário da semana), hardware (CPU e GPU com temperatura, memória, disco, telas, som) e visual (desktop, tema, ícones, cursor, terminal, fonte, shell e música tocando).

Em janela larga aparece com a arte; em janela estreita, sem ela.

## Requisitos

Um terminal com suporte a cores de 24 bits (kitty, Alacritty, GNOME Terminal, Konsole, WezTerm e a maioria dos atuais).
