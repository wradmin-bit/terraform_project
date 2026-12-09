pipeline {
    agent any

    environment {
        ARM_CLIENT_ID = credentials('AZURE_CLIENT_ID')
        ARM_CLIENT_SECRET = credentials('AZURE_CLIENT_SECRET')
        ARM_SUBSCRIPTION_ID = credentials('AZURE_SUBSCRIPTION_ID')
        ARM_TENANT_ID = credentials('AZURE_TENANT_ID')
    }

    stages {
        stage('Terraform Version') {
            steps {
                sh 'terraform version'
            }
        }
        stage('Terraform Init') {
            steps {
                dir('environments/dev') {
                    sh 'terraform init -input=false'
                }
            }
        }
        stage('Terraform Validate') {
            steps {
                dir('environments/dev') {
                    sh 'terraform validate'
                }
            }
        }
        stage('Terraform Plan') {
            steps {
                dir('environments/dev') {
                    sh 'terraform plan -no-color -input=false | tee tfplan.txt'
                }
            }
        }
    }

    post {
        always {
            archiveArtifacts artifacts: 'environments/dev/tfplan.txt', allowEmptyArchive: true
        }
    }
}
