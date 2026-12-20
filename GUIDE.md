# DevOps Assignment Guide: Docker, Docker Hub, Jenkins CI/CD

Student: Hanzala Muhammad Jiskani | 24SP-008-CS | CNS 303 Cloud Computing Fundamentals

Use ONE Ubuntu 24.04 Linux instance (your AWS EC2) for everything. Replace `YOURUSER` with your Docker Hub username and `YOURGH` with your GitHub username.

**EC2 setup:** instance type `t3.small` or larger (Jenkins needs ~2 GB RAM; on t2.micro add swap). Security group inbound TCP: 22, 8080 (Jenkins), 8081-8083 (Apache), 8091-8092 (Nginx), 8085 (React deploy). Stop the instance when finished.

---

## TASK 1: Linux containerization (3 marks)

### 1.1 Install Docker (1 mark)
```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo $VERSION_CODENAME) stable" | sudo tee /etc/apt/sources.list.d/docker.list
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
sudo usermod -aG docker $USER && newgrp docker
```
Screenshots: `systemctl status docker` (active/running), `docker --version`, `docker run hello-world`.

### 1.2 Apache x3 + Nginx x2 with custom pages (2 marks)
```bash
bash scripts/task1_linux_containers.sh
```
It creates Apache on 8081/8082/8083 and Nginx on 8091/8092, each with an `index.html` showing your name and roll number.
Screenshots: `docker ps`, `curl localhost:PORT` for all five, and browser tabs `http://<EC2-public-IP>:PORT` for all five.

---

## TASK 2: Frontend containerization and Docker Hub (3 marks)

The React app is in `frontend/`, with a multi-stage `Dockerfile` (Node builds, Nginx serves).

### 2.1 Build (1.5 marks)
```bash
cd frontend
docker build -t react-frontend:v1 .
docker images | grep react-frontend
docker run -d --name react-test -p 8085:80 react-frontend:v1
curl -s localhost:8085 | head
```
Screenshots: Dockerfile contents, build output, `docker images`, browser at `http://<EC2-IP>:8085`. Then `docker rm -f react-test`.

### 2.2 Tag and push (1.5 marks)
Create a public repo `react-frontend` on hub.docker.com (or let the push create it).
```bash
docker login -u YOURUSER          # use a Docker Hub access token as the password
docker tag react-frontend:v1 YOURUSER/react-frontend:v1
docker push YOURUSER/react-frontend:v1
```
Screenshots: `docker login` success, push output, the Docker Hub repo page. Put the repo link in your report: `https://hub.docker.com/r/YOURUSER/react-frontend`.

(Lab 7 extras if asked in viva: `bash scripts/lab7_networking.sh` shows c1<->c2 ping working and c3 isolated; on a second node run `docker pull YOURUSER/react-frontend:v1 && docker run -d -p 80:80 YOURUSER/react-frontend:v1`.)

---

## TASK 3: Jenkins CI/CD (4 marks)

### 3.1 Push the project to GitHub (needed for Jenkinsfile in repo)
```bash
cd ~/devops-assignment
git init && git add . && git commit -m "Initial commit"
git branch -M main
git remote add origin https://github.com/YOURGH/devops-assignment.git
git push -u origin main
```
Edit `DOCKERHUB_USER` in `Jenkinsfile` first. Use a GitHub personal access token as the password.

### 3.2 Install Jenkins (1.5 marks, part 1)
```bash
sudo apt-get install -y fontconfig openjdk-21-jre git curl
sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | sudo tee /etc/apt/sources.list.d/jenkins.list
sudo apt-get update && sudo apt-get install -y jenkins
sudo usermod -aG docker jenkins
sudo systemctl enable --now jenkins && sudo systemctl restart jenkins
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```
If the key URL has changed, copy the current install commands from jenkins.io/doc/book/installing/linux. Open `http://<EC2-IP>:8080`, paste the password, choose "Install suggested plugins", create the admin user.

Plugins (Manage Jenkins > Plugins): Git, Pipeline, GitHub, JUnit are included in the suggested set. Add **Docker Pipeline** and **Docker** (`docker-workflow`, `docker-plugin`).

### 3.3 Credentials (securely stored)
Manage Jenkins > Credentials > Global > Add:
- Kind *Username with password*, ID `dockerhub-creds`: Docker Hub username + access token.
- (Private repo only) ID `github-creds`: GitHub username + token.

### 3.4 Create the pipeline job
New Item > `react-cicd` > Pipeline > "Pipeline script from SCM" > Git > repo URL > branch `*/main` > Script Path `Jenkinsfile` > Save > Build Now.
Screenshots: plugins list, credentials page (secrets masked), job config, Stage View with all stages green.

### 3.5 Tests and quality gate (1.5 marks)
The `Test` stage runs Vitest (3 tests) in a Node container and publishes JUnit results ("Test Result" trend on the job page). If any test fails, the stage fails and Build/Push/Deploy never run.

**Demonstrate the gate:** edit `frontend/src/App.test.jsx`, change `'Clicks: 2'` to `'Clicks: 99'`, commit, push. The build goes red at Test, nothing is pushed or deployed. Screenshot it. Then revert and push again for green.

### 3.6 Trigger on commit and live deployment (1 mark)
Polling is already in the Jenkinsfile (checks every minute). Run the job once so Jenkins registers the trigger. For an instant webhook: GitHub repo > Settings > Webhooks > Payload URL `http://<EC2-IP>:8080/github-webhook/`, content type `application/json`, "Just the push event".

**Live demo for the viva:**
1. Edit `frontend/src/App.jsx`: change `Deployed via Jenkins CI/CD - v1` to `... - v2`.
2. `git commit -am "v2" && git push`
3. Watch Jenkins start by itself: Test > Build > Push > Deploy.
4. Refresh `http://<EC2-IP>:8085`: the page now says v2. Docker Hub shows a new tag (the build number) and `latest`.

---

## Report checklist (single PDF/Word)
1. Task 1: systemctl status, hello-world, docker ps, 5 curl outputs, 5 browser screenshots
2. Task 2: Dockerfile, build output, docker images, browser screenshot, login/tag/push, Docker Hub link and page
3. Task 3: Jenkinsfile, plugin list, credentials page, Stage View, test report page, failed-build screenshot, webhook/poll trigger log ("Started by an SCM change"), before/after browser screenshots (v1 vs v2)

## Likely viva questions
- **Image vs container?** An image is a read-only template; a container is a running instance of it.
- **Why multi-stage?** The final image has only Nginx plus static files (~50 MB) instead of Node plus node_modules (~1 GB).
- **`-p 8081:80`?** Host port 8081 forwards to container port 80.
- **Why is jenkins in the docker group?** So pipeline `sh 'docker ...'` can reach the Docker socket (this grants root-equivalent power).
- **Webhook vs polling?** Webhook is push-based and instant; polling asks the repo on a schedule.
- **Why are credentials in Jenkins, not the Jenkinsfile?** Secrets stay out of Git and are masked in logs.
- **What is the quality gate?** A failing test fails the stage, so the pipeline aborts before push and deploy.

## Common problems
- `permission denied ... docker.sock` in Jenkins: `sudo usermod -aG docker jenkins && sudo systemctl restart jenkins`
- Port not reachable in browser: open it in the EC2 security group.
- Jenkins hangs on a small instance: use t3.small or add 2 GB swap.
- `denied: requested access to the resource is denied` on push: image name must start with your Docker Hub username.
