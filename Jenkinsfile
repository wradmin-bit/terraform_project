pipeline {
    agent any

    environment {
        ARM_CLIENT_ID = credentials('azure-client-id')
        ARM_CLIENT_SECRET = credentials('azure-client-secret')
        ARM_SUBSCRIPTION_ID = credentials('azure-subscription-id')
        ARM_TENANT_ID = credentials('azure-tenant-id')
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
