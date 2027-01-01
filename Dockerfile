FROM jenkins/jenkins:2.332.3-jdk11
USER root
# the bullseye image is old enough that security.debian.org has dropped the
# package versions it lists, so use the archive mirror instead
RUN sed -i -e "s|deb.debian.org|archive.debian.org|g" -e "s|security.debian.org|archive.debian.org|g" /etc/apt/sources.list \
  && apt-get -o Acquire::Check-Valid-Until=false update && apt-get install -y lsb-release
RUN curl -fsSLo /usr/share/keyrings/docker-archive-keyring.asc \
  https://download.docker.com/linux/debian/gpg
RUN echo "deb [arch=$(dpkg --print-architecture) \
  signed-by=/usr/share/keyrings/docker-archive-keyring.asc] \
  https://download.docker.com/linux/debian \
  $(lsb_release -cs) stable" > /etc/apt/sources.list.d/docker.list
RUN apt-get update && apt-get install -y docker-ce-cli
USER jenkins
RUN jenkins-plugin-cli --latest false --plugins "blueocean:1.25.3 docker-workflow:1.28"
