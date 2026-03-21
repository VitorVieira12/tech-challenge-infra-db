# 🗄️ Tech Challenge - Infraestrutura do Banco de Dados

Repositório responsável pelo provisionamento do banco de dados gerenciado **Amazon RDS PostgreSQL** via Terraform, como parte do Tech Challenge Fase 3 da FIAP.

## 🏗️ Arquitetura

```
┌─────────────────────────────────────────────────────┐
│                    AWS us-east-1                     │
│                                                     │
│  ┌──────────────────────────────────────────────┐  │
│  │                  VPC                         │  │
│  │                                              │  │
│  │  ┌─────────────┐    ┌────────────────────┐  │  │
│  │  │ Public      │    │ RDS PostgreSQL 15   │  │  │
│  │  │ Subnet      │───▶│ tech-challenge-db   │  │  │
│  │  │ (Multi-AZ)  │    │ db.t3.micro (Free)  │  │  │
│  │  └─────────────┘    └────────────────────┘  │  │
│  │                                              │  │
│  │  ┌─────────────────────────────────────┐    │  │
│  │  │ Security Group (rds-sg)             │    │  │
│  │  │ Port 5432 → 0.0.0.0/0              │    │  │
│  │  └─────────────────────────────────────┘    │  │
│  └──────────────────────────────────────────────┘  │
│                                                     │
│  ┌──────────────────┐                              │
│  │ S3 Bucket        │                              │
│  │ Terraform State  │                              │
│  └──────────────────┘                              │
└─────────────────────────────────────────────────────┘
```

## 🛠️ Tecnologias

| Tecnologia | Versão | Propósito |
|---|---|---|
| Terraform | 1.6.0 | Infraestrutura como código |
| AWS RDS | PostgreSQL 15 | Banco de dados gerenciado |
| AWS VPC | - | Rede isolada |
| AWS S3 | - | Estado do Terraform |
| GitHub Actions | - | CI/CD automático |

## 📋 Pré-requisitos

- AWS CLI configurado com credenciais válidas
- Terraform 1.6.0+
- Permissões AWS: AmazonRDSFullAccess, AmazonVPCFullAccess, AmazonS3FullAccess

## 🔐 Secrets necessários (GitHub Actions)

| Secret | Descrição |
|---|---|
| `AWS_ACCESS_KEY_ID` | Chave de acesso AWS |
| `AWS_SECRET_ACCESS_KEY` | Chave secreta AWS |
| `AWS_REGION` | Região AWS (us-east-1) |
| `DB_USERNAME` | Usuário do banco (postgres) |
| `DB_PASSWORD` | Senha do banco |

## 🚀 Deploy

### Automático (CI/CD)
Push para a branch `main` dispara automaticamente:
1. Validação do Terraform (`terraform validate`)
2. Aplicação da infraestrutura (`terraform apply`)
3. Output do endpoint RDS

### Manual
```bash
cd terraform/

# Inicializar com backend S3
terraform init \
  -backend-config="bucket=tech-challenge-tfstate-vitorvieira12" \
  -backend-config="region=us-east-1"

# Visualizar mudanças
terraform plan \
  -var="db_username=postgres" \
  -var="db_password=SUA_SENHA"

# Aplicar
terraform apply \
  -var="db_username=postgres" \
  -var="db_password=SUA_SENHA"

# Obter endpoint
terraform output rds_endpoint
```

### Destruir infraestrutura
Disparar o workflow `Terraform Destroy` via `workflow_dispatch` no GitHub Actions.

## 📦 Recursos provisionados

| Recurso | Configuração |
|---|---|
| VPC | CIDR: 10.0.0.0/16 |
| Subnets públicas | 2 AZs (us-east-1a, us-east-1b) |
| RDS PostgreSQL | db.t3.micro, 20GB SSD |
| Security Group | Ingress 5432 (0.0.0.0/0) |
| DB Subnet Group | Subnets públicas |
| S3 (Terraform state) | tech-challenge-tfstate-vitorvieira12 |

## 📤 Outputs

```hcl
rds_endpoint  # Ex: tech-challenge-db.cyxi4ysc4y33.us-east-1.rds.amazonaws.com:5432
rds_address   # Host do RDS
rds_port      # Porta (5432)
db_name       # Nome do banco (tech_challenge)
```

## 🔄 CI/CD Pipeline

```
Push → main
    ├── terraform fmt -check
    ├── terraform init (com backend S3)
    ├── terraform validate
    └── terraform apply (auto-approve)
        └── Output: RDS endpoint
```

## 📁 Estrutura

```
tech-challenge-infra-db/
├── .github/
│   └── workflows/
│       └── terraform.yml    # Pipeline CI/CD
├── terraform/
│   ├── main.tf              # Backend S3 + provider
│   ├── variables.tf         # Variáveis configuráveis
│   ├── outputs.tf           # Outputs do RDS
│   ├── vpc.tf               # VPC, subnets, security groups
│   └── rds.tf               # Instância RDS PostgreSQL
└── README.md
```

## 🤝 Colaborador avaliador

- **soat-architecture** — adicionado como colaborador para avaliação

## 📌 Decisões de Arquitetura

- **PostgreSQL 15** foi escolhido pela compatibilidade com Spring Boot/Hibernate e suporte a JSONB
- **Publicly accessible = true** foi necessário para comunicação com Lambda serverless e EKS em subnets diferentes
- **backup_retention_period = 1** e **multi_az = false** para conformidade com o AWS Free Tier
- Estado do Terraform armazenado em **S3** para compartilhamento e lock de estado
