pipeline {

    agent any

    environment {
        IMAGE_NAME = 'leave-management:1.0'
        CONTAINER_NAME = 'leave-management-app'
        HOST_PORT = '8095'
        CONTAINER_PORT = '8080'
    }

    stages {

        stage('Checkout SCM') {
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
                sh 'mvn package -DskipTests'
            }
        }

        stage('Docker Build') {
            steps {
                sh '''
                    docker build -t ${IMAGE_NAME} .
                '''
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    echo "Stopping old container..."

                    docker stop ${CONTAINER_NAME} || true
                    docker rm ${CONTAINER_NAME} || true

                    echo "Starting new container..."

                    docker run -d \
                        --name ${CONTAINER_NAME} \
                        -p ${HOST_PORT}:${CONTAINER_PORT} \
                        ${IMAGE_NAME}

                    echo "Container started."
                    docker ps --filter "name=${CONTAINER_NAME}"
                '''
            }
        }

        stage('Verify') {
            steps {
                sh '''
                    echo "Waiting for Spring Boot application..."

                    for i in {1..30}
                    do
                        echo "Verification attempt $i..."

                        RESPONSE=$(curl -s -o /tmp/app-response.txt \
                            -w "%{http_code}" \
                            http://localhost:${HOST_PORT}/ || true)

                        if [ "$RESPONSE" = "200" ]; then
                            echo "========================================"
                            echo "APPLICATION VERIFIED SUCCESSFULLY"
                            echo "HTTP STATUS: $RESPONSE"
                            echo "========================================"

                            cat /tmp/app-response.txt

                            exit 0
                        fi

                        echo "Application not ready yet."
                        echo "HTTP status: $RESPONSE"

                        sleep 2
                    done

                    echo "========================================"
                    echo "APPLICATION VERIFICATION FAILED"
                    echo "========================================"

                    echo "Container status:"
                    docker ps -a --filter "name=${CONTAINER_NAME}"

                    echo "Container logs:"
                    docker logs ${CONTAINER_NAME}

                    exit 1
                '''
            }
        }
    }

    post {

        success {
            echo '========================================'
            echo 'CI/CD PIPELINE COMPLETED SUCCESSFULLY'
            echo '========================================'
        }

        failure {
            echo '========================================'
            echo 'CI/CD PIPELINE FAILED'
            echo '========================================'

            sh '''
                docker ps -a --filter "name=${CONTAINER_NAME}" || true
            '''
        }

        always {
            echo 'Pipeline execution completed.'
        }
    }
}
