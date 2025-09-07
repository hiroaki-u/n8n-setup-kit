# n8n on GCP Cloud Run + Supabase - Terraform Configuration

個人利用向けの n8n 環境を GCP Cloud Run と Supabase で構築する Terraform 設定です。

## 🔧 Technical Requirements

### 必要なツール

以下のツールがインストールされている必要があります：

- [**Terraform** : Infrastructure as Code ツール](https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli)
- [**Google Cloud SDK**: GCP CLI ツール](https://cloud.google.com/sdk/docs/install?hl=ja)
- [**Task** (Taskfile): タスクランナー（推奨）](https://taskfile.dev/docs/installation)
- [**direnv**: 環境変数管理（推奨）](https://direnv.net/docs/installation.html)

## 📋 前提条件

- GCP プロジェクトが作成済み
- 以下の GCP API が有効化済み：
  - Cloud Run API (`run.googleapis.com`)
  - Secret Manager API (`secretmanager.googleapis.com`)
  - Cloud Storage API (`storage.googleapis.com`)
- Supabase プロジェクトが作成済み

## 🚀 デプロイ手順

### 1. 設定ファイルの準備

```bash
# Supabase 接続情報の tfvars を secrets/ に作成
cp secrets/terraform.tfvars.example secrets/terraform.tfvars

# 必要に応じて編集
vim secrets/terraform.tfvars
```

`secrets/terraform.tfvars` の設定例（アプリケーション固有の設定）：

```hcl
# Supabase 接続情報（実際の値を設定）
initial_db_host     = "db.xxxxxxxxx.supabase.co"
initial_db_user     = "postgres"
initial_db_password = "your-strong-password"
```

`.envrc` でインフラ基盤と Secret IDs を設定：

```bash
# GCP/Terraform基盤設定（変更頻度が低い）
export PROJECT_ID="your-gcp-project-id"
export REGION="asia-northeast1"
export ZONE="asia-northeast1-a"
export TF_BACKEND_BUCKET="your-terraform-state-bucket"

# Secret Manager secret IDs（必要なら変更）
export TF_VAR_db_host_secret_id="n8n-db-host"
export TF_VAR_db_user_secret_id="n8n-db-user"
export TF_VAR_db_password_secret_id="n8n-db-password"
export TF_VAR_encryption_key_secret_id="n8n-encryption-key"
```

### 2. 一括デプロイ

```bash
# バックエンド作成 + 全リソースデプロイ（自動承認）
task auto-build
```

これで以下が自動実行されます：

- Terraform バックエンドバケット作成
- Secrets スタックの初期化・デプロイ
- Project スタックの初期化・デプロイ
- Cloud Run URL の自動取得・再適用

### 3. 個別操作（必要に応じて）

```bash
# 利用可能なタスクを確認
task --list

# 個別にプランを確認
task plan-secrets
task plan-project

# 個別にデプロイ
task apply-secrets
task apply-project

# 全リソース削除
task destroy-all-resources
```

## Supabase 接続情報について

Supabase ダッシュボードの Settings > Database で以下の情報を確認してください：

- **Supabase Host**: `db.xxxxxxxxxx.supabase.co`
- **Supabase User**: `postgres` (デフォルト)
- **Supabase Password**: Supabase プロジェクトのパスワード

これらの情報を `terraform.tfvars` の `initial_db_*` 変数に設定することで、デプロイ時に自動的に Secret Manager に保存されます。

## 🌐 n8n アクセス

数分後、出力された URL から n8n にアクセスできます：

- 初回アクセス時にユーザーアカウントを作成
- ワークフローの作成開始！

## 📁 作成されるリソース

- **Cloud Run Service**: n8n アプリケーション
- **Cloud Storage Bucket**: ファイル保存用
- **Secret Manager Secrets**: データベース接続情報と暗号化キー
- **IAM Bindings**: 必要最小限の権限

## 🗑️ リソース削除

```bash
# 全リソースを削除
task destroy-all-resources
```

## 📚 トラブルシューティング

### Cloud Run サービスが起動しない

- Supabase の接続情報が正しく設定されているか確認
- Secret Manager のシークレットが作成されているか確認

### データベース接続エラー

- Supabase のホスト名、ユーザー名、パスワードを再確認
- Supabase プロジェクトがアクティブか確認

### 権限エラー

- Terraform サービスアカウントの権限を再確認
- gcloud auth で正しいアカウントでログインしているか確認
