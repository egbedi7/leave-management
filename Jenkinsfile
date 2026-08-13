pipeline {
    agent any

    environment {
        IMAGE_NAME = 'leave-management'
        IMAGE_TAG = '1.0'
        CONTAINER_NAME = 'leave-management-app'
        HOST_PORT = '8095'
        CONTAINER_PORT = '8080'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Checking out source code...'
                checkout scm
            }
        }

        stage('Test') {
            steps {
                echo 'Running Maven tests...'
                sh 'mvn clean test'
            }
        }

        stage('Build') {
            steps {
                echo 'Building Spring Boot application...'
                sh 'mvn clean package -DskipTests'
            }
        }

        stage('Docker Build') {
            steps {
                echo 'Building Docker image...'
                sh '''
                    docker build -t ${IMAGE_NAME}:${IMAGE_TAG} .
                '''
            }
        }

        stage('Deploy') {
            steps {
                echo 'Deploying application to Docker...'

                sh '''
                    docker rm -f ${CONTAINER_NAME} || true

                    docker run -d \
                        --name ${CONTAINER_NAME} \
                        -p ${HOST_PORT}:${CONTAINER_PORT} \
                        ${IMAGE_NAME}:${IMAGE_TAG}
                '''
            }
        }

        stage('Verify') {
            steps {
                echo 'Verifying application...'

                sh '''
                    sleep 10
                    curl -f http://localhost:${HOST_PORT}/
                '''
            }
        }
    }

    post {
        success {
            echo '========================================='
            echo 'LEAVE MANAGEMENT DEPLOYMENT SUCCESSFUL!'
            echo '========================================='
            echo 'Application: http://localhost:8095/'
        }

        failure {
            echo '========================================='
            echo 'PIPELINE FAILED'
            echo 'Check the Jenkins console output.'
            echo '========================================='
        }

        always {
            echo 'Pipeline completed.'
        }
    }
}
