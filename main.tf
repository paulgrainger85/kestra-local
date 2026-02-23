terraform {
  required_providers {
    kestra = {
      source  = "kestra-io/kestra"
      version = "~> 1.0.2"
    }
  }
}

# Provider uses environment variables by default if names match:
# KESTRA_USER, KESTRA_PASSWORD, KESTRA_URL
provider "kestra" {
  # mandatory, the Kestra webserver/standalone URL
  url = "http://localhost:8080"

  # optional basic auth username
  username = var.kestra_user

  # optional basic 
  password = var.kestra_pass

  tenant_id = "main"

}


resource "kestra_namespace" "dev_teams" {
  for_each = toset(["support", "testing", "solutions"])

  namespace_id = each.key
  description  = "Managed by Terraform for ${each.key} team"
}

resource "kestra_namespace_secret" "genai_key" {
  namespace    = kestra_namespace.dev_teams["support"].namespace_id
  secret_key   = "gemini-api-key"
  secret_value = var.genai_api_key
}

resource "kestra_namespace_secret" "pylon_key" {
  namespace    = kestra_namespace.dev_teams["support"].namespace_id
  secret_key   = "pylon-api-key"
  secret_value = var.pylon_api_key 
}

resource "kestra_namespace_secret" "gcp_key" {
  namespace    = kestra_namespace.dev_teams["support"].namespace_id
  secret_key   = "gcp-key"
  secret_value = file("confs/cloudrun.json")
}


# Variables to bridge the .env file to Terraform
variable "genai_api_key" { type = string }
variable "pylon_api_key" { type = string }
variable "kestra_user" { type = string }
variable "kestra_pass" { type = string }
