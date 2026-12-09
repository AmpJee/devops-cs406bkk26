pipeline {
    agent any
    tools {
        go '1.27.3'
    }
    triggers {
        pollSCM('H/2 * * * *')
    }
    environment {
        IMAGE = "docker.io/ampjee/cs406-app:${env.BUILD_NUMBER}"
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
        stage('Docker Build') {
            steps {
                sh 'docker build -t "$IMAGE" .'
            }
        }
        stage('Docker Push') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub',
                                                  usernameVariable: 'HUB_USER',
                                                  passwordVariable: 'HUB_TOKEN')]) {
                    sh '''
                        set +x
                        printf '%s' "$HUB_TOKEN" | docker login --username "$HUB_USER" --password-stdin
                        docker push "$IMAGE"
                        docker logout
                    '''
                }
            }
        }
        stage('Deploy to docker VM') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'target-ssh',
                                                   keyFileVariable: 'SSH_KEY',
                                                   usernameVariable: 'SSH_USER')]) {
                    sh '''
                        ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes \
                            -i "$SSH_KEY" "$SSH_USER@docker" "
                          set -e
                          docker pull $IMAGE
                          docker rm -f cs406-app myapp 2>/dev/null || true
                          docker run -d --name cs406-app --restart unless-stopped -p 4444:4444 $IMAGE
                        "
                    '''
                }
            }
        }
    }
}
