output "env" {
  value = [
    {
      name  = "OAUTH_CLIENT_ID"
      value = google_iam_oauth_client.this.client_id
    },
    {
      name  = "OAUTH_AUTH_URL"
      value = local.oauth_auth_url
    },
    {
      name  = "OAUTH_TOKEN_URL"
      value = local.oauth_token_url
    },
    {
      name  = "OAUTH_API_URL"
      value = local.oauth_api_url
    },
    {
      // OAuth scopes are conventionally space-delimited.
      name  = "OAUTH_SCOPES"
      value = join(" ", var.scopes)
    }
  ]
}

output "secrets" {
  value = [
    {
      name = "OAUTH_CLIENT_SECRET"
      // Public clients have no credential/secret; emit a single space as a placeholder.
      value = local.is_confidential ? google_iam_oauth_client_credential.this[0].client_secret : " "
    }
  ]
}
