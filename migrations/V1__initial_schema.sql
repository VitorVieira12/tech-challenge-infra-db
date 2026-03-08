-- Tech Challenge Database Schema
-- PostgreSQL 15

-- Enable extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Clientes Table
CREATE TABLE IF NOT EXISTS clientes (
    id BIGSERIAL PRIMARY KEY,
    nome VARCHAR(255) NOT NULL,
    cpf_cnpj VARCHAR(14) NOT NULL UNIQUE,
    contato VARCHAR(255) NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_clientes_cpf_cnpj ON clientes(cpf_cnpj);
CREATE INDEX idx_clientes_ativo ON clientes(ativo);

-- Veiculos Table
CREATE TABLE IF NOT EXISTS veiculos (
    id BIGSERIAL PRIMARY KEY,
    placa VARCHAR(7) NOT NULL UNIQUE,
    marca VARCHAR(50) NOT NULL,
    modelo VARCHAR(50) NOT NULL,
    ano INTEGER NOT NULL,
    cliente_id BIGINT NOT NULL REFERENCES clientes(id),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_veiculos_placa ON veiculos(placa);
CREATE INDEX idx_veiculos_cliente_id ON veiculos(cliente_id);

-- Pecas_Insumos Table
CREATE TABLE IF NOT EXISTS pecas_insumos (
    id BIGSERIAL PRIMARY KEY,
    nome VARCHAR(255) NOT NULL,
    descricao TEXT,
    preco DECIMAL(10,2) NOT NULL CHECK (preco >= 0),
    quantidade_estoque INTEGER NOT NULL DEFAULT 0 CHECK (quantidade_estoque >= 0),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_pecas_nome ON pecas_insumos(nome);

-- Servicos Table
CREATE TABLE IF NOT EXISTS servicos (
    id BIGSERIAL PRIMARY KEY,
    descricao TEXT NOT NULL,
    preco DECIMAL(10,2) NOT NULL CHECK (preco >= 0),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Ordens_Servico Table
CREATE TABLE IF NOT EXISTS ordens_servico (
    id BIGSERIAL PRIMARY KEY,
    cliente_id BIGINT NOT NULL REFERENCES clientes(id),
    veiculo_id BIGINT NOT NULL REFERENCES veiculos(id),
    status VARCHAR(30) NOT NULL DEFAULT 'RECEBIDA',
    observacoes TEXT,
    valor_total_orcamento DECIMAL(10,2) NOT NULL DEFAULT 0,
    data_inicio_execucao TIMESTAMP,
    data_finalizacao TIMESTAMP,
    data_entrega TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_status CHECK (status IN ('RECEBIDA', 'EM_DIAGNOSTICO', 'AGUARDANDO_APROVACAO', 'EM_EXECUCAO', 'FINALIZADA', 'ENTREGUE'))
);

CREATE INDEX idx_os_cliente_id ON ordens_servico(cliente_id);
CREATE INDEX idx_os_veiculo_id ON ordens_servico(veiculo_id);
CREATE INDEX idx_os_status ON ordens_servico(status);
CREATE INDEX idx_os_created_at ON ordens_servico(created_at);

-- Ordem_Servico_Itens Table (Servicos)
CREATE TABLE IF NOT EXISTS ordem_servico_itens (
    id BIGSERIAL PRIMARY KEY,
    ordem_servico_id BIGINT NOT NULL REFERENCES ordens_servico(id) ON DELETE CASCADE,
    servico_id BIGINT NOT NULL REFERENCES servicos(id),
    quantidade INTEGER NOT NULL DEFAULT 1 CHECK (quantidade > 0),
    preco_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_os_itens_ordem_id ON ordem_servico_itens(ordem_servico_id);

-- Ordem_Servico_Pecas Table
CREATE TABLE IF NOT EXISTS ordem_servico_pecas (
    id BIGSERIAL PRIMARY KEY,
    ordem_servico_id BIGINT NOT NULL REFERENCES ordens_servico(id) ON DELETE CASCADE,
    peca_insumo_id BIGINT NOT NULL REFERENCES pecas_insumos(id),
    quantidade INTEGER NOT NULL CHECK (quantidade > 0),
    preco_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_os_pecas_ordem_id ON ordem_servico_pecas(ordem_servico_id);

-- Trigger para atualizar updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_clientes_updated_at BEFORE UPDATE ON clientes FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_veiculos_updated_at BEFORE UPDATE ON veiculos FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_pecas_updated_at BEFORE UPDATE ON pecas_insumos FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_servicos_updated_at BEFORE UPDATE ON servicos FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_os_updated_at BEFORE UPDATE ON ordens_servico FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Insert sample data (optional for testing)
INSERT INTO clientes (nome, cpf_cnpj, contato, ativo) VALUES
    ('João Silva', '12345678901', 'joao@email.com', true),
    ('Maria Santos', '98765432109', 'maria@email.com', true)
ON CONFLICT DO NOTHING;

INSERT INTO servicos (descricao, preco) VALUES
    ('Troca de óleo', 150.00),
    ('Alinhamento e balanceamento', 200.00),
    ('Revisão completa', 500.00)
ON CONFLICT DO NOTHING;

INSERT INTO pecas_insumos (nome, descricao, preco, quantidade_estoque) VALUES
    ('Óleo 5W30', 'Óleo sintético 5W30', 80.00, 50),
    ('Filtro de óleo', 'Filtro de óleo original', 35.00, 100),
    ('Pastilha de freio', 'Pastilha de freio dianteira', 120.00, 30)
ON CONFLICT DO NOTHING;


