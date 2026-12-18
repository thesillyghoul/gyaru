## gyaru
Simple wrapper for everyday local dev commands.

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

| Command  | Description                 |
| -------- | --------------------------- |
| `build`  | Build an existing project   |
| `clone`  | Clone a git repository      |
| `code`   | Open a project in neovim    |
| `commit` | Stage and commit changes    |
| `help`   | Show available commands     |
| `init`   | Initialize a git repository |
| `list`   | List managed projects       |
| `new`    | Scaffold a new project      |
| `rm`     | Remove a project            |
| `run`    | Run the dev environment     |
| `status` | Show project status         |
| `sync`   | Synchronize dependencies    |
| `test`   | Run tests on a project      |
