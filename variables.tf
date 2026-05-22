variable "app_metadata" {
  description = <<EOF
Nullstone automatically injects metadata from the app module into this module through this variable.
This variable is a reserved variable for capabilities.
EOF

  type    = map(string)
  default = {}
}

variable "type" {
  description = <<EOF
The OAuth application type for this client.
Refer to "Application types" in https://support.google.com/cloud/answer/15549257.
One of: Web application, Android, Chrome Extension, iOS, TVs and Limited Input devices, Desktop app.

The underlying GCP resource only models a client type of CONFIDENTIAL_CLIENT or PUBLIC_CLIENT.
"Web application" and "Desktop app" are treated as confidential (they receive a client secret);
all other types are treated as public (no client secret).
EOF

  type    = string
  default = "Web application"

  validation {
    condition = contains([
      "Web application",
      "Android",
      "Chrome Extension",
      "iOS",
      "TVs and Limited Input devices",
      "Desktop app",
    ], var.type)
    error_message = "type must be one of: Web application, Android, Chrome Extension, iOS, TVs and Limited Input devices, Desktop app."
  }
}

variable "redirect_uris" {
  description = <<EOF
List of URIs that are allowed to redirect back when the authorization process is completed.

Each value supports interpolation of the following Nullstone tokens:
`{{ NULLSTONE_STACK }}`, `{{ NULLSTONE_ENV }}`, `{{ NULLSTONE_APP }}`, `{{ NULLSTONE_BLOCK }}`.
For example: "https://{{ NULLSTONE_APP }}-{{ NULLSTONE_ENV }}.example.com/callback".
EOF

  type    = list(string)
  default = []
}

variable "scopes" {
  description = "List of scopes that the OAuth client is allowed to request during OAuth flows."
  type        = list(string)
  default     = ["openid", "email", "profile"]
}
