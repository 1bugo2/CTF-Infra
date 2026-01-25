pipeline {
    agent any
    tools {
        terraform 'terraform'
    }
    parameters {
        booleanParam(name: 'DESTROY_INFRA', defaultValue: false, description: 'Tear down AWS resources after run')
    }

    environment {
        AWS_ACCESS_KEY_ID     = credentials('aws-access-key')
        AWS_SECRET_ACCESS_KEY = credentials('aws-secret-key')
        EC2_USER              = 'ubuntu'
        SSH_KEY_FILE          = "${HOME}/.ssh/ctf-terraform.pem"
    }

    stages {
        // 'Checkout Project' stage removed as SCM handles this automatically

        stage('Infrastructure (Terraform)') {
            steps {
                // Assuming terraform folder is in the root of your repo
                dir('terraform') {
                    sh 'terraform init'
                    sh 'terraform apply -auto-approve'
                    script {
                        // Capture EC2 public IP
                        env.VULN_IP = sh(script: "terraform output -raw ctf_instance_public_ip", returnStdout: true).trim()
                        env.CTFD_IP = sh(script: "terraform output -raw ctfd_instance_public_ip", returnStdout: true).trim()
                        
                        if (!env.VULN_IP || !env.CTFD_IP) {
                            error "Terraform outputs missing: VULN_IP=${env.VULN_IP}, CTFD_IP=${env.CTFD_IP}"
                        }
                    }
                }
            }
        }
        stage('Run Validation Script on Instance') {
            steps {
                script {
                    sh """
                    ssh -o StrictHostKeyChecking=no -i "${SSH_KEY_FILE}" ${EC2_USER}@${VULN_IP} 'bash -s' < "${WORKSPACE}/bash/validate_vuln.sh" 2>&1
                    """
                }
            }
        }
        stage('Prepare Plugin Artifact') {
            steps {
                script {
                    if (!env.VULN_IP) {
                        error "VULN_IP not set. Cannot generate config.json for plugin."
                    }

                    // Create plugin folder locally in the workspace
                    sh "mkdir -p ${WORKSPACE}/ctfd/plugin/reachability_validator"

                    // Generate config.json dynamically
                    sh """
                    echo '{
                        "vulnerable_instance_ip": "${env.VULN_IP}",
                        "status": "deployed"
                    }' > "${WORKSPACE}/ctfd/plugin/reachability_validator/config.json"
                    """

                    echo "SUCCESS: Vulnerable IP saved to ${WORKSPACE}/ctfd/plugin/reachability_validator/config.json"
                }
            }
        }

        stage('Deploy CTFd Plugin & Config') {
            steps {
                script {
                    // Copy plugin folder to /tmp on EC2
                    sh """
                    scp -o StrictHostKeyChecking=no -i "${SSH_KEY_FILE}" -r "${WORKSPACE}/ctfd/plugin/reachability_validator/"* ${EC2_USER}@${CTFD_IP}:/tmp/ctfd_plugin
                    """

                    // Move plugin folder to /opt with sudo
                    sh """
                    ssh -o StrictHostKeyChecking=no -i "${SSH_KEY_FILE}" ${EC2_USER}@${CTFD_IP} \
                    "sudo mkdir -p /opt/ctf-infrastructure/ctfd/reachability_validator && sudo mv /tmp/ctfd_plugin/* /opt/ctf-infrastructure/ctfd/reachability_validator"
                    """

                    // re-configuring docker
                    sh """
                    ssh -o StrictHostKeyChecking=no -i "${SSH_KEY_FILE}" ${EC2_USER}@${CTFD_IP} 'bash -s' < "${WORKSPACE}/ctfd/setup_validate_plugin.sh"
                    """
                }
            }
    
        }

        stage('Summary') {
            steps {
                script {
                    echo "================================================="
                    echo "CTFd is available at:"
                    echo "http://${env.CTFD_IP}:8000"
                    echo ""
                    echo "Admin panel:"
                    echo "http://${env.CTFD_IP}:8000/admin"
                    echo "================================================="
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