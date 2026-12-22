pipeline {
    agent any
    options { disableConcurrentBuilds() }
    triggers { pollSCM('H/2 * * * *') }
    environment {
        NAME = 'shopcalc-46'
        PORT = '8046'
        REG_NO = 'FA23-BSE-046'
    }
    stages {
        stage('Build')   { steps { sh 'mvn -B clean compile' } }
        stage('Test') {
            steps { sh 'mvn -B test' }
            post { always { junit 'target/surefire-reports/*.xml' } }
        }
        stage('Package') {
            steps {
                sh 'mvn -B package -DskipTests'
                archiveArtifacts 'target/shopcalc.jar'
            }
        }
        stage('Docker Image') { steps { sh 'docker build -t $NAME:$BUILD_NUMBER .' } }
        stage('Approval') {
            steps {
                timeout(time: 10, unit: 'MINUTES') { input 'Deploy this build?' }
            }
        }
        stage('Deploy') {
            steps {
                sh 'docker rm -f $NAME || true'
                sh 'docker run -d --name $NAME --restart unless-stopped -e REG_NO=$REG_NO -p $PORT:8080 $NAME:$BUILD_NUMBER'
            }
        }
        stage('Smoke Test') {
            steps {
                sh '''
                  sleep 5
                  test "$(curl -sf "http://localhost:$PORT/score?x=5")" = "22"
                  test "$(curl -sf "http://localhost:$PORT/score?x=10")" = "37"
                '''
            }
        }
    }
    post {
        success { echo "SUCCESS: build ${BUILD_NUMBER} deployed" }
        failure { echo "FAILED: build ${BUILD_NUMBER}, check the red stage" }
        always  { sh 'docker image prune -af' }
    }
}
