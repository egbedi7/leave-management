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
            echo "Checking deployed application..."

            for i in {1..30}; do

                RESPONSE=$(curl -s http://localhost:8095/ || true)

                if echo "$RESPONSE" | grep -q "Employee Leave Management API is running"; then
                    echo "======================================"
                    echo "Application is UP!"
                    echo "======================================"
                    echo "$RESPONSE"
                    exit 0
                fi

                echo "Attempt $i: application not ready..."
                sleep 2
            done

            echo "Application failed verification."
            docker logs leave-management-app
            exit 1
        '''
    }
}

}
