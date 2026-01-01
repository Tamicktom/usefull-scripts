## usefull-scripts

Coleção de scripts pequenos para tarefas do dia a dia (Linux), focados em **limpeza do Docker** e **instalação/atualização de AppImages** com um comando no `PATH`.

## Scripts

### `clear-docker.sh`

Script interativo para limpar recursos do Docker.

- **Opção 1 (limpeza leve)**: remove containers/paradas, imagens não usadas, volumes não usados, redes não usadas e cache do builder.
- **Opção 2 (limpeza completa)**: tenta parar o Docker, remove *tudo* (incluindo volumes) e apaga diretórios de dados (`/var/lib/docker`, etc.).

#### Requisitos

- `docker`
- `systemctl` (para a opção completa)
- permissões de `sudo` (para a opção completa)

#### Uso

```bash
chmod +x clear-docker.sh
./clear-docker.sh
```

> **Atenção**: a opção **2** é destrutiva e pode apagar imagens, volumes e dados de containers permanentemente.

### `install-appimage.sh`

Instala (ou atualiza) um arquivo `.AppImage` em um diretório padrão e cria um **wrapper** com um nome de comando.

- Se rodar como **root**:
  - AppImage em `/opt/appimages/<cmd>.AppImage`
  - comando em `/usr/local/bin/<cmd>`
- Se rodar como **usuário**:
  - AppImage em `~/.local/appimages/<cmd>.AppImage`
  - comando em `~/.local/bin/<cmd>`

O wrapper executa o AppImage em **background** (via `nohup`) para liberar o terminal.

#### Requisitos

- `bash`
- `readlink` (se não existir, o script usa `python3` como fallback para resolver caminho absoluto)

#### Uso

```bash
chmod +x install-appimage.sh
./install-appimage.sh /caminho/para/App.AppImage nome-do-comando
```

Exemplo:

```bash
./install-appimage.sh ~/Downloads/VSCode.AppImage code
```

Se você instalar como usuário e `~/.local/bin` não estiver no seu `PATH`, o script imprime o export para adicionar no `~/.zshrc` ou `~/.bashrc`.

## Notas

- Alguns scripts são **interativos** (pedem confirmação no terminal).
- Leia o conteúdo do script antes de rodar, principalmente para rotinas destrutivas.

## Contribuição

PRs e sugestões são bem-vindos: melhorias de segurança, flags não-interativas, validações e documentação.

