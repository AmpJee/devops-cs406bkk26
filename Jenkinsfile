pipeline {
    agent any
    tools {
        go '1.27.3'
    }
    triggers {
        pollSCM('H/2 * * * *')
    }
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
                sh 'docker push "$IMAGE"'
            }
        }
        stage('Deploy to Kubernetes') {
            steps {
                withKubeConfig([credentialsId: 'k8s-token', serverUrl: 'https://kubernetes:6443']) {
                    sh '''
                        if ! command -v kubectl >/dev/null; then
                          curl -sLO "https://dl.k8s.io/release/$(curl -sL https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
                          chmod +x kubectl
                          export PATH=$PWD:$PATH
                        fi
                        sed "s|image-placeholder|$IMAGE|" k8s/pod.yaml > pod-rendered.yaml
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
