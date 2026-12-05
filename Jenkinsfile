
pipeline {
    agent any

    environment {
        DOCKER_IMAGE = 'maanu27/tomcat-web-app9'
        IMAGE_TAG = 'latest'
        CONTAINER_NAME = 'tomcat-web-container'
        APP_PORT = '8080'
    }

    stages {

        // Stage 1: Check Existing Docker Image
        stage('Check Docker Image') {
            steps {
                bat '''
                    docker images
                    docker image inspect %DOCKER_IMAGE%:%IMAGE_TAG%
                    if errorlevel 1 exit /b 1
                '''
            }
        }

        // Stage 2: Docker Environment Check
        stage('Docker Environment Check') {
            steps {
                powershell '''
                    $ErrorActionPreference = "Stop"

                    Write-Host "Windows User:"
                    whoami

                    Write-Host "Docker Version:"
                    docker --version

                    Write-Host "Docker Engine:"
                    docker info --format "{{.ServerVersion}}"
                '''
            }
        }

        // Stage 3: Login to Docker Hub
        stage('Login to DockerHub') {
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
                                throw "Docker Hub login failed"
                            }

                            Write-Host "Docker Hub login successful"
                        '''
                    }
                }
            }
        }

        // Stage 4: Push Existing Image
        stage('Push Image') {
            steps {
                withEnv(["DOCKER_CONFIG=${env.WORKSPACE}\\.docker"]) {
                    bat '''
                        docker push %DOCKER_IMAGE%:%IMAGE_TAG%
                        if errorlevel 1 exit /b 1
                    '''
                }
            }
        }

        // Stage 5: Deploy Container
        stage('Deploy Container') {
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
            echo 'CI/CD Pipeline completed successfully!'
            echo 'Existing Docker image pushed and container deployed.'
        }

        failure {
            echo 'Pipeline failed. Check Console Output.'
        }

        always {
            bat '''
                if exist "%WORKSPACE%\\.docker" (
                    rmdir /s /q "%WORKSPACE%\\.docker"
                )
            '''
            echo 'Pipeline execution completed.'
        }
    }
}
