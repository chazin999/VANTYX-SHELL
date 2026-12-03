# VANTYX

<p align="center"><img src="assets/vantyx-logo.svg" alt="Logo do VANTYX" width="180"></p>

VANTYX é uma shell de desktop para Wayland, escrita em QML sobre Quickshell. O repositório contém superfícies Wayland executáveis.

Umbriel e Niri são os compositores-alvo. A shell roda sobre eles e usa layer-shell para desenhar painéis. O compositor continua responsável por janelas, layouts, workspaces, entrada e telas.

## Instalação

Instale com:

```sh
curl -fsSL https://raw.githubusercontent.com/chazin999/VANTYX-SHELL/main/install.sh | bash
```

O instalador instala Quickshell quando houver pacote suportado, coloca a shell em `~/.config/quickshell/vantyx`, habilita um serviço de sessão do usuário e inclui o IRIS da família. Para pular a instalação de dependências do sistema:

```sh
curl -fsSL https://raw.githubusercontent.com/chazin999/VANTYX-SHELL/main/install.sh | bash -s -- --no-deps
```

Para iniciar ou diagnosticar:

```sh
vantyx start
vantyx doctor
```

O script usa os pacotes Quickshell oficiais/AUR para Arch, COPR para Fedora, PPA para Ubuntu, e pacote `quickshell` para Debian testing/unstable. Outras distribuições precisam instalar Quickshell manualmente. [Guia de instalação do Quickshell](https://quickshell.org/docs/v0.3.2/guide/install-setup/).

## Integração com compositores

O instalador habilita `vantyx.service` para sessões que ativam `graphical-session.target`. Exemplos de autostart e atalhos ficam em `integrations/`.

Niri pode incluir `integrations/niri-vantyx.kdl` no `config.kdl`; isso inicia a shell e liga `Super+Espaço` ao launcher e `Super+Vírgula` às configurações. Os atalhos usam `qs ipc`, ferramenta de controle IPC do Quickshell.

No Umbriel, mescle `integrations/umbriel-vantyx.toml` às tabelas existentes. A lista de `general.autostart` e os atalhos não devem substituir entradas pessoais já configuradas.

## Componentes executáveis desta versão

- Barra superior em cada monitor, relógio e ações da sessão.
- Launcher de aplicativos baseado nos arquivos `.desktop` instalados.
- Painel de configurações com salvamento de layout, teclado, idioma e terminal em `~/.config/vantyx/config.json`.
- Detecção da sessão Umbriel/Niri e ação de overview por IPC.
- Central de controle para Wi-Fi, Bluetooth, notificações, luz noturna, volume, brilho, perfis de energia e ações da sessão.
- Histórico de notificações, pop-ups via serviço de notificações do Quickshell e dock de aplicativos.
- Tema compartilhado com paleta configurável em `~/.config/vantyx/colors.json` e exemplo em `assets/colors.example.json`.
- Integração de instalação do IRIS, que continua rodando dentro do terminal e também funciona em SSH, tmux e TTY.

A instalação do IRIS usa o instalador oficial. Ative sugestões na shell interativa com `iris setup` ou siga a seção de instalação do [IRIS](https://github.com/versenilvis/IRIS).

A central de controle usa `nmcli`, `bluetoothctl`, `dunstctl`, `wlsunset`, `wpctl`, `brightnessctl` e `powerprofilesctl`, conforme os recursos disponíveis no sistema. A ausência de um comando afeta apenas o controle correspondente.

## Bloqueio de tela

`LockScreen.qml` usa `WlSessionLock` e autenticação PAM. Ele fica fora da inicialização padrão até que o serviço PAM `vantyx-lock` seja revisado para a distribuição e instalado manualmente. O exemplo em `integrations/pam.d/vantyx-lock` não é instalado pelo script; não copie configurações PAM sem conferir a pilha local. Não há comando IPC para desbloquear sem autenticação.

## Desenvolvimento

```sh
quickshell --path .
```

O Quickshell recarrega QML ao salvar. Configuração do usuário fica em `~/.config/vantyx/`; os arquivos da shell ficam separados em `~/.config/quickshell/vantyx/`.

## Referências e licenças

- [iNiR](https://github.com/snowarch/iNiR) inspirou as famílias de painel e a integração Wayland.
- [Noctalia](https://github.com/noctalia-dev/noctalia) e [Umbriel](https://github.com/noctalia-dev/umbriel) definem outra referência de shell e compositor.
- [IRIS](https://github.com/versenilvis/IRIS) é instalado como componente separado; seu upstream usa licença 0BSD.
- [Quickshell](https://quickshell.org/) fornece o runtime QML da shell.

VANTYX não incorpora código ou imagens dos projetos de referência. Consulte cada licença antes de reutilizar arquivos externos.
