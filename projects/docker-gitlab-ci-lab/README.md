# Docker + GitLab CI Lab

Run a local GitLab Community Edition server and GitLab Runner with Docker Compose, then use a small project pipeline to prove that GitLab can schedule and complete CI jobs.

## Resource warning

Self-managed GitLab is a substantial service. This lab's startup script requires Docker to report at least **8 GiB** of memory before it starts or pulls GitLab. More capacity is preferable when GitLab and CI jobs run together. The current development environment reported about **3.8 GiB** available to Docker, so the preflight intentionally blocks here. Increase Docker Desktop's memory allocation (and ensure the host has enough RAM) before attempting startup. This is a guardrail, not a promise that every workload will run well.

The initial GitLab image is large and first boot can take a while. With weak internet, wait for a stable connection before pulling. No images are pulled by validation or preflight.

## Start the lab

```sh
cd /Users/abolfazl/DevOps-Project/projects/docker-gitlab-ci-lab
bash scripts/start.sh
```

GitLab is published only on localhost at <http://127.0.0.1:8080>. Allow several minutes for first-time initialization. Check readiness with:

```sh
docker compose exec gitlab gitlab-ctl status
docker compose logs -f gitlab
```

Get the initial `root` password (available for the first 24 hours unless changed):

```sh
docker compose exec gitlab grep 'Password:' /etc/gitlab/initial_root_password
```

Log in, change the initial password, and create a blank project named `ci-smoke-test`.

## Register the runner

In GitLab, open **Admin → CI/CD → Runners**, create a project runner for `ci-smoke-test`, and copy its runner authentication token. Do not commit or paste the token into repository files. Register it interactively inside the runner container:

```sh
docker compose exec runner gitlab-runner register \
  --url http://gitlab \
  --token '<paste-runner-authentication-token>' \
  --executor docker \
  --docker-image alpine:3.21 \
  --template-config /etc/gitlab-runner/config-template.toml \
  --description docker-gitlab-ci-lab
```

The runner uses the Compose network to reach GitLab and the Docker-in-Docker service. The template enables privileged mode for the DinD service. Privileged CI containers weaken isolation and can expose the host to privilege escalation; the runner also mounts the host Docker socket. Keep this runner dedicated to this trusted local lab and do not run untrusted projects or code on it.

## Run the example pipeline

Push this directory's `example-app/` contents to the GitLab project (or add the files to a clone of that project):

```sh
cd example-app
git init
git add .
git commit -m "Add GitLab CI smoke test"
git branch -M main
git remote add origin http://127.0.0.1:8080/<namespace>/ci-smoke-test.git
git push -u origin main
```

Replace `<namespace>` with the namespace shown by GitLab. The pipeline runs two lightweight jobs: a shell check, then a local Nginx image build and HTTP smoke test using Docker-in-Docker. The job's service is reachable as `docker`; no registry push or credentials are needed.

## Stop and clean up

```sh
cd /Users/abolfazl/DevOps-Project/projects/docker-gitlab-ci-lab
docker compose down             # preserve GitLab and runner data
docker compose down -v          # permanently delete all lab data
```

**Warning:** `docker compose down -v` deletes the local GitLab repositories, configuration, and runner registration. Back up anything you want to keep first.

## Layout

```text
docker-gitlab-ci-lab/
├── docker-compose.yml
├── example-app/
│   ├── .gitlab-ci.yml
│   ├── Dockerfile
│   └── index.html
└── scripts/start.sh
```