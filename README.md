# GitHub Codespaces template

This folder now contains a starter devcontainer for Python and React development with:

- Python 3.13
- Node.js LTS and npm for React/Vite projects
- zsh and tmux
- Neovim in the terminal

## Use with GitHub Codespaces

1. Open this repository in GitHub Codespaces.
2. Wait for the container to build.
3. Start coding in a shell with zsh, tmux, and Neovim available.

## Local Docker usage

You can also run the environment locally with Docker Compose:

```bash
docker compose up -d --build
``` 

Then connect to the container shell with:

```bash
docker compose exec dev zsh
```
