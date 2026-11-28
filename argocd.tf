# The apps Argo CD's OIDC client secret stays in this local root, like arc-github-app; its install is in platform/apps/.
# Argo CD reads Secrets labelled part-of argocd. See README, "Argo CD".
resource "kubernetes_secret_v1" "argocd_oidc_authelia" {
  metadata {
    name      = "argocd-oidc-authelia"
    namespace = "argocd"
    labels = {
      "app.kubernetes.io/part-of" = "argocd"
    }
  }

  data = {
    clientSecret = local.home_infra_argocd["authelia_oidc_argocd_client_secret"]
  }

  type = "Opaque"
}
