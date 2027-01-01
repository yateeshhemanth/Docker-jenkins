# Docker-jenkins

My first go at Jenkins in Docker, from April 2023. It builds a Jenkins image with the Docker CLI and the Blue Ocean plugins, and has a small pipeline for a Python "hello" app.

It's old now. The base image is `jenkins/jenkins:2.332.3-jdk11` and the plugins are pinned to versions from that time, so treat it as a learning project rather than something to run as-is.

## What's here

- `Dockerfile` - Jenkins 2.332.3 with `docker-ce-cli`, Blue Ocean 1.25.3 and Docker Workflow 1.28.
- `Jenkinsfile` - pipeline with Build, Test and Deliver stages. It runs on an agent labelled `docker-agent-python` and polls SCM every minute.
- `Jenkinsfile.template` - the empty skeleton the Jenkinsfile started from.
- `myapp/hello.py` - greets a name using the `fire` CLI library. `myapp/requirements.txt` pins `fire==0.4.0`.
- `helloworld.py` - prints "Hello world". Nothing uses it.

## Running Jenkins

```bash
make build
make run
make password   # initial admin password
```

Then open http://localhost:8080. Without make it's the usual:

```bash
docker build -t myjenkins-blueocean:2.332.3-1 .
docker network create jenkins
docker run --name jenkins-blueocean --restart=on-failure --detach \
  --network jenkins \
  --volume jenkins-data:/var/jenkins_home \
  --publish 8080:8080 --publish 50000:50000 \
  myjenkins-blueocean:2.332.3-1
```

## The pipeline

1. **Build** runs `pip install -r requirements.txt` in `myapp/`.
2. **Test** runs `python3 hello.py` and `python3 hello.py --name=Brad`. It checks that the script runs, not the output.
3. **Deliver** only echoes a message. Nothing gets deployed.

The agent needs Python 3 and pip. The original notes used the image `devopsjourney1/myjenkinsagents:python` for this, from the tutorial I followed.

To try the app without Jenkins:

```bash
make app
```

## Tests

```bash
pip install -r myapp/requirements.txt pytest
pytest -q                      # checks the greetings from myapp/hello.py
bash tests/smoke_image.sh      # builds the image, starts Jenkins and checks it answers on :8080
```

CI runs both.

## Notes

- `fire==0.4.0` imports the `pipes` module, which was removed in Python 3.13. Use Python 3.12 or older for the agent, or bump `fire`.
- The pipeline calls `pip`, not `pip3`. On agents where `pip` isn't on PATH the Build stage fails.
- Polling SCM every minute is fine for a demo but noisy on a real repo. A webhook would be better.
- The image stopped building in 2026. `security.debian.org` no longer has the bullseye package versions the base image asks for, and the plugin install pulled dependency versions that need a newer Jenkins. The Dockerfile now installs from `archive.debian.org` and passes `--latest false` to `jenkins-plugin-cli`, so dependencies stay at versions that work with 2.332.3.
- The old README had steps for letting Jenkins reach Docker through a socat container and the host socket. I left those out here; mounting the Docker socket into a container gives it control of the host.

## TODO

- Move to a current Jenkins LTS image and check the plugins still install.
- Make the Test stage actually assert the greeting.
