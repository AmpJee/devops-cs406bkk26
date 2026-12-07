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
                sh 'go build main.go'
            }
        }
        stage('Deploy') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'target-ssh',
                                                   keyFileVariable: 'SSH_KEY',
                                                   usernameVariable: 'SSH_USER')]) {
                sh '''
                    scp -i "$SSH_KEY" -o StrictHostKeyChecking=no app "$SSH_USER@target:~/app"
            
                    ssh -i "$SSH_KEY" -o StrictHostKeyChecking=no "$SSH_USER@target" \
                      'pkill -f "./app" || true; chmod +x ~/app; nohup ~/app > ~/app.log 2>&1 < /dev/null &'
                '''
                }
            }
        }
    }
}
