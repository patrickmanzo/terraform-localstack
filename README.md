# LocalStack AWS Infrastructure with Terraform

This project provides a comprehensive, production-ready infrastructure-as-code (IaC) solution using Terraform to provision a scalable, secure, and highly available cloud environment. The architecture is designed to support modern containerized applications and data services.

---

## 🛠️ Core Technologies

- **Terraform**: Declarative infrastructure provisioning.
- **LocalStack**: Local AWS cloud service emulator for rapid, cost-effective development and testing.
- **AWS**: Target cloud provider for production environments.
- **Docker & Docker Compose**: Containerization and orchestration for local development.

---

## 🏗️ Infrastructure Architecture

- **VPC (Virtual Private Cloud)**: Multi-AZ VPC with public and private subnets, Internet Gateways (IGW), and highly available NAT Gateways for secure outbound connectivity.
- **EKS (Elastic Kubernetes Service)**: Secure Kubernetes cluster with managed node groups, autoscaling, enforced IMDSv2, and control plane logging for compliance and observability.
- **RDS (Relational Database Service)**: Modules for PostgreSQL and Oracle, configured for multi-AZ high availability, storage encryption, and backup policies.
- **S3 (Simple Storage Service)**: Private S3 buckets with public access blocks, server-side encryption, versioning, lifecycle policies, and dedicated log buckets.
- **IAM (Identity and Access Management)**: Flexible IAM module for custom policies and roles, including IRSA for EKS.
- **EC2 (Elastic Cloud Compute)**: Base EC2 instance (e.g., bastion host) demonstrating connectivity and security group principles.

---

## 🧑‍💻 Local Development Environment

This project is configured to work out-of-the-box with LocalStack, enabling local development and testing without incurring any cloud costs.

### Prerequisites

- Docker & Docker Compose
- Terraform CLI (version 1.5.0 or newer)
- Bash, Zsh, or WSL (Windows)

---

## 🚀 Setup

### 1. Configure LocalStack

Create a `.env` file in the project root (add to `.gitignore`):

```env
SERVICES=s3,ec2,eks,rds,iam,secretsmanager,dynamodb
AWS_ACCESS_KEY_ID=test
AWS_SECRET_ACCESS_KEY=test
AWS_DEFAULT_REGION=us-east-1
FORCE_PATH_STYLE=true
```

### 2. Start LocalStack

```sh
docker-compose up -d
```

### 3. Run Terraform

```sh
cd envs/dev
terraform init
terraform plan
terraform apply
```

> **Note:** The `eks` and `rds` modules in the dev environment require a LocalStack Pro license for full emulation. For this labs, both are disabled.

---

## ☁️ Deployment to AWS Production

> ⚠️ **WARNING:**  
> The dev environment configuration is NOT suitable for production. It lacks security controls and uses dummy values.

### Critical Refactoring for `envs/prod`

- **Remote State:** Configure an S3 backend with DynamoDB locking in `envs/prod/main.tf` for secure state storage.
- **Authentication:** Remove hardcoded `access_key` and `secret_key` from the provider block. Use IAM Roles for CI/CD.
- **Security Group Rules:** Review all security groups.
- **Environment-Specific Variables:**
  - Set `multi_az = true` for all RDS instances.
  - Set `skip_final_snapshot = false` and `enable_deletion_protection = true` for production databases.
  - Set `force_destroy_on_delete = false` for production S3 buckets.
  - Set `enable_public_endpoint_access = false` for the EKS cluster.
  - Specify production-appropriate `instance_types` and scaling for EKS and EC2.

### Production Deployment Workflow

```sh
cd envs/prod
terraform init
terraform plan
terraform apply
```

---

## 📁 Project Structure

```
.
├── docker-compose.yaml
├── .env
├── envs/
│   ├── dev/
│   └── prod/
├── modules/
│   ├── ec2/
│   ├── eks/
│   ├── iam/
│   ├── rds/
│   ├── s3/
│   └── vpc/
```

---

## 📦 Terraform Outputs

After a successful `terraform apply`, the following key values will be displayed and stored in the state file:

- VPC IDs and Subnet IDs
- Public IP Addresses (e.g., bastion host)
- S3 Bucket Names and ARNs
- Database Endpoints and Secret ARNs
- EKS Cluster Endpoint and OIDC Provider ARN (if provisioned)

---

## 📚 References & Best Practices

- [Terraform Documentation](https://www.terraform.io/docs)
- [LocalStack Documentation](https://docs.localstack.cloud/)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)

PTBR Version 🇧🇷

# LocalStack AWS Infrastructure with Terraform

Este projeto oferece uma solução completa e pronta para produção de infraestrutura como código (IaC) usando Terraform, capaz de provisionar ambientes em nuvem escaláveis, seguros e altamente disponíveis. A arquitetura foi desenhada para suportar aplicações modernas e serviços de dados, com módulos reutilizáveis e ambientes separados, seguindo as melhores práticas do mercado.

---

## 🛠️ Tecnologias Principais

- **Terraform**: Provisionamento declarativo de infraestrutura.
- **LocalStack**: Emulador local de serviços AWS para desenvolvimento e testes rápidos.
- **AWS**: Provedor de nuvem alvo para ambientes de produção.
- **Docker & Docker Compose**: Containerização e orquestração do ambiente local.

---

## 🏗️ Arquitetura da Infraestrutura

- **VPC (Virtual Private Cloud)**: Multi-AZ, com subnets públicas e privadas, Internet Gateway (IGW) e NAT Gateway para alta disponibilidade e segurança.
- **EKS (Elastic Kubernetes Service)**: Cluster Kubernetes seguro, com node groups gerenciados, autoscaling e IMDSv2. Logging do control plane habilitado.
- **RDS (Relational Database Service)**: Módulos para PostgreSQL e Oracle, configurados para alta disponibilidade, criptografia e backups.
- **S3 (Simple Storage Service)**: Buckets privados, com bloqueio de acesso público, criptografia, versionamento e políticas de ciclo de vida. Logs em bucket dedicado.
- **IAM (Identity and Access Management)**: Criação flexível de políticas e roles, incluindo IRSA para EKS.
- **EC2 (Elastic Cloud Compute)**: Instância base (exemplo: bastion host), demonstrando conectividade e princípios de segurança.

---

## 🧑‍💻 Ambiente de Desenvolvimento Local

O projeto está pronto para uso com LocalStack, permitindo desenvolvimento e testes e emulação sem custos de nuvem.

### Pré-requisitos

- Docker & Docker Compose
- Terraform CLI (>= 1.5.0)
- Bash, Zsh ou WSL (Windows)

---

## 🚀 Setup Rápido

### 1. Configurar LocalStack

Crie um arquivo `.env` na raiz do projeto (adicione ao `.gitignore`):

```env
SERVICES=s3,ec2,eks,rds,iam,secretsmanager,dynamodb
AWS_ACCESS_KEY_ID=test
AWS_SECRET_ACCESS_KEY=test
AWS_DEFAULT_REGION=us-east-1
FORCE_PATH_STYLE=true
```

### 2. Iniciar LocalStack

```sh
docker-compose up -d
```

### 3. Provisionar com Terraform

```sh
cd envs/dev
terraform init
terraform plan
terraform apply
```

> **Nota:** Os módulos `eks` e `rds` exigem LocalStack Pro. Os mesmos se encontram desabilitados para este lab.

---

## ☁️ Deploy em Produção AWS

> ⚠️ **Atenção:**  
> A configuração do ambiente `dev` NÃO é adequada para produção. Refatore antes de usar em ambiente real!

### Checklist de Refatoração para `envs/prod`

- **Remote State:** Configure backend S3 com locking DynamoDB.
- **Autenticação:** Remova `access_key` e `secret_key` do provider. Use IAM Roles.
- **Regras de Segurança:** Revise todas as regras de security groups e rotas.
- **Variáveis de Ambiente:**
  - `multi_az = true` para RDS.
  - `skip_final_snapshot = false` e `enable_deletion_protection = true` para bancos e loadbalancers.
  - `force_destroy_on_delete = false` para buckets S3.
  - `enable_public_endpoint_access = false` para EKS.
  - Ajuste `instance_types` e escalabilidade para EKS/EC2.

### Workflow de Deploy

```sh
cd envs/prod
terraform init
terraform plan
terraform apply
```

---

## 📁 Estrutura do Projeto

```
.
├── docker-compose.yaml
├── .env
├── envs/
│   ├── dev/
│   └── prod/
├── modules/
│   ├── ec2/
│   ├── eks/
│   ├── iam/
│   ├── rds/
│   ├── s3/
│   └── vpc/
```

---

## 📦 Terraform Outputs

Após o `terraform apply`, os principais outputs disponíveis:

- IDs da VPC e Subnets
- IPs públicos (ex: bastion host)
- Nomes e ARNs de buckets S3
- Endpoints de banco de dados e ARNs de secrets
- Endpoint do EKS e OIDC Provider ARN (se provisionado)