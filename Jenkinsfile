pipeline {
  agent any
  stages {
    stage('Terraform Version & Format') {
      steps {
        sh 'terraform version'
        
      }
    }
      stage('Terraform Init') {
        steps {
          sh 'terraform init -backend=false -input=false'
        }
      }
      stage('Terraform Validate') {
        steps {
          sh 'terraform validate'
        }
      }
    }
          
}
