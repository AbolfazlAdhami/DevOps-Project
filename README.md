# 🚀 DevOps Projects

A collection of DevOps and Linux scripting projects built while working through
the [roadmap.sh](https://roadmap.sh/devops/projects) DevOps project track.

Each project lives in its own directory with dedicated documentation.

## 📚 Projects

| # | Project | Description | Tech | Status |
|---|---------|-------------|------|--------|
| 1 | [Server Performance Stats](./server-stats) | Analyse CPU, memory, disk usage and top processes | Bash | ✅ Done |
| 2 | [Log Archive](./log-archive) | Compress and rotate logs with timestamped archives | Bash, cron | 🚧 WIP |
| 3 | [Nginx Log Analyser](./nginx-log-analyser) | Parse nginx access logs for top IPs and status codes | Bash, awk | ⬜ Todo |

## 🛠️ Requirements

- Linux (or macOS for development)
- Bash 4+
- Standard GNU utilities: `awk`, `sed`, `grep`, `ps`, `df`, `free`

## 🚀 Running a Project

```bash
git clone https://github.com/AbolfazlAdhami/DevOps-Project.git
cd DevOps-Project/server-stats
chmod +x server-stats.sh
./server-stats.sh
```

See each project's README for specific usage and options.

## ➕ Creating a New Project

```bash
./scripts/new-project.sh my-new-project
```

## 📁 Repository Layout

```
├── <project-name>/
│   ├── README.md      # project-specific docs
│   └── <script>.sh
└── scripts/           # repo helper tools
```

## 📄 License

MIT