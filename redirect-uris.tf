// Support Nullstone interpolation tokens within redirect_uris, e.g.
//   "https://{{ NULLSTONE_APP }}-{{ NULLSTONE_ENV }}.example.com/callback"
//
// The ns_env_variables data source resolves `{{ TOKEN }}` references against the env
// variables it is given. We expose the standard NULLSTONE_* tokens, feed each redirect
// uri through the data source keyed by index, then map the interpolated results back to
// a list (in the original order).
locals {
  interpolation_tokens = {
    NULLSTONE_STACK = data.ns_workspace.this.stack_name
    NULLSTONE_ENV   = data.ns_workspace.this.env_name
    NULLSTONE_APP   = data.ns_workspace.this.block_name
    NULLSTONE_BLOCK = data.ns_workspace.this.block_name
  }

  redirect_uri_inputs = { for idx, uri in var.redirect_uris : "REDIRECT_URI_${idx}" => uri }
}

data "ns_env_variables" "redirect_uris" {
  input_env_variables = merge(local.interpolation_tokens, local.redirect_uri_inputs)
  input_secrets       = {}
}

locals {
  redirect_uris = [
    for idx in range(length(var.redirect_uris)) :
    data.ns_env_variables.redirect_uris.env_variables["REDIRECT_URI_${idx}"]
  ]
}
