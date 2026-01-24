Since you've switched to SCM (Source Code Management) in your Jenkins job configuration, Jenkins will automatically handle the cloning and cleaning of your workspace before the pipeline even starts.

Removing the manual git clone makes your pipeline cleaner and prevents "double-cloning." Here is the updated Jenkinsfile with those sections removed and the paths adjusted to reflect the root of your repository.

Groovy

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
        SSH_KEY_FILE          = "${HOME}/.ssh/terraform-generated.pem"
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
                    }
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
                    sh "mkdir -p ctfd_plugin/reachability_validator"

                    // Generate config.json dynamically
                    sh """
                    echo '{
                        "vulnerable_instance_ip": "${env.VULN_IP}",
                        "status": "deployed"
                    }' > ctfd_plugin/reachability_validator/config.json
                    """

                    echo "SUCCESS: Vulnerable IP saved to ctfd_plugin/reachability_validator/config.json"
                }
            }
        }

        stage('Deploy CTFd Plugin & Config') {
            steps {
                script {
                    // Copy plugin folder to /tmp on EC2
                    sh """
                    scp -o StrictHostKeyChecking=no -i "${SSH_KEY_FILE}" -r ${WORKSPACE}/ctfd_plugin ${EC2_USER}@${VULN_IP}:/tmp/ctfd_plugin
                    """

                    // Move plugin folder to /opt with sudo
                    sh """
                    ssh -o StrictHostKeyChecking=no -i "${SSH_KEY_FILE}" ${EC2_USER}@${VULN_IP} \
                    "sudo mkdir -p /opt/CTFd/CTFd/plugins/reachability_validator && sudo mv /tmp/ctfd_plugin/* /opt/CTFd/CTFd/plugins/reachability_validator/"
                    """

                    // Restart Docker container
                    sh """
                    ssh -o StrictHostKeyChecking=no -i "${SSH_KEY_FILE}" ${EC2_USER}@${VULN_IP} "sudo docker restart ctfd"
                    """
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