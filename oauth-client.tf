locals {
  // block_ref may contain underscores, which are invalid in an oauth_client_id (lowercase letters, digits, hyphens only).
  sanitized_block_ref = replace(data.ns_workspace.this.block_ref, "_", "-")

  // oauth_client_id is limited to 63 chars; reserve 6 chars ("-" + 5-char random suffix) so the random suffix is never truncated.
  oauth_client_id = "${substr(local.sanitized_block_ref, 0, 57)}-${local.resource_suffix}"

  // oauth_client_credential_id is limited to 32 chars; reserve the same 6 chars for the random suffix.
  oauth_client_credential_id = "${substr(local.sanitized_block_ref, 0, 26)}-${local.resource_suffix}"

  // The GCP resource only supports CONFIDENTIAL_CLIENT or PUBLIC_CLIENT.
  // Web application and Desktop app can securely store a secret => confidential; all others => public.
  confidential_types = ["Web application", "Desktop app"]
  is_confidential    = contains(local.confidential_types, var.type)
  client_type        = local.is_confidential ? "CONFIDENTIAL_CLIENT" : "PUBLIC_CLIENT"

  // display_name is limited to 32 chars.
  display_name = substr(local.block_name, 0, 32)

  // Standard Google OAuth 2.0 / OpenID Connect endpoints (identical for every Google OAuth client).
  // Published at https://accounts.google.com/.well-known/openid-configuration
  oauth_auth_url  = "https://accounts.google.com/o/oauth2/v2/auth"
  oauth_token_url = "https://oauth2.googleapis.com/token"
  oauth_api_url   = "https://openidconnect.googleapis.com/v1/userinfo"
}

resource "google_iam_oauth_client" "this" {
  oauth_client_id = local.oauth_client_id
  location        = "global"
  display_name    = local.display_name
  client_type     = local.client_type

  allowed_grant_types   = ["AUTHORIZATION_CODE_GRANT", "REFRESH_TOKEN_GRANT"]
  allowed_redirect_uris = local.redirect_uris
  allowed_scopes        = var.scopes
}

// Only confidential clients (Web application, Desktop app) receive a client secret.
// Public clients (Android, iOS, Chrome Extension, TVs and Limited Input devices) have no secret.
resource "google_iam_oauth_client_credential" "this" {
  count = local.is_confidential ? 1 : 0

  oauthclient                = google_iam_oauth_client.this.oauth_client_id
  location                   = google_iam_oauth_client.this.location
  oauth_client_credential_id = local.oauth_client_credential_id
  display_name               = local.display_name
}
