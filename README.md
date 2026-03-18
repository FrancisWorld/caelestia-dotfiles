# caelestia-dotfiles

Snapshot do meu setup atual com Caelestia no Hyprland.

## Estrutura

- `quickshell/caelestia/`: shell principal ativa
- `quickshell/overview/`: overview usado junto com o shell
- `hypr/`: config ativa do Hyprland
- `caelestia/shell.json`: preferências persistidas do shell
- `systemd/user/caelestia-shell.service`: boot do shell via systemd user
- `applications/`: overrides locais de desktop entries

## Restore rápido

```bash
rsync -a hypr/ ~/.config/hypr/
rsync -a quickshell/ ~/.config/quickshell/
rsync -a caelestia/ ~/.config/caelestia/
rsync -a systemd/user/ ~/.config/systemd/user/
rsync -a applications/ ~/.local/share/applications/
systemctl --user daemon-reload
systemctl --user restart caelestia-shell.service
hyprctl reload
```

## Notas

- `~/.config/hypr` aponta para `~/.local/share/caelestia/hypr` neste sistema.
- O repo foi recriado para focar no Caelestia ativo e não no legado do `ii`.
