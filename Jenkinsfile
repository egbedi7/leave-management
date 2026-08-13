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
                sh 'docker build -t leave-management:1.0 .'
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    docker rm -f leave-management-app || true

                       docker run -d \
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
                    docker ps --filter name=leave-management-app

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
            sh 'docker logs leave-management-app --tail 50 || true'
        }
    }
}
