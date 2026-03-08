# Tech Challenge - Infraestrutura Banco de Dados

Provisionamento de AWS RDS PostgreSQL gerenciado usando Terraform.

## Recursos Provisionados

- AWS RDS PostgreSQL 15
- Multi-AZ para alta disponibilidade
- Backups automáticos (retenção de 7 dias)
- Security Groups
- Subnet Groups
- Parameter Groups otimizados

## Estrutura

```
tech-challenge-infra-db/
├── terraform/
│   ├── main.tf                    # Configuração principal
│   ├── rds.tf                     # Configuração RDS
│   ├── vpc.tf                     # VPC e Subnets
│   ├── security-groups.tf         # Security Groups
│   ├── variables.tf               # Variáveis
│   ├── outputs.tf                 # Outputs
│   └── terraform.tfvars.example   # Exemplo de variáveis
├── migrations/
│   └── V1__initial_schema.sql    # Schema inicial
├── .github/workflows/
│   └── terraform.yml              # CI/CD
└── README.md
```

## Pré-requisitos

- Terraform >= 1.6
- AWS CLI configurado
- Credenciais AWS com permissões adequadas

## Configuração

### 1. Criar terraform.tfvars

```hcl
aws_region = "us-east-1"
db_username = "admin"
db_password = "SuaSenhaSegura123!"  # Use AWS Secrets Manager em produção
db_name = "tech_challenge"
environment = "production"
```

### 2. Inicializar Terraform

```bash
cd terraform
terraform init
```

### 3. Revisar Plano

```bash
terraform plan
```

### 4. Aplicar

```bash
terraform apply
```

## Outputs

Após o apply, você receberá:

```
rds_endpoint = "tech-challenge-db.xxx.us-east-1.rds.amazonaws.com:5432"
rds_database_name = "tech_challenge"
rds_security_group_id = "sg-xxx"
```

## Conexão

```bash
psql -h tech-challenge-db.xxx.us-east-1.rds.amazonaws.com \
     -U admin \
     -d tech_challenge
```

## Migrations

Execute as migrations SQL:

```bash
psql -h <RDS_ENDPOINT> -U admin -d tech_challenge -f migrations/V1__initial_schema.sql
```

## Custos Estimados

- RDS db.t3.micro: ~$15-20/mês (Free Tier elegível por 12 meses)
- Storage 20GB: ~$2.30/mês
- Backups: Inclusos até 20GB

**Total estimado**: ~$17-22/mês (após Free Tier)

## Segurança

- Encryption at rest habilitado
- SSL/TLS obrigatório para conexões
- Security Groups restringem acesso apenas de Lambda e EKS
- Credenciais armazenadas no Secrets Manager

## Monitoramento

- CloudWatch Metrics automáticos
- Enhanced Monitoring (60 segundos)
- Performance Insights habilitado
- Alertas configurados para:
  - CPU > 80%
  - Conexões > 90% do máximo
  - Storage < 10% livre

## Backup e Restore

### Backup Manual

```bash
aws rds create-db-snapshot \
  --db-instance-identifier tech-challenge-db \
  --db-snapshot-identifier tech-challenge-backup-$(date +%Y%m%d)
```

### Restore

```bash
aws rds restore-db-instance-from-db-snapshot \
  --db-instance-identifier tech-challenge-db-restored \
  --db-snapshot-identifier tech-challenge-backup-20260301
```

## Destroy

⚠️ **ATENÇÃO**: Isso irá deletar o banco de dados!

```bash
terraform destroy
```


