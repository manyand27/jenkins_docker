
pipeline {
    agent any

    environment {
        DOCKER_IMAGE = 'maanu27/tomcat-web-app9'
        IMAGE_TAG = 'latest'
        CONTAINER_NAME = 'tomcat-web-container'
        APP_PORT = '8080'
    }

    stages {

        stage('Docker Environment Check') {
            steps {
                bat 'docker --version'
                bat 'docker info'
            }
        }

        stage('Build Docker Image') {
            steps {
                bat '''
                    docker build -t %DOCKER_IMAGE%:%IMAGE_TAG% .
                    if errorlevel 1 exit /b 1
                '''
            }
        }

        stage('Login to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_TOKEN'
                    )
                ]) {
                    powershell '''
                        $env:DOCKER_TOKEN |
                            docker login -u $env:DOCKER_USER --password-stdin

                        if ($LASTEXITCODE -ne 0) {
                            throw "Docker login failed"
                        }
                    '''
                }
            }
        }

        stage('Push Image to Docker Hub') {
            steps {
                bat '''
                    docker push %DOCKER_IMAGE%:%IMAGE_TAG%
                    if errorlevel 1 exit /b 1
                '''
            }
        }

        stage('Deploy Tomcat Container') {
            steps {
                bat '''
                    docker stop %CONTAINER_NAME% 2>NUL
                    docker rm %CONTAINER_NAME% 2>NUL

                    docker run -d ^
                        --name %CONTAINER_NAME% ^
                        -p %APP_PORT%:%APP_PORT% ^
                        %DOCKER_IMAGE%:%IMAGE_TAG%

                    if errorlevel 1 exit /b 1
                    docker ps
                '''
            }
        }
    }

    post {
        success {
            echo 'Tomcat image pushed and deployed successfully!'
        }

        failure {
            echo 'Pipeline failed. Check Console Output.'
        }

        always {
            bat 'docker logout'
        }
    }
}
