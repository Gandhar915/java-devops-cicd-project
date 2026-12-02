pipeline {
    agent any

    // Checks GitHub every ~2 minutes for new commits. If you set up a GitHub
    // webhook instead (see guide), you can keep this as a fallback.
    triggers {
        pollSCM('H/2 * * * *')
    }

    tools {
        jdk 'JDK17'      // names must match Manage Jenkins > Tools
        maven 'Maven3'
    }

    environment {
        IMAGE_NAME         = 'gandhar488/java-devops-app'
        IMAGE_TAG          = "${BUILD_NUMBER}"
        DOCKER_CREDENTIALS = 'dockerhub-creds'
    }

    options {
        timestamps()
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timeout(time: 30, unit: 'MINUTES')
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Maven Build and Test') {
            steps {
                sh 'mvn -B clean verify'
            }
            post {
                always {
                    junit testResults: 'target/surefire-reports/*.xml', allowEmptyResults: true
                }
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarQube-Server') {
                    sh 'mvn -B org.sonarsource.scanner.maven:sonar-maven-plugin:sonar -Dsonar.projectKey=java-devops-cicd-project'
                }
            }
        }

        stage('Quality Gate') {
            steps {
                // Needs the SonarQube -> Jenkins webhook (see guide, Phase 6)
                sleep(time: 20, unit: 'SECONDS')
                timeout(time: 5, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                }
            }
        }

        stage('Build Docker Image') {
            steps {
                sh 'docker build -t ${IMAGE_NAME}:${IMAGE_TAG} -t ${IMAGE_NAME}:latest .'
            }
        }

        stage('Push Docker Image') {
            steps {
                withCredentials([usernamePassword(
                        credentialsId: "${DOCKER_CREDENTIALS}",
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_PASS')]) {
                    sh '''
                        set +x
                        echo "$DOCKER_PASS" | docker login -u "$DOCKER_USER" --password-stdin
                        docker push ${IMAGE_NAME}:${IMAGE_TAG}
                        docker push ${IMAGE_NAME}:latest
                        docker logout
                    '''
                }
            }
        }

        stage('Deploy to Kubernetes') {
            steps {
                sh '''
                    chmod +x deploy.sh
                    ./deploy.sh ${IMAGE_NAME}:${IMAGE_TAG}
                '''
            }
        }
    }

    post {
        success {
            echo 'Build, test, image publishing and deployment completed.'
        }
        failure {
            echo 'Pipeline failed. Check the Jenkins stage logs.'
        }
        always {
            // Free disk space on the lab server
            sh 'docker image prune -f || true'
            echo 'Pipeline execution finished.'
        }
    }
}
