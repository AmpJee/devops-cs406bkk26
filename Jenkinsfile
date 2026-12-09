pipeline {
    agent any
    tools {
        go '1.27.3'
    }
    triggers {
        pollSCM('H/2 * * * *')
    }
    environment {
        DOCKER_REGISTRY_CREDENTIALS = credentials('docker-registry-credentials')
    }
    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }
        stage('Test') {
            steps {
                sh 'go test ./...'
            }
        }
        stage('Build') {
            steps {
                sh 'CGO_ENABLED=0 go build -o main .'
            }
        }
        stage('Docker Image Build and Push') {
            steps {
                sh '''
                  echo "$DOCKER_REGISTRY_CREDENTIALS_PSW" | docker login registry.iximiuz.com \
                      -u "$DOCKER_REGISTRY_CREDENTIALS_USR" --password-stdin
                  docker build . --tag registry.iximiuz.com/myapp
                  docker push registry.iximiuz.com/myapp
                '''
            }
        }
        stage('Docker Deployment') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'docker-ssh-credentials',
                                                   keyFileVariable: 'SSH_KEY',
                                                   usernameVariable: 'SSH_USER')]) {
                    sh '''
                      ssh -i "$SSH_KEY" \
                          -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
                          "$SSH_USER@docker" "
                        set -e
                        echo $DOCKER_REGISTRY_CREDENTIALS_PSW | docker login registry.iximiuz.com -u $DOCKER_REGISTRY_CREDENTIALS_USR --password-stdin
                        docker pull registry.iximiuz.com/myapp
                        docker rm -f myapp 2>/dev/null || true
                        docker run --publish 4444:4444 -d --name myapp registry.iximiuz.com/myapp
                      "
                    '''
                }
            }
        }
    }
}
