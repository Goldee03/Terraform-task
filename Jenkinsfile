pipeline {
    agent any

    parameters {
        choice(
            name: 'ACTION',
            choices: ['apply', 'destroy'],
            description: 'Select Terraform Action'
        )
    }

    stages {

        stage('Terraform Init') {
            steps {
                withCredentials([[
                    $class: 'AmazonWebServicesCredentialsBinding',
                    credentialsId: '1'
                ]]) {
                    bat 'terraform init'
                }
            }
        }
        
        stage('Backup Terraform State') {
            steps {
                withCredentials([[
                    $class: 'AmazonWebServicesCredentialsBinding',
                    credentialsId: '1'
                ]]) {
                    bat '''
                    @echo off

                    for /f %%i in ('powershell -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set TIMESTAMP=%%i

                    echo Creating backup of current Terraform state...

                    aws s3 cp ^
                    s3://my-tf-state-demo-today/terraform.tfstate ^
                    s3://my-tf-state-demo-today/state-backup/terraform-%TIMESTAMP%-build-%BUILD_NUMBER%.tfstate

                    echo Backup completed successfully.
                    '''
                }
            }
        }
        stage('Terraform Format') {
            steps {
                bat 'terraform fmt -check'
            }
        }

        stage('Terraform Validate') {
            steps {
                withCredentials([[
                    $class: 'AmazonWebServicesCredentialsBinding',
                    credentialsId: '1'
                ]]) {
                    bat 'terraform validate'
                }
            }
        }

        stage('Terraform Plan') {
            when {
                expression { params.ACTION == 'apply' }
            }

            steps {
                withCredentials([[
                    $class: 'AmazonWebServicesCredentialsBinding',
                    credentialsId: '1'
                ]]) {
                    bat 'terraform plan -out=tfplan'
                }
            }
        }

        stage('Terraform Apply') {
            when {
                expression { params.ACTION == 'apply' }
            }

            steps {
                input message: 'Do you want to apply the Terraform changes?'

                withCredentials([[
                    $class: 'AmazonWebServicesCredentialsBinding',
                    credentialsId: '1'
                ]]) {
                    bat 'terraform apply -auto-approve tfplan'
                }
            }
        }

        stage('Terraform Destroy') {
            when {
                expression { params.ACTION == 'destroy' }
            }

            steps {
                input message: 'Do you want to destroy the Terraform infrastructure?'

                withCredentials([[
                    $class: 'AmazonWebServicesCredentialsBinding',
                    credentialsId: '1'
                ]]) {
                    bat 'terraform destroy -auto-approve'
                }
            }
        }
    }

    post {

        always {
            echo 'Pipeline Finished'
        }

        success {
            echo 'Terraform execution completed successfully.'
        }

        failure {
            echo 'Terraform execution failed.'
        }
    }
}