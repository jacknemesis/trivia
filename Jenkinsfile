// Despliegue continuo de la API de Triblia en la VM triblia-api (LookerHost).
// Jenkins corre en la misma VM (red y Docker del host) y revisa GitHub cada
// 2 minutos: cada commit en main se prueba, se construye y se despliega.
// Los secretos viven solo en el servidor (/opt/triblia), nunca en el repo.
pipeline {
  agent any
  options {
    disableConcurrentBuilds()
    buildDiscarder(logRotator(numToKeepStr: '20'))
    timeout(time: 30, unit: 'MINUTES')
  }
  triggers { pollSCM('H/2 * * * *') }
  environment {
    COMPOSE = 'docker compose -f deploy/docker-compose.yml'
  }
  stages {
    stage('Pruebas') {
      steps {
        sh 'docker build --target test -f deploy/Dockerfile -t triblia-api:test .'
      }
    }
    stage('Imagen') {
      steps {
        sh '$COMPOSE build api'
      }
    }
    stage('Desplegar') {
      steps {
        sh '''
          $COMPOSE up -d --remove-orphans
          for i in $(seq 1 30); do
            if curl -fsS http://127.0.0.1/healthz; then echo; echo "Desplegado"; exit 0; fi
            sleep 2
          done
          $COMPOSE logs --tail 80 api
          exit 1
        '''
      }
    }
  }
  post {
    always { sh 'docker image prune -f >/dev/null || true' }
  }
}
