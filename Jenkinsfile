pipeline {
    agent any
    tools {
        go 'go 1.27.3'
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
        stage('Build') {
            steps {
                sh 'go build main.go'
            }
        }
    }
}
