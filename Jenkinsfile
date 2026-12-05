
pipeline {
    agent any

    environment {
        DOCKER_IMAGE = 'maanu27/tomcat-web-app9'
        IMAGE_TAG = 'latest'
        CONTAINER_NAME = 'tomcat-web-container'
        APP_PORT = '8080'
    }

    stages {

        stage('Check Existing Docker Image') {
            steps {
                bat '''
                    docker image inspect %DOCKER_IMAGE%:%IMAGE_TAG%
                    if errorlevel 1 exit /b 1
                '''
            }
        }

        stage('Docker Environment Check') {
            steps {
                powershell '''
                    docker --version
                    docker info --format "{{.ServerVersion}}"
                '''
            }
        }

        stage('Login to Docker Hub') {
            steps {
                withEnv(["DOCKER_CONFIG=${env.WORKSPACE}\\.docker"]) {
                    withCredentials([
                        usernamePassword(
                            credentialsId: 'dockerhub-credentials',
                            usernameVariable: 'DOCKER_USER',
                            passwordVariable: 'DOCKER_TOKEN'
                        )
                    ]) {
                        powershell '''
                            $ErrorActionPreference = "Stop"

                            New-Item -ItemType Directory -Force `
                                -Path $env:DOCKER_CONFIG | Out-Null

                            $env:DOCKER_TOKEN |
                                docker login -u $env:DOCKER_USER --password-stdin

                            if ($LASTEXITCODE -ne 0) {
                                throw "Docker login failed"
                            }
                        '''
                    }
                }
            }
        }

        stage('Push Existing Image') {
            steps {
                withEnv(["DOCKER_CONFIG=${env.WORKSPACE}\\.docker"]) {
                    bat '''
                        docker push %DOCKER_IMAGE%:%IMAGE_TAG%
                        if errorlevel 1 exit /b 1
                    '''
                }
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
            echo 'Tomcat image pushed successfully!'
            echo 'Tomcat container deployed successfully!'
        }

        failure {
            echo 'Pipeline failed. Check Console Output.'
        }

        always {
            bat '''
                docker logout
                if exist "%WORKSPACE%\\.docker" (
                    rmdir /s /q "%WORKSPACE%\\.docker"
                )
            '''
            echo 'Pipeline execution completed.'
        }
    }
}
