#!/bin/bash
# =============================================
# User Data Script for Jenkins CI/CD Server - Amazon Linux
# =============================================

set -e  # Exit on any error

# Update system
sudo yum update -y

# ----------------------------
# Install Java 17 (Amazon Corretto)
# ----------------------------
echo "📦 Installing Java 17..."
sudo yum install -y java-17-amazon-corretto-devel
java -version

# ----------------------------
# Install Maven
# ----------------------------
echo "📦 Installing Maven..."
sudo yum install -y maven
mvn -version

# ----------------------------
# Install required packages
# ----------------------------
echo "📦 Installing required packages..."
sudo yum install -y \
    git \
    unzip \
    jq \
    wget \
    curl

# ----------------------------
# Docker Setup
# ----------------------------
echo "🐳 Installing and configuring Docker..."
sudo yum install -y docker
sudo service docker start
sudo systemctl enable docker
sudo usermod -aG docker ec2-user
sudo usermod -aG docker jenkins

# ----------------------------
# Jenkins Installation for Amazon Linux
# ----------------------------
echo "🚀 Installing Jenkins..."
sudo wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
sudo rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io.key
sudo yum install -y jenkins

# Add jenkins to docker group
sudo usermod -aG docker jenkins

# Configure Jenkins
sudo sed -i 's/JENKINS_PORT=8080/JENKINS_PORT=${jenkins_port}/' /etc/sysconfig/jenkins

# Increase Jenkins memory
sudo sed -i 's/JENKINS_JAVA_OPTIONS=".*"/JENKINS_JAVA_OPTIONS="-Djava.awt.headless=true -Xmx2048m -Xms512m"/' /etc/sysconfig/jenkins

sudo systemctl enable jenkins
sudo systemctl start jenkins

# ----------------------------
# AWS CLI v2
# ----------------------------
echo "📡 Installing AWS CLI v2..."
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip -q awscliv2.zip
sudo ./aws/install

# ----------------------------
# kubectl
# ----------------------------
echo "⚙️ Installing kubectl..."
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# ----------------------------
# eksctl
# ----------------------------
echo "📊 Installing eksctl..."
curl --silent --location "https://github.com/weaveworks/eksctl/releases/latest/download/eksctl_$(uname -s)_amd64.tar.gz" | tar xz -C /tmp
sudo mv /tmp/eksctl /usr/local/bin

# ----------------------------
# Helm
# ----------------------------
echo "📦 Installing Helm..."
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# ----------------------------
# Configure AWS CLI with credentials
# ----------------------------
echo "🔐 Configuring AWS CLI..."
mkdir -p /home/ec2-user/.aws
cat > /home/ec2-user/.aws/config << EOF
[default]
region = ap-south-1
output = json
EOF

cat > /home/ec2-user/.aws/credentials << EOF
[default]

EOF

# Also configure for jenkins user
sudo mkdir -p /var/lib/jenkins/.aws
sudo cat > /var/lib/jenkins/.aws/config << EOF
[default]
region = ap-south-1
output = json
EOF

sudo cat > /var/lib/jenkins/.aws/credentials << EOF
[default]
 
EOF

sudo chown -R jenkins:jenkins /var/lib/jenkins/.aws
sudo chmod 600 /var/lib/jenkins/.aws/credentials

# ----------------------------
# Create scripts directory
# ----------------------------
mkdir -p /home/ec2-user/scripts

# ----------------------------
# Create kubectl configuration script
# ----------------------------
cat > /home/ec2-user/scripts/configure-k8s.sh << 'EOF'
#!/bin/bash
# Script to configure kubectl for EKS cluster

CLUSTER_NAME="${eks_cluster_name}"
REGION="ap-south-1"

echo "Configuring kubectl for EKS cluster: $CLUSTER_NAME"
aws eks update-kubeconfig --region $REGION --name $CLUSTER_NAME

# Test configuration
echo "Testing kubectl configuration..."
kubectl get nodes
EOF

chmod +x /home/ec2-user/scripts/configure-k8s.sh

# ----------------------------
# Create Jenkins setup script
# ----------------------------
cat > /home/ec2-user/scripts/setup-jenkins.sh << 'EOF'
#!/bin/bash
# Wait for Jenkins to start completely
sleep 60

JENKINS_URL="http://localhost:${jenkins_port}"
JENKINS_INITIAL_PASSWORD=$(sudo cat /var/lib/jenkins/secrets/initialAdminPassword 2>/dev/null || echo "jenkins")

echo "============================================="
echo "✅ Jenkins Setup Complete!"
echo "📝 Jenkins URL: $JENKINS_URL"
echo "🔑 Initial Admin Password: $JENKINS_INITIAL_PASSWORD"
echo "============================================="

# Display public IP for access
PUBLIC_IP=$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)
echo "🌐 Public Access URL: http://$PUBLIC_IP:${jenkins_port}"
echo "🔑 Admin Password: $JENKINS_INITIAL_PASSWORD"
EOF

chmod +x /home/ec2-user/scripts/setup-jenkins.sh

# ----------------------------
# Set permissions
# ----------------------------
sudo chown -R ec2-user:ec2-user /home/ec2-user/scripts

# ----------------------------
# Run Jenkins setup script in background
# ----------------------------
nohup /home/ec2-user/scripts/setup-jenkins.sh > /home/ec2-user/jenkins-setup.log 2>&1 &

# ----------------------------
# Create initial Jenkins configuration with 6 executors
# ----------------------------
echo "⚙️ Configuring Jenkins with 6 executors..."
sleep 30  # Wait for Jenkins to create initial config

sudo systemctl stop jenkins

# Create optimized Jenkins config
sudo cat > /var/lib/jenkins/config.xml << EOF
<?xml version='1.1' encoding='UTF-8'?>
<hudson>
  <disabledAdministrativeMonitors/>
  <version>2.440.3</version>
  <numExecutors>6</numExecutors>
  <mode>NORMAL</mode>
  <useSecurity>false</useSecurity>
  <authorizationStrategy class="hudson.security.AuthorizationStrategy$Unsecured"/>
  <securityRealm class="hudson.security.SecurityRealm$None"/>
</hudson>
EOF

sudo chown jenkins:jenkins /var/lib/jenkins/config.xml
sudo systemctl start jenkins

# ----------------------------
# Create info file
# ----------------------------
cat > /home/ec2-user/INSTALLATION_INFO.txt << EOF
✅ CICD Environment Setup Complete!

📋 Installed Tools:
- Java 17 (Amazon Corretto)
- Maven
- Git
- Docker
- Jenkins (Port: ${jenkins_port})
- AWS CLI v2
- kubectl
- eksctl
- Helm

🔧 Next Steps:
1. Access Jenkins: http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4):${jenkins_port}
2. Get initial admin password: sudo cat /var/lib/jenkins/secrets/initialAdminPassword
3. Configure kubectl: ./scripts/configure-k8s.sh

📝 Notes:
- EKS Cluster: ${eks_cluster_name}
- Region: ap-south-1
- Database: flightbooking-db
- Jenkins Executors: 6 (optimized)
- Security: Disabled for initial setup
EOF

echo "============================================="
echo "✅ CICD Environment Setup Complete!"
echo "📋 Check /home/ec2-user/INSTALLATION_INFO.txt for details"
echo "============================================="