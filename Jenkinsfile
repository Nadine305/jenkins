
pipeline {

    agent any

    environment {
        IMAGE_NAME = "nodejs-app"
        CONTAINER_NAME = "nodejs-container"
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

        stage('Test Application') {
    steps {
        sh '''
            docker run -d \
            --name nodejs-test \
            ${IMAGE_NAME}:${BUILD_NUMBER}

            sleep 3

            docker ps -a --filter name=nodejs-test

            docker logs nodejs-test

            docker exec nodejs-test node -e "
            require('http').get('http://127.0.0.1:3000/health', r => {
                console.log('HTTP Status:', r.statusCode);
                process.exit(r.statusCode === 200 ? 0 : 1);
            }).on('error', e => {
                console.error(e);
                process.exit(1);
            });
            "

            docker rm -f nodejs-test
        '''
    }
}

        stage('Stop Old Container') {
            steps {
                sh '''
                    docker rm -f ${CONTAINER_NAME} || true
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

                    docker exec ${CONTAINER_NAME} node -e "
                    require('http').get('http://127.0.0.1:3000/health', r => {
                        console.log('HTTP Status:', r.statusCode);
                        process.exit(r.statusCode === 200 ? 0 : 1);
                    }).on('error', () => process.exit(1));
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
