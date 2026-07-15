## gyaru
A small abstraction layer for common local development commands.

### Setup
1. Configure Commands
```bash
nvim main.sh
```

2. Install Tool
```bash
sudo cp main.sh /usr/local/bin/gyaru
```

### Usage
```text
gyaru <command> [options] <project> [arguments]
```

| Command | Description                 |
|---------|-----------------------------|
| `build` | Build an existing project   |
| `clone` | Clone a Git repository      |
| `code`  | Open a project in Neovim    |
| `init`  | Initialize a Git repository |
| `new`   | Scaffold a new project      |
| `run`   | Run the dev environment     |
| `sync`  | Synchronize dependencies    |
