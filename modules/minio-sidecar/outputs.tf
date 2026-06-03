output "sidecar_name" {
  value       = "s3-sidecar"
  description = "Name for the sidecar container"
}

output "sidecar_image" {
  # https://rclone.org/
  # Rclone is a command-line program to manage files on cloud storage. It is a feature-rich alternative to cloud vendors' web storage interfaces
  # Users call rclone "The Swiss army knife of cloud storage", and "Technology indistinguishable from magic".
  value       = "rclone/rclone:latest"
  description = "Docker image for the rclone sidecar"
}

output "sidecar_args" {
  value = [
    "mount", # Comando principal para montar o armazenamento remoto como um disco local
    "minio:${var.s3_bucket_name}", # Especifica o remote (definido como minio) e o bucket alvo a ser montado
    "/data", # Caminho do diretório local (dentro do sidecar) onde os arquivos ficarão visíveis
    "--vfs-cache-mode", "writes", # Habilita cache de arquivos para escrita, sendo exigido por algumas aplicações para manipular arquivos
    "--dir-cache-time", "60s", # Tempo de vida útil do cache da estrutura do diretório para mapear novos arquivos vindos diretamente do bucket mais rápido
    "--allow-other", # Permite que processos de outros usuários/containers dentro do pod consigam acessar essa montagem
    "--allow-non-empty", # Permite executar o processo de montagem mesmo que a pasta de destino /data não esteja completamente vazia
    "--dir-perms", "0777", # Define controle total de permissões de leitura, escrita e execução (travessia) em diretórios
    "--file-perms", "0666", # Define permissões de leitura e escrita (sem execução) para arquivos
    "--umask", "0000" # Desabilita a máscara de criação de arquivos para garantir que as permissões de dir-perms e file-perms sejam aplicadas à risca
  ]
  description = "Arguments to pass to the rclone sidecar container"
}

output "secret_name" {
  value       = kubernetes_secret_v1.rclone_config.metadata[0].name
  description = "Name of the secret containing S3 credentials"
}

output "volume_name" {
  value       = "s3-data"
  description = "Name of the shared volume"
}

output "sidecar_mount_path" {
  value       = "/data"
  description = "Path where the bucket is mounted inside the sidecar"
}
