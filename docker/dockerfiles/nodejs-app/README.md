# Dockerized Node.js Web App
 
A small Express app that shows a course goal and lets you change it, running in Docker.
 
## Requirements
 
- Docker (Docker Desktop on macOS)
 
## Project structure
 
```
nodejs-app/
├── server.js
├── package.json
├── Dockerfile
├── .dockerignore
└── public/
    └── styles.css
```
 
## Dockerfile
 
```dockerfile
FROM node:22
WORKDIR /app
COPY package.json .
RUN npm install
COPY . .
EXPOSE 80
CMD ["node", "server.js"]
```
 
## .dockerignore
 
```
node_modules
.git
.env
```
 
## Build and run
 
```bash
docker build -t my-node-app .
docker run -d -p 8080:80 --name node-web my-node-app
```
 
Open http://localhost:8080.
 
The app listens on port 80 inside the container. `-p 8080:80` maps port 8080 on your machine to it. `EXPOSE` only documents the port.
 
## Update after code changes
 
```bash
docker build -t my-node-app .
docker rm -f node-web
docker run -d -p 8080:80 --name node-web my-node-app
```
 
## Development mode (no rebuild)
 
```bash
docker rm -f node-web
docker run -d -p 8080:80 --name node-web \
  -v "$(pwd)":/app \
  -v /app/node_modules \
  my-node-app node --watch server.js
```
 
Rebuild after adding or updating packages, and remove the old container with `docker rm -f -v node-web`.
 
## Useful commands
 
| Command | Purpose |
| --- | --- |
| `docker ps -a` | List containers |
| `docker logs node-web` | Show app output |
| `docker stop node-web` | Stop the container |
| `docker start node-web` | Start it again |
| `docker rm -f node-web` | Remove the container |
| `docker rmi my-node-app` | Remove the image |
 
## Troubleshooting
 
- **`Connection reset by peer`:** check that the container port in `-p` matches `app.listen()` (80 here).
- **`port is already allocated`:** use another host port, such as `-p 3000:80`.
- **Slow first build:** the base image is being downloaded. Later builds use the cache.
 
## Notes
 
- The goal is kept in memory and resets when the app restarts.
- User input is not escaped (XSS risk), so use this for local practice only.
 