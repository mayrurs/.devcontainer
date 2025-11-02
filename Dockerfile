FROM nvidia/cuda:13.0.1-runtime-ubuntu24.04

ENV DEBIAN_FRONTEND=noninteractive \
    HOME=/home \
    PIP_NO_CACHE_DIR=1

# Essentials + build tools for nvim-treesitter
RUN apt-get update && apt-get install -y --no-install-recommends \
      git zsh curl ca-certificates xz-utils openssh-client \
      build-essential cmake ninja-build pkg-config \
      unzip ripgrep fd-find \
  && ln -sf /usr/bin/fdfind /usr/local/bin/fd \
  && rm -rf /var/lib/apt/lists/*

# ---- Install Neovim (latest x86_64 release) ----
RUN set -eux; \
    curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz; \
    rm -rf /opt/nvim-linux-x86_64; \
    tar -C /opt -xzf nvim-linux-x86_64.tar.gz; \
    ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim; \
    nvim --version | head -n 1

# Install uv (Astral's fast Python tool)
RUN curl -LsSf https://astral.sh/uv/install.sh | sh
ENV PATH="/home/.local/bin:${PATH}"

# ---- Install Node + npm directly (latest LTS x86_64) ----
ENV NODE_VERSION=22.11.0
RUN set -eux; \
    curl -fsSLO "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz"; \
    tar -xJf "node-v${NODE_VERSION}-linux-x64.tar.xz" -C /usr/local --strip-components=1; \
    rm "node-v${NODE_VERSION}-linux-x64.tar.xz"; \
    node -v; npm -v

# Minimal ubuntu user
ARG USER=ubuntu
ARG UID=1000

# create user (or reuse if present)
RUN set -eux; \
    getent group "${USER}" >/dev/null || groupadd "${USER}"; \
    id -u "${USER}" >/dev/null 2>&1 || useradd -m -d /home -s /bin/zsh -u "${UID}" -g "${USER}" "${USER}"; \
    # ensure the directory exists and is owned by ubuntu
    mkdir -p /home && chown -R ${UID}:${UID} /home

USER ${USER}
WORKDIR /home

RUN mkdir -p /home/.ssh && chmod 700 /home/.ssh

# ---- Install Oh My Zsh (framework only, user keeps own configs) ----
RUN git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git /home/.oh-my-zsh && \ 
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git /home/.oh-my-zsh/custom/themes/powerlevel10k

# --- Clone your public dotfiles + LazyVim ---
ARG DOTFILES_REPO_URL="https://github.com/mayrurs/dotfiles.git"
ARG LAZYVIM_REPO_URL="https://github.com/mayrurs/lazy-vim.git"

# --- Fetch public dotfiles + LazyVim via tarballs (no git auth needed) ---
# Set these to your actual repo paths and branches
ARG DOTFILES_REPO="mayrurs/.dotfiles"
ARG DOTFILES_REF="main"         
ARG LAZYVIM_REPO="mayrurs/lazy-vim"
ARG LAZYVIM_REF="main"         

RUN set -eux; \
    curl -L "https://codeload.github.com/${DOTFILES_REPO}/tar.gz/refs/heads/${DOTFILES_REF}" -o /tmp/dotfiles.tar.gz; \
    mkdir -p /home/repos/.dotfile; \
    tar -xzf /tmp/dotfiles.tar.gz -C /home/repos/.dotfile --strip-components=1; \
    rm -f /tmp/dotfiles.tar.gz; \
    ln -sf /home/repos/.dotfile/.zshrc /home/.zshrc; \
    ln -sf /home/repos/.dotfile/.tmux.conf /home/.tmux.conf || true; \
    ln -sf /home/repos/.dotfile/.p10k.zsh /home/.p10k.zsh || true

# LazyVim -> /home/repos/lazyvim, then link to ~/.config/nvim
RUN set -eux; \
    curl -L "https://codeload.github.com/${LAZYVIM_REPO}/tar.gz/refs/heads/${LAZYVIM_REF}" -o /tmp/lazyvim.tar.gz; \
    mkdir -p /home/repos/lazyvim /home/.config; \
    tar -xzf /tmp/lazyvim.tar.gz -C /home/repos/lazyvim --strip-components=1; \
    rm -f /tmp/lazyvim.tar.gz; \
    ln -sf /home/repos/lazyvim /home/.config/nvim

# Default shell
CMD ["zsh", "-l"]

