
pipeline {

    agent any

    environment {
        IMAGE_NAME = "nodejs-app"
        CONTAINER_NAME = "nodejs-container"
        TEST_CONTAINER = "nodejs-test"
        HOST_PORT = "3002"
        APP_PORT = "3000"
    }

    options {
        skipDefaultCheckout(true)
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Downloading source code from GitHub'
                checkout scm
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build \
                    -t ${IMAGE_NAME}:${BUILD_NUMBER} \
                    -t ${IMAGE_NAME}:latest .
                '''
            }
        }

        stage('Test Application') {
            steps {
                sh '''
                    # Remove old test container if it exists
                    docker rm -f ${TEST_CONTAINER} 2>/dev/null || true

                    # Run test container
                    docker run -d \
                    --name ${TEST_CONTAINER} \
                    ${IMAGE_NAME}:${BUILD_NUMBER}

                    # Always remove test container when this script exits
                    trap 'docker rm -f ${TEST_CONTAINER} >/dev/null 2>&1 || true' EXIT

                    sleep 3

                    # Check container status and logs
                    docker ps -a --filter name=${TEST_CONTAINER}
                    docker logs ${TEST_CONTAINER}

                    # Test health endpoint
                    docker exec ${TEST_CONTAINER} node -e "
                    require('http').get('http://127.0.0.1:3000/health', r => {
                        console.log('HTTP Status:', r.statusCode);
                        process.exit(r.statusCode === 200 ? 0 : 1);
                    }).on('error', e => {
                        console.error(e);
                        process.exit(1);
                    });
                    "
                '''
            }
        }

        stage('Login and Push to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'docker-token',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_PASS'
                    )
                ]) {
                    sh '''
                        echo "$DOCKER_PASS" | docker login \
                        -u "$DOCKER_USER" --password-stdin

                        docker tag ${IMAGE_NAME}:${BUILD_NUMBER} \
                        "$DOCKER_USER/${IMAGE_NAME}:${BUILD_NUMBER}"

                        docker tag ${IMAGE_NAME}:${BUILD_NUMBER} \
                        "$DOCKER_USER/${IMAGE_NAME}:latest"

                        docker push "$DOCKER_USER/${IMAGE_NAME}:${BUILD_NUMBER}"

                        docker push "$DOCKER_USER/${IMAGE_NAME}:latest"

                        docker logout
                    '''
                }
            }
        }

        stage('Stop Old Container') {
            steps {
                sh '''
                    docker rm -f ${CONTAINER_NAME} 2>/dev/null || true
                '''
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    docker run -d \
                    --name ${CONTAINER_NAME} \
                    --restart unless-stopped \
                    -p ${HOST_PORT}:${APP_PORT} \
                    ${IMAGE_NAME}:${BUILD_NUMBER}
                '''
            }
        }

        stage('Verify Deployment') {
            steps {
                sh '''
                    sleep 3

                    docker logs ${CONTAINER_NAME}

                    docker exec ${CONTAINER_NAME} node -e "
                    require('http').get('http://127.0.0.1:3000/health', r => {
                        console.log('HTTP Status:', r.statusCode);
                        process.exit(r.statusCode === 200 ? 0 : 1);
                    }).on('error', e => process.exit(1));
                    "
                '''
            }
        }
    }

    post {
        success {
            echo 'Node.js application deployed successfully!'
        }

        failure {
            echo 'Pipeline failed. Check the Console Output.'
        }
    }
}
