# Interruption queue (Spot, rebalancing, etc). Karpenter docs reference settings.interruptionQueue. :contentReference[oaicite:3]{index=3}
resource "aws_sqs_queue" "karpenter_interruption" {
  name = var.cluster_name
  tags = local.tags
}

# IAM role for Karpenter controller via EKS Pod Identity (modern pattern)
module "karpenter" {
  source  = "terraform-aws-modules/eks/aws//modules/karpenter"
  version = "~> 20.0"

  cluster_name = module.eks.cluster_name

  enable_v1_permissions           = true
  enable_pod_identity             = true
  create_pod_identity_association = true

  # Karpenter needs this queue name for interruption handling
  queue_name = aws_sqs_queue.karpenter_interruption.name

  tags = local.tags
}

# Install Karpenter via OCI Helm chart (public.ecr.aws/karpenter/karpenter) :contentReference[oaicite:4]{index=4}
resource "helm_release" "karpenter" {
  name      = "karpenter"
  namespace = "kube-system"

  repository = "oci://public.ecr.aws/karpenter"
  chart      = "karpenter"
  version    = var.karpenter_version

  values = [
    yamlencode({
      settings = {
        clusterName        = var.cluster_name
        interruptionQueue  = aws_sqs_queue.karpenter_interruption.name
      }

      serviceAccount = {
        name = "karpenter"
      }

      controller = {
        resources = {
          requests = {
            cpu    = "200m"
            memory = "256Mi"
          }
        }
      }
    })
  ]

  depends_on = [
    module.eks,
    module.karpenter
  ]
}