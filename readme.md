# Docker and Jenkins CI/CD

An early learning project that builds a Jenkins container image and defines a sample Jenkins pipeline for a Python application.

> This project uses Jenkins 2.332.3 and old plugins and repository settings. It is intended for local learning; the original build may need updates to work with current Jenkins or package repositories.

## Files

| File | Purpose |
| --- | --- |
| `Dockerfile` | Builds Jenkins with the Docker CLI, Blue Ocean, and Docker Workflow plugins. |
| `Jenkinsfile` | Defines the sample pipeline for an agent labelled `docker-agent-python`. |
| `Jenkinsfile.template` | A placeholder pipeline template. Its Test stage has unterminated quoting and must be fixed before use. |
| `myapp/` | A small Python greeting program using `fire`, with its dependency listed in `requirements.txt`. |
| `helloworld.py` | Prints a hello-world message. |

## Pipeline

The `Jenkinsfile` polls SCM every minute and runs three stages:

1. **Build:** installs the dependencies in `myapp/requirements.txt`.
2. **Test:** runs `myapp/hello.py` with the default greeting and with `--name=Brad`.
3. **Deliver:** prints placeholder messages; it does not deploy the application.

## Build and run

```bash
docker build -t myjenkins-blueocean:2.332.3-1 .
docker network create jenkins

docker run --name jenkins-blueocean --restart=on-failure --detach \
  --network jenkins \
  --volume jenkins-data:/var/jenkins_home \
  --publish 8080:8080 --publish 50000:50000 \
  myjenkins-blueocean:2.332.3-1

docker exec jenkins-blueocean cat /var/jenkins_home/secrets/initialAdminPassword
```

Open http://localhost:8080 to complete the Jenkins setup.

## Agent

The original setup referred to an agent image named `devopsjourney1/myjenkinsagents:python`. Any Jenkins agent labelled `docker-agent-python` with Python 3 and pip installed can run the sample pipeline.

> Warning: exposing the host Docker socket to a container gives that container privileged access to the Docker host. If you use a Docker socket relay for local testing, keep it bound to localhost.

## References

- [Jenkins Docker installation guide](https://www.jenkins.io/doc/book/installing/docker/)
- [Connecting Jenkins to a Docker host](https://stackoverflow.com/questions/47709208/how-to-find-docker-host-uri-to-be-used-in-jenkins-docker-plugin)
