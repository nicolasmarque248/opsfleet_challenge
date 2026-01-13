variable "aws_region" {
  type    = string
  default = "us-east-2"
}

variable "cluster_name" {
  type    = string
  default = "startup-eks-karpenter-poc"
}

variable "kubernetes_version" {
  type    = string
  default = "1.34" # latest available in standard support per AWS docs
}

variable "tags" {
  type = map(string)
  default = {
    owner = "platform"
    app   = "eks-karpenter-poc"
    env   = "poc"
  }
}

# Karpenter
variable "karpenter_version" {
  type    = string
  default = "1.8.3"
}

# VPC CIDR
variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}