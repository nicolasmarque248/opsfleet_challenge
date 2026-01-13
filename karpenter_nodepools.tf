resource "kubernetes_manifest" "ec2_node_class" {
  manifest = {
    apiVersion = "karpenter.k8s.aws/v1"
    kind       = "EC2NodeClass"
    metadata = {
      name = "default"
    }
    spec = {
      amiFamily = "AL2023"
      role      = module.karpenter.node_iam_role_name

      subnetSelectorTerms = [
        { tags = { "karpenter.sh/discovery" = var.cluster_name } }
      ]

      securityGroupSelectorTerms = [
        { tags = { "karpenter.sh/discovery" = var.cluster_name } }
      ]

      tags = merge(local.tags, {
        "karpenter.sh/discovery" = var.cluster_name
      })
    }
  }

  depends_on = [helm_release.karpenter]
}

resource "kubernetes_manifest" "nodepool_amd64_spot" {
  manifest = {
    apiVersion = "karpenter.sh/v1"
    kind       = "NodePool"
    metadata = {
      name = "amd64-spot"
    }
    spec = {
      template = {
        metadata = {
          labels = {
            "workload-arch" = "amd64"
            "workload-capacity" = "spot"
          }
        }
        spec = {
          nodeClassRef = {
            group = "karpenter.k8s.aws"
            kind  = "EC2NodeClass"
            name  = kubernetes_manifest.ec2_node_class.manifest.metadata.name
          }
          requirements = [
            { key = "kubernetes.io/arch",          operator = "In", values = ["amd64"] },
            { key = "kubernetes.io/os",            operator = "In", values = ["linux"] },
            { key = "karpenter.sh/capacity-type",  operator = "In", values = ["spot"] },

            # keep it sane for POC: common modern x86 families
            { key = "node.kubernetes.io/instance-type", operator = "In",
              values = ["m7i.large", "c7i.large", "m6i.large", "c6i.large", "t3.large"] }
          ]
        }
      }

      limits = {
        cpu    = "200"
        memory = "400Gi"
      }

      disruption = {
        consolidationPolicy = "WhenEmptyOrUnderutilized"
        consolidateAfter    = "1m"
      }
    }
  }

  depends_on = [helm_release.karpenter]
}

resource "kubernetes_manifest" "nodepool_arm64_spot" {
  manifest = {
    apiVersion = "karpenter.sh/v1"
    kind       = "NodePool"
    metadata = {
      name = "arm64-spot"
    }
    spec = {
      template = {
        metadata = {
          labels = {
            "workload-arch" = "arm64"
            "workload-capacity" = "spot"
          }
        }
        spec = {
          nodeClassRef = {
            group = "karpenter.k8s.aws"
            kind  = "EC2NodeClass"
            name  = kubernetes_manifest.ec2_node_class.manifest.metadata.name
          }
          requirements = [
            { key = "kubernetes.io/arch",         operator = "In", values = ["arm64"] },
            { key = "kubernetes.io/os",           operator = "In", values = ["linux"] },
            { key = "karpenter.sh/capacity-type", operator = "In", values = ["spot"] },

            # Graviton families (examples)
            { key = "node.kubernetes.io/instance-type", operator = "In",
              values = ["m7g.large", "c7g.large", "t4g.large", "m6g.large", "c6g.large"] }
          ]
        }
      }

      limits = {
        cpu    = "200"
        memory = "400Gi"
      }

      disruption = {
        consolidationPolicy = "WhenEmptyOrUnderutilized"
        consolidateAfter    = "1m"
      }
    }
  }

  depends_on = [helm_release.karpenter]
}