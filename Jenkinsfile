
pipeline {
    agent any

    environment {
        APP_NAME = 'new-app'
    }

    stages {

        stage('Checkout') {
            steps {
                echo "Building GitHub branch: ${BRANCH_NAME}"
                checkout scm
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build -t "$APP_NAME:$BUILD_NUMBER" .
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                script {

                    def imageRepo = ''

                    if (BRANCH_NAME == 'dev') {
                        imageRepo = 'new-app-dev'
                    } 
                    else if (BRANCH_NAME == 'stage') {
                        imageRepo = 'new-app-stage'
                    } 
                    else if (BRANCH_NAME == 'prod') {
                        imageRepo = 'new-app-prod'
                    } 
                    else {
                        error("Unsupported branch: ${BRANCH_NAME}")
                    }

                    withCredentials([
                        usernamePassword(
                            credentialsId: 'docker',
                            usernameVariable: 'DOCKER_USERNAME',
                            passwordVariable: 'DOCKER_PASSWORD'
                        )
                    ]) {

                        withEnv(["IMAGE_REPO=${imageRepo}"]) {

                            sh '''
                                set -e

                                echo "$DOCKER_PASSWORD" | docker login \
                                    -u "$DOCKER_USERNAME" \
                                    --password-stdin

                                FULL_IMAGE="$DOCKER_USERNAME/$IMAGE_REPO"

                                # Create branch-specific latest tag
                                docker tag "$APP_NAME:$BUILD_NUMBER" \
                                    "$FULL_IMAGE:latest"

                                # Create build-number tag
                                docker tag "$APP_NAME:$BUILD_NUMBER" \
                                    "$FULL_IMAGE:$BUILD_NUMBER"

                                # Push both tags
                                docker push "$FULL_IMAGE:latest"
                                docker push "$FULL_IMAGE:$BUILD_NUMBER"

                                docker logout
                            '''
                        }
                    }
                }
            }
        }
    }

    post {
        success {
            echo "SUCCESS: ${BRANCH_NAME} image pushed to Docker Hub!"
        }

        failure {
            echo "FAILED: ${BRANCH_NAME} pipeline"
        }
    }
}
