pipeline {

    agent any

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Test') {
            steps {
                sh 'mvn clean test'
            }
        }

        stage('Build') {
            steps {
                sh 'mvn clean package -DskipTests'
            }
        }

        stage('Docker Build') {
            steps {
                sh 'sudo docker build -t leave-management:1.0 .'
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    sudo docker rm -f leave-management-app || true

                    sudo docker run -d \
                        --name leave-management-app \
                        -p 8095:8080 \
                        leave-management:1.0
                '''
            }
        }

        stage('Verify') {
            steps {
                sh '''
                    echo "Waiting for application to start..."
                    sleep 15

                    echo "Checking container..."
                    sudo docker ps --filter name=leave-management-app

                    echo "Checking application..."
                    curl -f http://host.docker.internal:8095/ || exit 1
                '''
            }
        }
    }

    post {
        success {
            echo 'Pipeline completed successfully!'
        }

        failure {
            echo 'Pipeline failed!'
            sh 'sudo docker logs leave-management-app --tail 50 || true'
        }
    }
}
