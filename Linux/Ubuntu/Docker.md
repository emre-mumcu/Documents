# Docker Install (Ubuntu)

Install Docker Engine from Docker's official apt repository. Docker usage and commands: see [Docker](../../Docker/Docker.md).

## Uninstall Conflicting Packages

```bash
for pkg in docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc; do sudo apt-get remove $pkg; done
```

## Set Up the Repository

```bash
# Add Docker's official GPG key
sudo apt update
sudo apt install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the repository to apt sources
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update
```

## Install Docker Engine

```bash
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

sudo systemctl status docker
sudo docker run hello-world
```

## Run Docker Without sudo

```bash
sudo usermod -aG docker $USER
newgrp docker        # or log out and back in
docker ps
```

> Members of the `docker` group have root-equivalent privileges on the host.

## Docker Desktop

Download the `.deb` package from <https://docs.docker.com/desktop/setup/install/linux/ubuntu/>, then:

```bash
sudo apt install ./docker-desktop-amd64.deb
```

## References

* <https://docs.docker.com/engine/install/ubuntu/>
* <https://docs.docker.com/engine/install/linux-postinstall/>
