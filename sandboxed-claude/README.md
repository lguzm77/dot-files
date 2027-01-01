# sandboxed-claude

A container running a T3 Code server with Claude Code, so the T3 desktop app
can drive Claude without giving it access to this Mac. Not a stow package:
nothing here is linked into `$HOME`.

The desktop app pairs with the container as a remote environment. Claude's
tool calls, T3 terminals, git, and file access all happen inside the container.
The Mac only exposes a WebSocket on `127.0.0.1:3873`.

## What the container can and cannot reach

- **No host files.** Repositories are cloned into the `workspace` volume. No
  host directory, `~/.ssh`, `~/.claude`, `~/.gitconfig`, or Docker socket is
  mounted.
- **No root.** It runs as `node` (uid 1000) with every capability dropped,
  `no-new-privileges`, and no `sudo` installed. The `t3` and `claude` binaries
  are root-owned, so the agent cannot replace them.
- **Loopback only.** The port is published on `127.0.0.1`, so other machines
  on your network cannot reach it.
- **Open outbound network.** The container can reach the internet, so anything
  inside it (your Claude login, a GitHub token, repo contents) could be sent
  out. Limit the GitHub token to the repos you clone here.

## First run

```zsh
cd ~/dot-files/sandboxed-claude
docker compose up -d --build
```

If `docker` cannot find `docker-credential-desktop`, put Docker Desktop's
helpers on `PATH` for the command:
`PATH="/Applications/Docker.app/Contents/Resources/bin:$PATH" docker compose up -d --build`.

### Pair the desktop app

```zsh
docker compose exec sandbox t3 pair --label laptop
```

It prints a token and a pairing URL built on the container's internal address
(`http://172.x.x.x:3773`). From the Mac, use `http://127.0.0.1:3873` instead:
add a remote environment in the desktop app with that address and the token,
or open `http://127.0.0.1:3873/pair#token=<token>`. Tokens expire after 5
minutes. The server also prints one on every start (`docker compose logs`).

### Log in to Claude

In a T3 terminal on the sandbox environment, or from the Mac:

```zsh
docker compose exec sandbox claude
```

Run `/login` and follow the link. The login is saved in the `home` volume.

### Give it GitHub access

Create a fine-grained personal access token scoped to only the repositories
the sandbox should touch, then:

```zsh
docker compose exec sandbox gh auth login --with-token   # paste, then Ctrl-D
docker compose exec sandbox gh auth setup-git
docker compose exec sandbox git config --global user.name "Your Name"
docker compose exec sandbox git config --global user.email "you@example.com"
docker compose exec sandbox git clone https://github.com/<owner>/<repo> /workspace/<repo>
```

Then add `/workspace/<repo>` as a project in the sandbox environment.

## Day to day

```zsh
docker compose up -d        # start
docker compose down         # stop; volumes are kept
docker compose logs -f      # server output
docker compose exec sandbox bash
```

## Upgrading

Keep the container's T3 version equal to the desktop app's (T3 Code > About).
Bump `T3_VERSION`, and `CLAUDE_CODE_VERSION` if wanted, in the `Dockerfile`,
then `docker compose up -d --build`. The build checks the T3 release archive
against the release's `SHA256SUMS`. Claude Code's auto-updater is off because
it cannot write its root-owned install.

## Starting over

`docker compose down -v` deletes both volumes: the Claude login, T3 pairings and
state, the GitHub token, and every cloned repository with unpushed work.
