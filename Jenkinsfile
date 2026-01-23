pipeline {
    agent any
    tools {
        terraform 'terraform' 
    }
    parameters {
        booleanParam(name: 'DESTROY_INFRA', defaultValue: false, description: 'Check to tear down AWS resources')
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
                    sh 'terraform init'
                    sh 'terraform apply -auto-approve'
                    script {
                        env.VULN_IP = sh(script: "terraform output -raw ctf_instance_public_ip", returnStdout: true).trim()
                    }
                }
            }
        }

        // Stage 2: Passing Terraform outputs to the Python/CTFd layer
        stage('Prepare Plugin Artifact') {
            steps {
                script {
                    sh "mkdir -p ctfd/plugin/reachability_validator"
                    sh """
                        echo '{"vulnerable_instance_ip": "${env.VULN_IP}", "status": "deployed"}' > ctfd/plugin/reachability_validator/config.json
                    """
                    echo "SUCCESS: IP ${env.VULN_IP} saved to config.json"
                }
            }
        }
    }

    post {
        always {
            script {
                if (params.DESTROY_INFRA) {
                    dir('terraform') {
                        sh 'terraform destroy -auto-approve'
                    }
                }
            }
        }
    }
}