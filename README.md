# Démo Terragrunt Stacks (100% local, sans cloud)

Exemple basé sur **Terragrunt 1.0.x** (la fonctionnalité *Stacks*, expérimentale
jusqu'à fin 2025, est **stable depuis la version 1.0**, sortie le 30 mars 2026 —
plus besoin du flag `--experiment stacks`).

Le projet déploie **3 stacks** (`dev`, `staging`, `prod`), chacun composé de
3 *units* réutilisables (`network`, `storage`, `app`) avec dépendances entre elles.
Aucun cloud provider n'est utilisé : tout repose sur le provider `local`
(`hashicorp/local`), qui se contente d'écrire des fichiers JSON sur disque pour
simuler des ressources (VPC, bucket, instance). Vous pouvez donc tester sans
compte AWS/GCP/Azure et sans connexion réseau (hors téléchargement initial du
provider).

## Arborescence

```
.
├── root.hcl                          # backend local + provider "local", inclus par chaque unit
├── units/                            # catalogue de units réutilisables
│   ├── network/                      # simule un VPC
│   ├── storage/                      # simule un bucket
│   └── app/                          # simule une instance, dépend de network + storage
├── stacks/
│   └── environment/
│       └── terragrunt.stack.hcl      # pattern réutilisable "1 environnement" = network+storage+app
└── live/
    └── terragrunt.stack.hcl          # instancie le pattern 3 fois => stacks dev / staging / prod
```

Ce découpage suit exactement le pattern officiel "Nested Stack with Reusable
Patterns" de la doc Terragrunt, mais avec des sources **locales**
(`find_in_parent_folders(...)`) plutôt qu'un dépôt Git distant — pas besoin de
publier un catalogue versionné pour tester.

## Prérequis

- [Terragrunt](https://terragrunt.com) **>= 1.0.2**
- [OpenTofu](https://opentofu.org) >= 1.7 (ou Terraform >= 1.7)
- Aucun compte cloud, aucune credential

```bash
# Exemple d'installation rapide (Linux/macOS)
curl -sSfL --proto '=https' --tlsv1.2 https://terragrunt.com/install | bash
```

## Utilisation

Toutes les commandes se lancent depuis `live/` :

```bash
cd live

# 1. Génère les units à partir des 3 terragrunt.stack.hcl (dev/staging/prod)
#    -> crée .terragrunt-stack/{dev,staging,prod}/...
terragrunt stack generate

# 2. Plan sur l'ensemble des 3 stacks (9 units au total)
terragrunt stack run plan

# 3. Déploie tout (Terragrunt résout l'ordre : network/storage avant app)
terragrunt stack run apply

# 4. Récupère les outputs agrégés de tous les environnements
terragrunt stack output

# 5. Pour ne cibler qu'un seul environnement, par ex. dev :
cd .terragrunt-stack/dev
terragrunt stack run apply

# 6. Nettoyage
cd ../..
terragrunt stack run destroy
terragrunt stack clean   # supprime .terragrunt-stack (le state, lui, est conservé)
```

Après `apply`, vous trouverez par exemple :
`live/.terragrunt-stack/dev/.terragrunt-stack/app/.output/app.json`
contenant un JSON simulant l'instance `dev-app`, avec ses liens vers
`network_id` et `bucket_name` injectés via les `dependency` blocks de Terragrunt.

Le state de chaque unit est stocké de façon stable dans
`.terragrunt-local-state/` (hors de `.terragrunt-stack/`), donc il survit à un
`terragrunt stack clean && terragrunt stack generate` — comportement recommandé
par la doc officielle pour utiliser un state local avec les Stacks.

## Points clés de la version actuelle de Terragrunt illustrés ici

- **`root.hcl`** comme nom de fichier racine (et non plus `terragrunt.hcl`),
  pratique recommandée depuis les dernières versions pour éviter toute ambiguïté
  unit/racine.
- **`stack` blocks imbriqués** (`live/terragrunt.stack.hcl` → `stacks/environment/terragrunt.stack.hcl`)
  pour définir un pattern réutilisable instancié plusieurs fois avec des `values` différentes.
- **`unit` blocks** avec `values` transmises via le fichier auto-généré
  `terragrunt.values.hcl`, relu côté unit avec `read_terragrunt_config(...)`.
- **`dependency` blocks classiques** (stables, pas besoin de flag expérimental)
  entre units générées comme siblings dans `.terragrunt-stack/<env>/.terragrunt-stack/`.
- **State local persistant** via `path_relative_to_include()` /
  `get_parent_terragrunt_dir()`, pour que `terragrunt stack clean` ne fasse pas
  perdre le state.

## Pour aller plus loin

Remplacez simplement le contenu de `units/*/main.tf` par de vraies ressources
(`aws_vpc`, `google_storage_bucket`, etc.) et `provider "local" {}` dans
`root.hcl` par le provider cloud voulu : la structure des stacks et des
dépendances reste identique.
