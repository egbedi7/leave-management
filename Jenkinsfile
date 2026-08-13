pipeline {
    agent any

    environment {
        APP_NAME = 'leave-management-app'
        IMAGE_NAME = 'leave-management'
        IMAGE_TAG = '1.0'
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
                    docker build -t ${IMAGE_NAME}:${IMAGE_TAG} .
                '''
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    echo "Stopping old container..."

                    docker stop ${APP_NAME} 2>/dev/null || true
                    docker rm ${APP_NAME} 2>/dev/null || true

                    echo "Starting new container..."

                    docker run -d \
                        --name ${APP_NAME} \
                        -p ${HOST_PORT}:${CONTAINER_PORT} \
                        ${IMAGE_NAME}:${IMAGE_TAG}

                    echo "Container started."

                    docker ps --filter name=${APP_NAME}
                '''
            }
        }

        stage('Verify') {
            steps {
                sh '''
                    echo "Waiting for Spring Boot application..."

                    for i in $(seq 1 30)
                    do
                        echo "Verification attempt $i/30..."

                        RESPONSE=$(curl \
                            -s \
                            -o /tmp/app-response.txt \
                            -w "%{http_code}" \
                            --connect-timeout 3 \
                            --max-time 5 \
                            http://localhost:${HOST_PORT}/ || true)

                        echo "HTTP status: $RESPONSE"

                        if [ "$RESPONSE" = "200" ]; then
                            echo "========================================"
                            echo "APPLICATION VERIFICATION SUCCESSFUL"
                            echo "========================================"

                            echo "Application response:"
                            cat /tmp/app-response.txt

                            exit 0
                        fi

                        if ! docker ps --format '{{.Names}}' | grep -q "^${APP_NAME}$"; then
                            echo "Container has stopped unexpectedly!"

                            echo "Container logs:"
                            docker logs ${APP_NAME} || true

                            exit 1
                        fi

                        echo "Application not ready yet..."
                        sleep 2
                    done

                    echo "========================================"
                    echo "APPLICATION VERIFICATION FAILED"
                    echo "========================================"

                    echo "Container status:"
                    docker ps -a --filter name=${APP_NAME}

                    echo "Container logs:"
                    docker logs ${APP_NAME} || true

                    exit 1
                '''
            }
        }
    }

    post {
        success {
            echo '========================================'
            echo 'CI/CD PIPELINE SUCCESSFUL'
            echo '========================================'
            echo 'Application deployed on port 8095'
        }

        failure {
            echo '========================================'
            echo 'CI/CD PIPELINE FAILED'
            echo '========================================'

            sh '''
                docker ps -a --filter name=${APP_NAME} || true
            '''
        }
    }
}
