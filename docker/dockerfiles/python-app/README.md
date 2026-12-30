# Python Random Number App (Docker)

A small Python script, run in a Docker container, that asks for a minimum and maximum number and prints a random integer between them (both included).

## Files

| File         | Purpose                             |
| ------------ | ----------------------------------- |
| `rng.py`     | The random number script            |
| `Dockerfile` | Instructions for building the image |

### rng.py

```python
from random import randint

min_number = int(input('Please enter the min number: '))
max_number = int(input('Please enter the max number: '))

if (max_number < min_number):
  print('Invalid input - shutting down...')
else:
  rnd_number = randint(min_number, max_number)
  print(rnd_number)
```

### Dockerfile

```dockerfile
FROM python

WORKDIR /app

COPY . /app/

CMD [ "python","rng.py" ]
```

## Quick start

Run these from the project folder:

```bash
docker build -t python-app .
docker run -it --rm python-app
```

- `-t python-app` names the image.
- `-it` lets you type input into the container.
- `--rm` removes the container when it exits.

## Cleanup

```bash
docker ps -a                  # list all containers
docker stop <container_id>    # stop a running container
docker rm <container_id>      # remove a stopped container
docker rm -f <container_id>   # force stop and remove
docker rmi python-app         # remove the image
```

## Troubleshooting

| Problem                                                                       | Likely cause                                                                 | Fix                                                   |
| ----------------------------------------------------------------------------- | ---------------------------------------------------------------------------- | ----------------------------------------------------- |
| `Unable to find image 'python-app:latest' locally`, then `pull access denied` | The image isn't built locally                                                | Run `docker build -t python-app .`                    |
| `Exited (1)`                                                                  | The script hit an error, such as no input (run without `-i`) or a non-number | Check `docker logs <container_id>` and run with `-it` |
| `Exited (130)`                                                                | The script was usually interrupted with Ctrl+C                               | Run it again                                          |
