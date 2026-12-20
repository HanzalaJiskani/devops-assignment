pipeline {
  agent any

  environment {
    DOCKERHUB_USER = 'hanz008'          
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
