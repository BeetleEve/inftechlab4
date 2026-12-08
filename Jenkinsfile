pipeline {
    agent any

    stages {
        stage('Clone Repository') {
            steps {
                git branch: 'main',
                    url: 'http://localhost:8088/root/python-lab.git'
            }
        }

        stage('Run Tests') {
            steps {
                sh '''
                    python3 -m venv .venv
                    .venv/bin/pip install -r requirements.txt
                    .venv/bin/pytest --junitxml=report.xml \
                        --cov=text_tool --cov-report=xml --cov-report=html
                '''
            }
        }

        stage('Code Analysis') {
            steps {
                withCredentials([
                    string(
                        credentialsId: 'sonar-token',
                        variable: 'SONAR_TOKEN'
                    )
                ]) {
                    sh '''
                        docker run --rm --network host --user 0 \
                            --volumes-from lab4-jenkins \
                            -w "$WORKSPACE" \
                            -e SONAR_TOKEN \
                            sonarsource/sonar-scanner-cli:latest \
                            -Dsonar.host.url=http://localhost:9000
                    '''
                }
            }
        }

        stage('Build and Push Docker Image') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'nexus-login',
                        usernameVariable: 'NEXUS_USER',
                        passwordVariable: 'NEXUS_PASSWORD'
                    )
                ]) {
                    sh '''
                        docker build -t localhost:5000/python-lab:$BUILD_NUMBER .
                        printf '%s' "$NEXUS_PASSWORD" | docker login localhost:5000 -u "$NEXUS_USER" --password-stdin
                        docker push localhost:5000/python-lab:$BUILD_NUMBER
                        docker logout localhost:5000
                    '''
                }
            }
        }
    }

    post {
        always {
            junit allowEmptyResults: true, testResults: 'report.xml'
            archiveArtifacts allowEmptyArchive: true,
                artifacts: 'coverage.xml,htmlcov/**'
        }
    }
}
