module "react-app" {
  source = "./modules/react-app"

  # variaveis que o módulo exige
  # o namespace deve existir previamente no cluster
  # nome da aplicaçao
  app_name = var.app_name
  # ambiente de deploy (ex: dev/prod)
  environment = var.environment
  # namespace do deploy
  namespace = var.namespace
  # nome da imagem do docker
  image = var.image
  # lista de variaveis de ambiente do container (chave/valor)
  env_vars = var.env_vars
  # lista de ingresses
  ingresses_raw = var.ingresses_raw
  # registry server (ex: git.ufes.br:10000)
  registry_server = var.registry_server
  # registry username/password (ex: deploy-token)
  registry_username = var.registry_username
  registry_password = var.registry_password
  # porta de destino no container para onde o service encaminha (padrao: 3000)
  targetport = var.targetport
  # boolean de para utilizar anotações de cookies grandes no ingress
  ingress_big_cookies = var.ingress_big_cookes
}

module "spring-app" {
  source = "./modules/spring-app"

  # variaveis que o módulo exige
  # o namespace deve existir previamente no cluster
  # nome da aplicaçao
  app_name = var.app_name
  # ambiente de deploy (ex: dev/prod)
  environment = var.environment
  # namespace do deploy
  namespace = var.namespace
  # nome da imagem do docker
  image = var.image
  # lista de variaveis de ambiente do container (chave/valor)
  env_vars = var.env_vars
  # lista de ingresses
  ingresses_raw = var.ingresses_raw
  # registry server (ex: git.ufes.br:10000)
  registry_server = var.registry_server
  # registry username/password (ex: deploy-token)
  registry_username = var.registry_username
  registry_password = var.registry_password
  # porta de destino no container para onde o service encaminha (padrao: 3000)
  targetport = var.targetport
  # boolean para habilitar ou desabilitar os probes (padrão habilitado)
  enable_probes = var.enable_probes
}

# ==============================================================================
# EXEMPLO DE CHAMADA DO MÓDULO E DESCRIÇÃO DAS VARIÁVEIS
# ==============================================================================
#
# module "rabbitmq-app-exemplo" {
#   source = "./modules/rabbitmq-app"
#
#   # ---  VARIÁVEIS EXIGIDAS (REQUIRED)  ---
#
#   # Nome da aplicação e do deployment. Ex: "rabbitmq-csw"
#   app_name = "rabbitmq-csw"
#
#   # Nome do namespace K8s pré-existente onde os recursos serão criados.
#   namespace = "minha-namespace-existente"
#
#   # IP virtual (VIP) a ser alocado para o serviço LoadBalancer do MetalLB. Ex: "172.18.255.200"
#   virtual_ip = "172.18.255.200"
#
#   # --- VARIÁVEIS OPCIONAIS / CONFIGURAÇÕES GERAIS ---
#
#   # Imagem Docker do RabbitMQ. Padrão se não informado: "rabbitmq:3-management"
#   # image = "rabbitmq:3-management"
#
#   # Lista de variáveis de ambiente do container em bloco de texto (formato CHAVE=VALOR, uma por linha)
#   # env_vars = <<EOF
#   # RABBITMQ_DEFAULT_USER=admin
#   # RABBITMQ_DEFAULT_PASS=minhasenhasegura
#   # EOF
#
#   # --- VARIÁVEIS DE AUTENTICAÇÃO DO REGISTRO (OPCIONAL) ---
#   # Utilizado para o image_pull_secret caso a imagem esteja em um registro privado
#   # registry_server   = "git.ufes.br:10000"
#   # registry_username = "deploy-token"
#   # registry_password = "sua-senha-de-deploy"
#
#   # --- CONFIGURAÇÕES DE STORAGE / SIDECAR RCLONE (OPCIONAL) ---
#
#   # Ativa/desativa a montagem de volume via sidecar S3/MinIO rodando rclone. (Padrão: true)
#   # storage_s3 = true
#
#   # URL/Endpoint do S3 para conexão do rclone. Ex: "https://minio.ufes.br"
#   # s3_url = "https://minio.ufes.br"
#
#   # Usuário / Access Key do S3
#   # s3_user = "meu-usuario-s3"
#
#   # Senha / Secret Key do S3 (Sensível)
#   # s3_pwd = "minha-senha-s3"
#
#   # Nome do bucket alvo no S3/MinIO
#   # s3_bucket_name = "rabbitmq-backups"
#
#   # Caminho interno do RabbitMQ onde o volume do S3 será montado. (Padrão: "/var/lib/rabbitmq")
#   # storage_mount_path = "/var/lib/rabbitmq"
#
#   # --- CONFIGURAÇÃO DE EXPOSIÇÃO / INGRESS (OPCIONAL) ---
#   # Lista de domínios (hosts) do Ingress separados por quebra de linha
#   # ingresses_raw = "rabbitmq.meudominio.com"
# }

module "rabbitmq-app" {
  source = "./modules/rabbitmq-app"

  app_name           = var.app_name
  namespace          = var.namespace
  virtual_ip         = var.virtual_ip
  image              = var.image
  env_vars           = var.env_vars
  registry_server    = var.registry_server
  registry_username  = var.registry_username
  registry_password  = var.registry_password
  storage_s3         = var.storage_s3
  s3_url             = var.s3_url
  s3_user            = var.s3_user
  s3_pwd             = var.s3_pwd
  s3_bucket_name     = var.s3_bucket_name
  storage_mount_path = var.storage_mount_path
  ingresses_raw      = var.ingresses_raw
}



