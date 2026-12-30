# RoomBook API — Infrastructure as Code avec Terraform

Dépôt du TP **Infrastructure as Code avec Terraform** : déploiement de l'environnement RoomBook (réseau Docker isolé, PostgreSQL persisté, Adminer et application `roombook-api`) via Terraform et le provider `kreuzwerker/docker`.

## Arborescence

```text
roombook-api/
├── .dockerignore
├── Dockerfile
├── pom.xml
├── src/main/java/com/roombook/App.java
└── infra/
    ├── .gitignore
    ├── .terraform.lock.hcl
    ├── versions.tf          # Version Terraform (>= 1.6) et provider Docker (~> 3.0)
    ├── variables.tf         # environnement, ports_adminer, version_app, db_password
    ├── main.tf              # Réseau, module base_donnees, image et conteneur roombook
    ├── outputs.tf           # environnement, reseau, url_adminer, sortie_roombook
    ├── terraform.tfvars     # Valeurs non secrètes
    ├── graphe.dot           # Graphe de dépendances généré (terraform graph)
    └── modules/
        └── base_donnees/    # Module PostgreSQL + Adminer + volume persistant
            ├── versions.tf
            ├── variables.tf
            ├── main.tf
            └── outputs.tf
```

## Prérequis

- Terraform `>= 1.6`
- Docker Desktop démarré

## Utilisation

```powershell
cd infra

# Fournir le mot de passe PostgreSQL hors du code (jamais versionné)
$env:TF_VAR_db_password = "Un-Mot-De-Passe-Solide"

terraform init
terraform validate
terraform plan
terraform apply

# Consulter les sorties
terraform output
terraform output sortie_roombook
```

Sur Linux / macOS / Git Bash :

```bash
export TF_VAR_db_password='Un-Mot-De-Passe-Solide'
```

## Multi-environnements (workspaces)

| Environnement | Workspace | Port Adminer |
| :--- | :--- | :--- |
| `dev` | `default` | `8080` |
| `recette` | `recette` | `8081` |
| `prod` | `prod` | `8082` |

```bash
terraform workspace new recette
terraform apply

terraform workspace new prod
terraform apply
```

## Nettoyage

```bash
terraform workspace select recette && terraform destroy
terraform workspace select prod && terraform destroy
terraform workspace select default
terraform workspace delete recette
terraform workspace delete prod
terraform destroy
```

## Notes

- Les fichiers `.terraform/` et `*.tfstate*` sont exclus via [`infra/.gitignore`](infra/.gitignore).
- Le fichier `infra/.terraform.lock.hcl` est versionné pour figer la version exacte du provider.
- Le bloc `build` de `docker_image.roombook` utilise `version = "2"` (BuildKit) pour la compatibilité avec Docker Desktop récent.
