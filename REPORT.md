---
title: "Containerization, Registry Management & Automated CI/CD with Jenkins"
---

**Student:** Hanzala Muhammad Jiskani | **ID:** 24SP-008-CS | **Course:** CNS 303 Cloud Computing Fundamentals

**Docker Hub repository:** https://hub.docker.com/r/YOURUSER/react-frontend

**GitHub repository:** https://github.com/YOURGH/devops-assignment

# Task 1: Linux Containerization and Service Replication

## 1.1 Docker installation

> **[ INSERT SCREENSHOT: systemctl status docker (active/running) ]**

> **[ INSERT SCREENSHOT: docker --version ]**

> **[ INSERT SCREENSHOT: docker run hello-world output ]**

## 1.2 Apache and Nginx replication

> **[ INSERT SCREENSHOT: docker ps showing 3 Apache (8081-8083) and 2 Nginx (8091, 8092) containers ]**

> **[ INSERT SCREENSHOT: curl output for all five ports ]**

> **[ INSERT SCREENSHOT: Browser tabs for all five ports showing name and roll number ]**

# Task 2: Frontend Containerization and Docker Hub Push

## 2.1 Dockerfile
```dockerfile
# ---- Stage 1: build ----
FROM node:22-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

# ---- Stage 2: serve ----
FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=3s CMD wget -qO- http://localhost/ >/dev/null || exit 1
CMD ["nginx", "-g", "daemon off;"]
```

## 2.2 Image build

> **[ INSERT SCREENSHOT: docker build output ]**

> **[ INSERT SCREENSHOT: docker images ]**

> **[ INSERT SCREENSHOT: Browser showing the running React app ]**

## 2.3 Docker Hub tag and push

> **[ INSERT SCREENSHOT: docker login (Login Succeeded) ]**

> **[ INSERT SCREENSHOT: docker tag and docker push output ]**

> **[ INSERT SCREENSHOT: Docker Hub repository page ]**

# Task 3: CI/CD Automation with Jenkins

## 3.1 Jenkins setup and declarative pipeline

> **[ INSERT SCREENSHOT: systemctl status jenkins ]**

> **[ INSERT SCREENSHOT: Installed plugins: Git, Pipeline, Docker Pipeline, GitHub ]**

> **[ INSERT SCREENSHOT: Credentials page (dockerhub-creds, secrets masked) ]**

> **[ INSERT SCREENSHOT: Pipeline job configuration (Pipeline script from SCM, Script Path = Jenkinsfile) ]**

**Jenkinsfile (stored in the repository):**
```groovy
pipeline {
  agent any

  environment {
    DOCKERHUB_USER = 'YOUR_DOCKERHUB_USERNAME'          // <-- change me
    IMAGE          = "${DOCKERHUB_USER}/react-frontend"
    TAG            = "${env.BUILD_NUMBER}"
    CONTAINER      = 'react-frontend'
    HOST_PORT      = '8085'
  }

  options { timestamps(); timeout(time: 20, unit: 'MINUTES') }

  // SCM polling every minute; also fires instantly if a GitHub webhook is configured
  triggers { githubPush(); pollSCM('* * * * *') }

  stages {
    stage('Checkout') {
      steps { checkout scm }
    }

    stage('Test') {
      steps {
        dir('frontend') {
          // Run npm inside a throwaway Node container: no Node install needed on the host.
          sh '''
            docker run --rm -u $(id -u):$(id -g) -e HOME=/tmp \
              -v "$PWD":/app -w /app node:22-alpine \
              sh -c "npm ci && npm test"
          '''
        }
      }
      post {
        always { junit allowEmptyResults: false, testResults: 'frontend/test-results/junit.xml' }
      }
    }

    stage('Build Image') {
      steps {
        dir('frontend') {
          sh 'docker build -t $IMAGE:$TAG -t $IMAGE:latest .'
        }
      }
    }

    stage('Push to Docker Hub') {
      steps {
        withCredentials([usernamePassword(credentialsId: 'dockerhub-creds',
                                          usernameVariable: 'DH_USER',
                                          passwordVariable: 'DH_PASS')]) {
          sh '''
            echo "$DH_PASS" | docker login -u "$DH_USER" --password-stdin
            docker push $IMAGE:$TAG
            docker push $IMAGE:latest
            docker logout
          '''
        }
      }
    }

    stage('Deploy') {
      steps {
        sh '''
          docker rm -f $CONTAINER || true
          docker run -d --name $CONTAINER --restart unless-stopped -p $HOST_PORT:80 $IMAGE:$TAG
          sleep 3
          curl -fsS http://localhost:$HOST_PORT | grep -q "Containerized React App"
        '''
      }
    }
  }

  post {
    success { echo "Deployed $IMAGE:$TAG at http://<host-ip>:$HOST_PORT" }
    failure { echo 'Pipeline failed - nothing was deployed (quality gate).' }
  }
}
```


> **[ INSERT SCREENSHOT: Stage View with Checkout, Test, Build Image, Push, Deploy all green ]**

## 3.2 Automated testing and quality gates
Vitest unit/component tests run inside the Test stage. Results are published as JUnit reports. A failing test fails the stage, so the Build, Push and Deploy stages are skipped.


> **[ INSERT SCREENSHOT: Test Result page in Jenkins (3 tests passed) ]**

> **[ INSERT SCREENSHOT: Console output of the Test stage ]**

> **[ INSERT SCREENSHOT: Failed build: Test stage red, later stages skipped ]**

## 3.3 End-to-end trigger and live deployment

> **[ INSERT SCREENSHOT: Git commit and push (terminal) changing v1 to v2 ]**

> **[ INSERT SCREENSHOT: Build log line: Started by an SCM change / GitHub push ]**

> **[ INSERT SCREENSHOT: Pipeline run completing automatically ]**

> **[ INSERT SCREENSHOT: Browser BEFORE: page shows v1 ]**

> **[ INSERT SCREENSHOT: Browser AFTER: page shows v2 ]**

> **[ INSERT SCREENSHOT: Docker Hub tags page showing new build-number tag and latest ]**

