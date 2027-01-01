IMAGE ?= myjenkins-blueocean:2.332.3-1

.PHONY: build run password app

build:
	docker build -t $(IMAGE) .

run:
	docker network create jenkins || true
	docker run --name jenkins-blueocean --restart=on-failure --detach \
	  --network jenkins \
	  --volume jenkins-data:/var/jenkins_home \
	  --publish 8080:8080 --publish 50000:50000 \
	  $(IMAGE)

password:
	docker exec jenkins-blueocean cat /var/jenkins_home/secrets/initialAdminPassword

app:
	cd myapp && pip install -r requirements.txt && python3 hello.py && python3 hello.py --name=Brad
