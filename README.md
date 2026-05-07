# Guia - Conexão OKE ao Autonomous DB via IAM Workload Identity

# 1. Visão Geral

Este documento descreve o processo para conectar aplicações Java executadas no Oracle Kubernetes Engine (OKE) a Buckets provisionados na OCI, utilizando autenticação IAM via Principal Identity, eliminando a necessidade de gerenciamento de senhas.

---

# 2. Requisitos necessários

## 2.1. Policies a nível de Tenancy 

Para permitir o gerenciamento de objetos no bucket, é necessário configurar policies específicas (Veja a documentação de visão geral do Bucket no Confluence). 

```sql
# Escrever policies aqui
```

## 2.2. Cluster OKE
Requisitos do Cluster:
1. Cluster no mesmo compartment que será usado para o Bucket
2. Versão Kubernetes: 1.30 ou superior.
3. Workload Identity habilitado no cluster.
4. Acesso via Cloud Shell ou kubectl local configurado.

## 2.3. Bucket Configurado
Para que seja possível conectar ao bucket da forma descrita nesse guia, os pontos a seguir devem ser observados.

### 2.3.1. Provisionar o Autonomous Database
1. ... ( a definir)


## 3. Aplicação Java

### 3.1. Dependências Maven (pom.xml)
As dependências maven utilizadas podem ser encontradas [nesse repositório](https://github.com/maricvm/poc-conexao-oke-adb/blob/main/pom.xml).

O código usado encontra-se disponível [nesse repositório](https://github.com/maricvm/poc-conexao-oke-adb/blob/main/generatedbtoken.java). Atualize a connection string com os valores do seu ADB.

```java
 // ATUALIZAR COM OS DADOS DO SEU ADB
    private static final String DATABASE_URL = 
        "jdbc:oracle:thin:@" +
        "(description=" +
          "(retry_count=20)" +
          "(retry_delay=3)" +
          "(address=" +
            "(protocol=tcps)" +
            "(port=1521)" +
            "(host=<seu-host>.adb.sa-saopaulo-1.oraclecloud.com)" +
          ")" +
          "(connect_data=" +
            "(service_name=<seu-service-name>_medium.adb.oraclecloud.com)" +
          ")" +
          "(security=" +
            "(ssl_server_dn_match=yes)" +
            "(ssl_server_cert_dn=\"CN=adb.sa-saopaulo-1.oraclecloud.com, O=Oracle Corporation, L=Redwood City, ST=California, C=US\")" +
          ")" +
        ")";
```

### 3.3. Scripts de Automação

O projeto conta com dois scripts principais localizados na pasta `scripts/`:

#### 3.3.1 Build e Push (Execução Local)
O script `scripts/build-and-push.sh` é responsável por compilar a aplicação, construir a imagem Docker e enviá-la para o Container Registry (OCIR).

Antes de executar o script deve-se configurar devidamente o .env, para que o script saiba em qual OCR deve ser feito o upload da imagem. 

**Uso:**
```bash
./scripts/build-and-push.sh <VERSAO>
```

#### 3.3.2 Deploy (Execução no Cluster)
O script `scripts/deploy.sh` realiza o deploy da aplicação no cluster Kubernetes. Este script deve ser executado em um ambiente com acesso ao cluster (kubectl configurado).

Antes de executar o script deve-se configurar devidamente o .env, para que o script saiba em qual OCR deve ser feito o upload da imagem. Além disso, o arquivo .env deve estar na mesma pasta que será executado o script. 

**Uso:**
```bash
./scripts/deploy.sh
```

## 4. Testes e Validação

### 4.1. Execução
```bash
# 1. Dar permissão de execução aos scripts
chmod +x scripts/*.sh

# 2. Build e Push da imagem (Local)
./scripts/build-and-push.sh 0.1

# 3. Deploy no Cluster (Requer kubectl configurado) ou rodar o script dentro do cluster através do cloud shell
./scripts/deploy.sh 0.1
```

### 4.2. Acompanhar Logs
```bash
# Logs em tempo real
kubectl logs deployment/${POD_NAME} -n ${NAMESPACE} -f

# Verificar status do pod
kubectl get pods -n ${NAMESPACE}

# Descrever pod para troubleshooting
kubectl describe pod -l app=${POD_NAME}t -n ${NAMESPACE}
```

### 4.3. Acompanhar logs do APP
Acompanhe os logs do App e veja as operações ocorrendo no Bucket