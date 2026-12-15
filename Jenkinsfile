pipeline {
    agent any
    tools {
        go '1.27.3'
    }
    triggers {
        pollSCM('H/2 * * * *')
    }
    // environment {
    //     IMAGE = "docker.io/ampjee/cs406-app:${env.BUILD_NUMBER}"
    // }
    environment {
        IMAGE = "ttl.sh/ampjee-cs406-app-${env.BUILD_NUMBER}:2h"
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
        // stage('Deploy to docker VM') {
        //     steps {
        //         withCredentials([sshUserPrivateKey(credentialsId: 'target-ssh',
        //                                            keyFileVariable: 'SSH_KEY',
        //                                            usernameVariable: 'SSH_USER')]) {
        //             sh '''
        //                 ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes \
        //                     -i "$SSH_KEY" "$SSH_USER@docker" "
        //                   set -e
        //                   docker pull $IMAGE
        //                   docker rm -f cs406-app myapp 2>/dev/null || true
        //                   docker run -d --name cs406-app --restart unless-stopped -p 4444:4444 $IMAGE
        //                 "
        //             '''
        //         }
        //     }
        stage('Deploy to Kubernetes') {
            steps {
                withKubeConfig([credentialsId: 'k8s-token', serverUrl: 'https://kubernetes:6443']) {
                    sh '''
                        if ! command -v kubectl >/dev/null; then
                          curl -sLO "https://dl.k8s.io/release/$(curl -sL https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
                          chmod +x kubectl
                          export PATH=$PWD:$PATH
                        fi
                        sed "s|IMAGE_PLACEHOLDER|$IMAGE|" k8s/pod.yaml > pod-rendered.yaml
                        kubectl delete pod myapp --ignore-not-found
                        kubectl apply -f pod-rendered.yaml
                        kubectl wait --for=condition=Ready pod/myapp --timeout=120s
                        kubectl get pod myapp -o wide
                    '''
                }
            }
        }
        }
    }
}
