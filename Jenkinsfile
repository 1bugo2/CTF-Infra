pipeline {
    agent any
    tools {
        terraform 'terraform' 
    }
    parameters {
        booleanParam(
            name: 'DESTROY_INFRA', 
            defaultValue: false, 
            description: 'Check to tear down AWS resources'
        )
    }
    environment {
        AWS_ACCESS_KEY_ID     = credentials('aws-access-key')
        AWS_SECRET_ACCESS_KEY = credentials('aws-secret-key')
    }

    stages {
        // Stage 1: Terraform execution (provisioning & deployment)
        stage('Infrastructure') {
            steps {
                dir('terraform') {
                    script {
                        // Terraform init with error handling
                        def initStatus = sh(script: 'terraform init', returnStatus: true)
                        if (initStatus != 0) {
                            error "Terraform init failed [exit code ${initStatus}]"
                        }

                        // Terraform apply with error handling
                        def applyStatus = sh(script: 'terraform apply -auto-approve', returnStatus: true)
                        if (applyStatus != 0) {
                            error "Terraform apply failed [exit code ${applyStatus}]"
                        }

                        // Capture vulnerable instance IP
                        env.VULN_IP = sh(script: "terraform output -raw ctf_instance_public_ip", returnStdout: true).trim()
                        if (!env.VULN_IP) {
                            error "Failed to capture vulnerable instance IP from Terraform output"
                        }

                        echo "Terraform completed successfully. Vulnerable instance IP: ${env.VULN_IP}"
                    }
                }
            }
        }

        // Stage 2: Generate plugin config for CTFd
        stage('Prepare Plugin Artifact') {
            steps {
                script {
                    if (!env.VULN_IP) {
                        error "VULN_IP not set. Cannot generate config.json for plugin."
                    }

                    sh "mkdir -p ctfd/plugin/reachability_validator"
                    sh """
                        echo '{"vulnerable_instance_ip": "${env.VULN_IP}", "status": "deployed"}' \
                        > ctfd/plugin/reachability_validator/config.json
                    """
                    echo "SUCCESS: Vulnerable IP saved to ctfd/plugin/reachability_validator/config.json"
                }
            }
        }
    }

    post {
        always {
            script {
                if (params.DESTROY_INFRA) {
                    dir('terraform') {
                        def destroyStatus = sh(script: 'terraform destroy -auto-approve', returnStatus: true)
                        if (destroyStatus != 0) {
                            echo "WARNING: Terraform destroy failed [exit code ${destroyStatus}]"
                        } else {
                            echo "Terraform destroy completed successfully"
                        }
                    }
                }
            }
        }
        failure {
            echo "Pipeline failed. Check above logs for error codes and stage details."
        }
        success {
            echo "Pipeline completed successfully."
        }
    }
}