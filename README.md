# LeveOS — distro leve para PCs antigos (visual Linux Mint, roda .deb)

Base: **Debian 12 (bookworm) 32 bits** + **XFCE** com tema **Mint-Y** (painel embaixo, menu Whisker).
Feita para PCs com ~2 GB de RAM: sem compositor, sem recomendados, com **zram** (RAM comprimida).
Aceita **.deb** de verdade (`dpkg`, `apt`, `gdebi` com duplo clique, `synaptic`).

## Como compilar no GitHub
1. Crie um repositório no GitHub e envie **todos** estes arquivos (mantendo as pastas, inclusive `.github`).
2. Aba **Actions** → **Build ISO** → **Run workflow**.
3. Espere (≈ 30–60 min). Ao terminar, abra a execução e baixe **leveos-iso** em *Artifacts*.
4. Se der erro, baixe o artifact **build-log** e mande o final do arquivo.

Para publicar em *Releases*: crie uma tag, ex.: `git tag v0.1 && git push --tags`.

## Gravar e testar
- Teste antes no VirtualBox: Linux Debian 32 bits, 2 GB de RAM, **sem EFI**.
- Pendrive: Rufus (modo **DD**) ou balenaEtcher.
- Login automático no live: usuário `user`, senha `live` (sudo sem senha).

## Personalizar
- Programas: `overlay/package-lists/leveos.list.chroot` (um pacote por linha).
- Visual/painel: `overlay/includes.chroot/etc/skel/.config/xfce4/...`
- Tema Mint: `overlay/hooks/live/0100-mint-theme.hook.chroot`
- Sem instalador gráfico: rode o build com `INSTALLER=0`.

## Limites
- Só **.deb i386** (32 bits). .deb de 64 bits (amd64) não roda.
- Bibliotecas são as do Debian 12: apps muito novos podem exigir versões mais recentes.
- Precisa de CPU **i686** (Pentium Pro/Pentium III/Athlon XP ou mais novo). Não roda em 486/Pentium 1.
- Não use o nome "Linux Mint" na distro (marca registrada).
