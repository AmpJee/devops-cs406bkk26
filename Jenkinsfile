pipeline {
    agent any
    tools {
        go '1.27.3'
    }
    triggers {
        pollSCM('H/2 * * * *')
    }
    environment {
        EC2_HOST = 'PASTE_YOUR_EC2_PUBLIC_IP'   // e.g. 13.250.12.34
        APP      = 'myapp'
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
                // static x86_64 Linux binary, runs on Ubuntu or Amazon Linux
                sh 'CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o "$APP" .'
            }
        }
        stage('Deploy to EC2') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'ec2-ssh',
                                                   keyFileVariable: 'SSH_KEY',
                                                   usernameVariable: 'SSH_USER')]) {
                    sh '''
                        OPTS="-o BatchMode=yes -o StrictHostKeyChecking=accept-new -o IdentitiesOnly=yes -i $SSH_KEY"
                        scp $OPTS "$APP" "$APP.service" "$SSH_USER@$EC2_HOST:/tmp/"
                        ssh $OPTS "$SSH_USER@$EC2_HOST" "
                          set -e
                          id -u $APP >/dev/null 2>&1 || sudo useradd --system --no-create-home --shell /bin/false $APP
                          sudo install -m 755 /tmp/$APP /usr/local/bin/$APP
                          sudo install -m 644 /tmp/$APP.service /etc/systemd/system/$APP.service
                          sudo systemctl daemon-reload
                          sudo systemctl enable $APP
                          sudo systemctl restart $APP
                          sleep 2
                          systemctl is-active $APP
                        "
                    '''
                }
            }
        }
        stage('Verify') {
            steps {
                sh 'curl -fsS --max-time 10 "http://$EC2_HOST:4444/"'
            }
        }
    }
}
