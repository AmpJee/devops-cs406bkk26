pipeline {
    agent any
    tools {
        go '1.27.3'
    }
    triggers {
        pollSCM('H/2 * * * *')
    }
    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }
        stage('Test') {
              steps {
                   sh "go test ./..."
              }
        }
        stage('Build') {
            steps {
                sh 'go build -o myapp .'
            }
        }
        stage('Deploy') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'target-ssh',
                                                   keyFileVariable: 'SSH_KEY',
                                                   usernameVariable: 'SSH_USER')]) {
                sh '''
                  ls -la
                  scp -i "$SSH_KEY" -o StrictHostKeyChecking=no myapp laborant@target:/tmp/myapp
                  ssh -i "$SSH_KEY" -o StrictHostKeyChecking=no laborant@target 'pkill -x myapp || true; chmod +x /tmp/myapp; nohup /tmp/myapp > /tmp/myapp.log 2>&1 < /dev/null &'
                '''
                }
            }
        }
    }
}
