# DevOps Projects and Learning Notes

A hands-on workspace for learning DevOps tools and practices through topic-based notes and practical projects. The repository is organized into **tool/topic directories** and a separate **projects directory** for complete exercises.

## Repository structure

### Topics

| Directory | Focus |
|---|---|
| [`ansible/`](ansible/) | Configuration management and automation |
| [`argocd/`](argocd/) | GitOps continuous delivery |
| [`bash/`](bash/) | Shell scripting and automation |
| [`ceph/`](ceph/) | Distributed storage |
| [`doc/`](doc/) | Guides, notes, and references |
| [`docker/`](docker/) | Containers and Docker Compose |
| [`gitlab/`](gitlab/) | GitLab CI/CD |
| [`images/`](images/) | Diagrams and supporting images |
| [`keepalived/`](keepalived/) | High availability and virtual IPs |
| [`kubernetes/`](kubernetes/) | Container orchestration |
| [`linux/`](linux/) | Linux administration |
| [`minio/`](minio/) | Object storage |
| [`nexus/`](nexus/) | Artifact repositories |
| [`observability/`](observability/) | Metrics, logs, and monitoring |
| [`openstack/`](openstack/) | Private cloud infrastructure |
| [`terraform/`](terraform/) | Infrastructure as Code |
| [`vagrant/`](vagrant/) | Local virtual machine labs |
| [`vault/`](vault/) | Secrets management |
| [`web-service/`](web-service/) | Web service examples |

### Projects

Complete project exercises live under [`projects/`](projects/):

- [Analyze Log Detector](projects/Analyze-Log-Detector/) — Nginx access-log analysis scripts.
- [Basic Dockerfile](projects/Basic%20Dockerfile/README.md) — introductory Docker image exercise.
- [Multi-Container Application](projects/Multi-Container-Application/Readme.md) — Todo API deployed with Compose, with Terraform, Ansible, and CI/CD examples.
- [Packer + Vagrant Web Server](projects/packer-vagrant-webserver/README.md) — build a reusable Nginx VM image with Packer and run it locally with Vagrant.
- [Server Performance Stats](projects/Server%20Performance%20Stats/README.md) — Bash server metrics report.

### Separate learning material

- [Quera Bootcamp](Quera-Bootcamp/) — weekly exercises and evidence, kept separate from the projects and topic directories.

## Suggested learning path

Start with [Linux](linux/) and [Bash](bash/), then practice [Docker](docker/) and [Ansible](ansible/). Continue with [Terraform](terraform/), [Kubernetes](kubernetes/), CI/CD, and [observability](observability/). Use the projects as hands-on practice alongside the topic notes.

## Safe practice

- Read each project's instructions before running commands. Cloud infrastructure exercises can incur charges.
- Never commit credentials, private keys, real `.env` files, Terraform state, or sensitive logs.
- Validate automation before applying it to remote systems; for Ansible, use syntax checks and `--check --diff` where supported.
- Keep examples sanitized and document prerequisites, run commands, and verification steps in each project README.
