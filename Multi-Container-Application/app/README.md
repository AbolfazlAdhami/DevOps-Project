# Todo API + Docker Compose deployment

Unauthenticated JSON todo API built with Express and Mongoose. MongoDB persists data in the named `mongo_data` volume.

## Run locally

Requirements: Docker with the Compose plugin. From this directory:

```sh
docker compose up --build -d
curl http://localhost:3000/health
curl -X POST http://localhost:3000/todos -H 'Content-Type: application/json' -d '{"title":"Try the API"}'
curl http://localhost:3000/todos
```

CRUD routes: `GET/POST /todos` and `GET/PUT/DELETE /todos/:id`. Stop with `docker compose down`; data remains in `mongo_data`. To permanently delete it use `docker compose down -v`.

For local Node development, use Node 24, `npm ci`, set `MONGODB_URI=mongodb://127.0.0.1:27017/todo_db`, then `npm run dev`. Run checks with `npm test`.

## Production and reverse proxy

The production overlay publishes Nginx on port 80 and keeps the API and MongoDB private to the Compose network:

```sh
API_IMAGE=your-dockerhub-user/todo-api:latest docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d
```

The included Nginx configuration is HTTP-only. Point your domain DNS at the server and add TLS (for example with Let's Encrypt) before relying on it for public traffic.

## DigitalOcean provisioning (Terraform)

1. Install Terraform, set `export DIGITALOCEAN_TOKEN=...`, and ensure your SSH public key exists in DigitalOcean.
2. In `terraform/`, copy `terraform.tfvars.example` to `terraform.tfvars`, set the SSH key name and restrict `ssh_source_addresses` to your IP.
3. Run `terraform init && terraform apply`. The output is the droplet IP; Terraform writes `ansible/inventory.ini` (ignored by Git).
4. Configure the host: `ansible-galaxy collection install community.docker`, then from the repository root run `ansible-playbook -i ansible/inventory.ini ansible/playbook.yml`.

## CI/CD (GitHub Actions)

Push to `main` to test, build and push the API image, then deploy over SSH. Configure repository secrets: `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN` (a Docker Hub access token), `SERVER_HOST` (droplet IP), and `DEPLOY_SSH_KEY` (private key authorized on the host). Provision and configure the host once with Terraform and Ansible first. Make sure `/opt/todo-api` is writable by the SSH deployment user or use root for the sample setup. Workflow files expect this repository root to be the Node app root.

## API response shape

Successful reads and writes return `{ "success": true, "data": ... }`; list responses include `count`. Invalid IDs return 400, missing todos return 404, and validation errors return 400.