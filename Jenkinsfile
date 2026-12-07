
pipeline {
    agent any

    stages {
        stage('Hello World') {
            steps {
                echo 'Hello World'
            }
        }

        stage('Run Script') {
            steps {
                sh '''
                    chmod +x hello.sh
                    ./hello.sh
                '''
            }
        }
    }

    post {
        always {
            echo 'Pipeline finished.'
        }

        success {
            echo 'Pipeline executed successfully!'
        }

        failure {
            emailext(
                to: 'nadinehazem72@gmail.com',
                subject: "BUILD FAILED: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                body: """
                Hello,

                Your Jenkins Pipeline has FAILED.

                Job: ${env.JOB_NAME}
                Build Number: ${env.BUILD_NUMBER}
                Build URL: ${env.BUILD_URL}

                Please check the console output.
                """
            )
        }

        aborted {
            emailext(
                to: 'nadinehazem72@gmail.com',
                subject: "BUILD ABORTED: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                body: """
                Hello,

                Your Jenkins Pipeline was ABORTED.

                Job: ${env.JOB_NAME}
                Build Number: ${env.BUILD_NUMBER}
                Build URL: ${env.BUILD_URL}
                """
            )
        }
    }
}
