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
                      scp -i "$SSH_KEY" -o StrictHostKeyChecking=yes myapp myapp.service laborant@target:~/
                      ssh -i "$SSH_KEY" -o StrictHostKeyChecking=yes laborant@target '
                      id myapp >/dev/null 2>&1 || sudo useradd --system --no-create-home --shell /usr/sbin/nologin myapp
                      sudo install -m 755 ~/myapp /usr/local/bin/myapp
                      sudo cp ~/myapp.service /etc/systemd/system/myapp.service
                      sudo systemctl daemon-reload
                      sudo systemctl enable myapp
                      sudo systemctl restart myapp
                    '
                    '''
                }
            }
        }
    }
}
