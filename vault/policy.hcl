# Vault policy for the app — least privilege
# Only allows reading app secrets, nothing else

path "secret/data/app/*" {
  capabilities = ["read", "list"]
}

path "secret/metadata/app/*" {
  capabilities = ["read", "list"]
}

# Deny everything else explicitly
path "*" {
  capabilities = ["deny"]
}
