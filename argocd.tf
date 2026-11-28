# The apps Argo CD: what stays a local apply (its OIDC Secret, shared locals); the install is in platform/apps/. See README, "Argo CD".

locals {
  argocd_image       = "quay.io/argoproj/argocd:v3.6.2@sha256:bbcc3b6e79c5963439bdc5170f6e20a52365b41878133fac5ce8d6810d2641dc"
  argocd_redis_image = "ecr-public.aws.com/docker/library/redis:8.10.3-alpine@sha256:7958cfbb9d152f87dadfbc89f1b0b15938f0b81ff8982feb327476f4911935c3"

  # Splits name:tag@digest into the chart's {repository, tag}.
  image_parts = "^(?P<repository>[^:]+):(?P<tag>.+)$"

  argocd_server = "https://kubernetes.default.svc"


  argocd_namespaces = {
    apps       = "apps"
    auth       = "auth"
    monitoring = "monitoring"
  }



}

# Traefik's ClusterIP: Argo CD reaches Authelia in-cluster instead of hairpinning through the router.
data "kubernetes_service_v1" "ingress" {
  metadata {
    name      = "ingress-svc"
    namespace = "apps"
  }
}

# The install moved to platform/apps/argocd-apps-install.yaml, synced by the platform Argo CD (ADR 0037, stage 6c).
removed {
  from = helm_release.argocd
  lifecycle {
    destroy = false
  }
}

# The OIDC client secret stays in this local root, like arc-github-app; Argo CD reads Secrets labelled part-of argocd.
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

# Its AppProject and Applications moved to platform/rbac/argocd-apps/ (templates/applications.yaml), synced by the platform Argo CD (ADR 0037, stage 6b).
removed {
  from = helm_release.argocd_apps
  lifecycle {
    destroy = false
  }
}

# Its Roles moved to platform/rbac/argocd-apps/, synced by the platform Argo CD (ADR 0037, stage 2).
removed {
  from = kubernetes_role_v1.argocd_controller
  lifecycle {
    destroy = false
  }
}

removed {
  from = kubernetes_role_binding_v1.argocd_controller
  lifecycle {
    destroy = false
  }
}

removed {
  from = kubernetes_role_v1.argocd_server
  lifecycle {
    destroy = false
  }
}

removed {
  from = kubernetes_role_binding_v1.argocd_server
  lifecycle {
    destroy = false
  }
}
