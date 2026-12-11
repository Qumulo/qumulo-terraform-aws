#MIT License

#Copyright (c) 2026 Qumulo, Inc.

#Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the Software), to deal 
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is 
# furnished to do so, subject to the following conditions =

#The above copyright notice and this permission notice shall be included in all 
#copies or substantial portions of the Software.

#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR 
#IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, 
#FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE 
#AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER 
#LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, 
#OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE 
#SOFTWARE.

variable "additional_security_group_ids" {
  description = "OPTIONAL: Use for adding custom ingress rules beyond those the provider creates"
  type        = list(string)
  default     = null
  nullable    = true
}

variable "admin_pwd_or_secrets_arn" {
  type        = string
  sensitive   = true
  description = "Provide either a plaintext administrator password or an AWS Secrets Manager ARN."

  validation {
    condition = (
      # Option A: Valid AWS Secrets Manager ARN Format
      can(regex("^arn:aws:secretsmanager:[a-z0-9-]+:[0-9]{12}:secret:.+$", var.admin_pwd_or_secrets_arn)) ||

      # Option B: Plaintext Password Criteria (broken into simple, absolute checks)
      # Option B: Plaintext Password Criteria
      (
        length(var.admin_pwd_or_secrets_arn) >= 8 &&
        length(var.admin_pwd_or_secrets_arn) <= 128 &&
        can(regex("[A-Z]", var.admin_pwd_or_secrets_arn)) &&  # At least one uppercase letter
        can(regex("[a-z]", var.admin_pwd_or_secrets_arn)) &&  # At least one lowercase letter
        can(regex("[^a-zA-Z]", var.admin_pwd_or_secrets_arn)) # At least one character that is NOT a letter (number or symbol)
      )
    )
    error_message = "The admin_pwd_or_secrets_arn must be either a valid AWS Secrets Manager ARN, or a password that is 8-128 characters long containing at least one uppercase letter, one lowercase letter, and one number or special character."
  }
}

variable "allow_cidrs" {
  description = "OPTIONAL: CIDR blocks allowed to access the cluster"
  type        = list(string)
  default     = null
  nullable    = true
}

variable "ami_id" {
  description = "OPTIONAL: AMI ID for cluster nodes. If omitted, the default Qumulo AMI (Ubuntu 24.04) is used. Supports Ubuntu and RHEL 8, 9, and 10 AMIs. See aws-custom-images.md for details."
  type        = string
  default     = null
  nullable    = true
}

variable "ami_parameter_name" {
  description = "OPTIONAL: AWS Systems Manager Parameter Store parameter name to lookup the AMI. Takes priority over ami_id if provided."
  type        = string
  default     = null

  validation {
    condition     = var.ami_parameter_name == null || can(regex("^[a-zA-Z0-9/_.-]+$", var.ami_parameter_name))
    error_message = "The ami_parameter_name must be a valid Parameter Store parameter name."
  }
}

variable "audit_logging" {
  description = "OPTIONAL: Send Qumulo audit logs to AWS CloudWatch logs."
  type        = bool
  default     = false
}

variable "bucket_name_prefix" {
  description = "OPTIONAL: User defined string to pre-pend to the bucket names."
  type        = string
  default     = null
  nullable    = true
}

variable "cluster_dns_name" {
  description = "OPTIONAL: DNS Name for the cluster.  Leave null to automatically pickup the QDNS or NLB DNS name."
  type        = string
  default     = null
  nullable    = true
}

variable "cluster_fqdn" {
  description = "OPTIONAL: Fully qualified domain name for Qumulo DNS"
  type        = string
  default     = null
  validation {
    condition = var.cluster_fqdn == null || try(
      length(var.cluster_fqdn) <= 64 &&
      can(regex("^(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\\.)+[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$", var.cluster_fqdn)), false

    )
    error_message = "The fqdn must use lowercase, may contain . and -, but not start or end with . or -"
  }
}

variable "cluster_iam_role_arn" {
  type        = string
  default     = null
  nullable    = true
  description = "OPTIONAL: When set, the provider performs no IAM writes for that role — no creation, policy updates, tagging, or deletion — and instead launches instances with your role's instance profile"

  validation {
    condition     = var.cluster_iam_role_arn == null || can(regex("^arn:aws:iam::[0-9]{12}:role/.+$", var.cluster_iam_role_arn))
    error_message = "Must be either null or a valid AWS IAM ARN for the role the cluster will use."
  }
}

variable "cluster_name" {
  description = "Cluster name (2-15 alphanumeric characters). Used as a prefix for AWS resources created for this cluster."
  type        = string
  nullable    = false
}

variable "cluster_product_type" {
  description = "Cluster storage product type (immutable after creation). HOT: Optimized for frequently accessed data. COLD: Optimized for archival/infrequently accessed data."
  type        = string
  nullable    = false
}

variable "cluster_security_group_id" {
  description = "OPTIONAL: Bring-your-own security group ID for cluster nodes. When set, the provider will not create or modify a cluster security group; you must pre-create it in the VPC owner account with the rules documented in the Bring-your-own Security Groups guide. Required together with provisioner_security_group_id. Required for RAM-shared subnets where the consumer account cannot create security groups in the owner's VPC."
  type        = string
  default     = null
  nullable    = true
}

variable "cluster_stall_window_minutes" {
  description = "OPTIONAL: The time after which Terraform will abondon the provider deployment if the Qumulo cluster is not progressing with the deployment. In minutes."
  type        = number
  default     = 20
  nullable    = false
}

variable "cluster_version" {
  description = "OPTIONAL: Qumulo software version. Defaults to latest. Immutable after creation. Upgrade version via cluster UI/API."
  type        = string
  default     = null
  nullable    = true
}

variable "deletion_protection" {
  description = "Enables EC2 Termination protection and prevents Terraform from destroying non-empty S3 Buckets"
  type        = bool
  default     = true
}

variable "deployment_name" {
  description = "Cluster name (2-15 alphanumeric characters). Used as a prefix for AWS resources created for this cluster."
  type        = string
  nullable    = false
}

variable "dkv_disk_size_gb" {
  description = "OPTIONAL: Size in GiB of each DKV disk on every node, 4 to 128. Defaults to 4 on a new cluster; null keeps an existing cluster's size. Above 4 needs Qumulo Core 7.11.0 or later and can't be combined with node_hooks_files.override_file. Can only grow, and only in the same apply as a change to node_replacement_when_changed."
  type        = number
  default     = null
  nullable    = true
}

variable "ec2_key_pair" {
  description = "EC2 key pair name for SSH access to cluster nodes"
  type        = string
  nullable    = false
}

# terraform-docs-ignore
variable "extended_node_capacity" {
  description = "OPTIONAL: Use only under guidance from Qumulo. Allows soft_capacity_limit_tb up to 10000TB per node on any instance type, within the 50000TB cluster limit. Requires dkv_disk_size_gb above 4, which needs Qumulo Core 7.11.0 or later."
  type        = bool
  default     = null
  nullable    = true
}

variable "floating_ip_count" {
  description = "OPTIONAL: Number of floating IPs. Must be 0, or between 3 and 100. NOT applicable with multi-AZ deployments."
  type        = number
  default     = 12
  nullable    = false
}

variable "instance_type" {
  description = "EC2 instance type for the cluster. Prefer i7i, i4i, i7ien.  Supported families include m6idn, m6i, m7i, i3en, i4i, i7i, i7ie."
  type        = string
  nullable    = false
}

variable "ip_v4_or_v6" {
  description = "OPTIONAL: Only change this from default (v4) if connecting to the cluster via IPv6.  Not supported for clusters deployed without the Qumulo Terraform Provider."
  type        = string
  default     = "v4"
  validation {
    condition = anytrue([
      var.ip_v4_or_v6 == "v4",
      var.ip_v4_or_v6 == "v6"
    ])
    error_message = "ip_v4_or_v6 nmust be either v4 or v6."
  }
}

variable "kms_key_id" {
  description = "OPTIONAL: KMS key ARN for encrypting AWS services like EBS and S3 (immutable after creation). Qumulo encrypts all data independent of AWS default or KMS keys."
  type        = string
  default     = null
  nullable    = true
}

variable "networking_mode" {
  description = "OPTIONAL: Only change this from default (host_managed) if importing a cluster that was deployed without the Qumulo Terraform Provider.  Terraform versions prior to 7.0."
  type        = string
  default     = "host_managed"
  validation {
    condition = anytrue([
      var.networking_mode == "host_managed",
      var.networking_mode == "qumulo_managed"
    ])
    error_message = "Qumulo networking_mode must be either host_managed (default) or qumulo_managed if importing a cluster deployed without the Qumulo Terraform Provider."
  }
}

variable "nexus_api_token_or_secrets_arn" {
  description = "Provide either a plaintext Nexus API token or an AWS Secrets Manager ARN for the token."
  type        = string
  sensitive   = true

  validation {
    condition = (
      # Option A: Valid AWS Secrets Manager ARN Format
      var.nexus_api_token_or_secrets_arn == null ? true : can(regex("^arn:aws:secretsmanager:[a-z0-9-]+:[0-9]{12}:secret:.+$", var.nexus_api_token_or_secrets_arn)) ||

      # Option B: Plaintext API token 
      length(var.nexus_api_token_or_secrets_arn) >= 60
    )
    error_message = "The nexus_api_token_or_secrets_arn must be either a valid AWS Secrets Manager ARN, or an 80 character API token."
  }
}

variable "nlb_cross_zone" {
  description = "OPTIONAL: AWS NLB Enable cross-AZ load balancing"
  type        = bool
  default     = false
}

variable "nlb_deletion_protection" {
  description = "Enables NLB Termination protection and prevents Terraform from destroying the NLB"
  type        = bool
  default     = true
}

variable "nlb_dns_client_affinity" {
  description = "OPTIONAL: AWS NLB DNS Client Routing Policy Zonal Affinity"
  type        = string
  default     = "availability_zone_affinity"
  validation {
    condition = anytrue([
      var.nlb_dns_client_affinity == "any_availability_zone",
      var.nlb_dns_client_affinity == "availability_zone_affinity",
      var.nlb_dns_client_affinity == "partial_availability_zone_affinity"
    ])
    error_message = "nlb_dns_client_affinity must be set to any_availability_zone, availability_zone_affinity, or partial_availability_zone_affinity."
  }
}

variable "nlb_override_subnet_ids" {
  description = "OPTIONAL: Private Subnet ID(s) for NLB if deploying in subnet(s) other than subnet(s) the cluster is deployed in"
  type        = list(string)
  default     = null
  validation {
    condition = var.nlb_override_subnet_ids == null ? true : alltrue([
      for item in var.nlb_override_subnet_ids : can(regex("^subnet-", item))
    ])
    error_message = "The nlb_override_subnet_ids must be a valid Subnet ID or list of Subnet IDs of the form 'subnet-', or null if deploying in the same subnet(s) as the cluster."
  }
}

variable "nlb_provision" {
  description = "OPTIONAL: Provision an AWS NLB in front of the Qumulo cluster for load balancing and client failover"
  type        = bool
  default     = false
}

variable "nlb_public" {
  description = "OPTIONAL: Makes the NLB for the cluster public, setting this to true will allow anyone to reach the cluster.  Not recommended for production clusters."
  type        = bool
  default     = false
}

variable "nlb_stickiness" {
  description = "OPTIONAL: AWS NLB sticky sessions"
  type        = bool
  default     = true
}

variable "node_replacement_when_changed" {
  description = "OPTIONAL: Changing the random string will trigger a node replacement with the same EC2 instance type. A typical use case would be to put in yyyy-mm-dd that you trigger a replace."
  type        = string
  default     = null
  nullable    = true
}

variable "node_count" {
  description = "Number of nodes in the cluster. Valid values: 1 (single node), or 3-24. 1 and 4 not allowed for multi-AZ."
  type        = number
  nullable    = false
}

variable "node_hooks_files" {
  description = "OPTIONAL: Pre and post userdata hooks files for Cluster Nodes."
  type        = map(string)
  default     = null
  nullable    = true
  validation {
    condition     = alltrue([for k in try(keys(var.node_hooks_files), []) : contains(["pre_run_file", "post_run_file", "override_file"], k)])
    error_message = "node_hooks_files keys must be pre_run_file, post_run_file or override_file."
  }
}

variable "np_deletion_protection" {
  description = "OPTIONAL: Causes Terraform to throw an error upon destroy for the NeuralProtect resource.  Safegaurd your NeuralProtect instance.  Set to false to destroy."
  type        = bool
  default     = true
}

variable "np_instance_type" {
  description = "OPTIONAL: NeuralProtect EC2 instance type."
  type        = string
  default     = null
  nullable    = true
}

variable "np_provision" {
  description = "OPTIOINAL: true/false to enable deployment of NeuralProtect."
  type        = bool
  default     = false
}

variable "ns_allow_cidrs" {
  description = "OPTIONAL: CIDR blocks allowed to reach the NeuralSearch UI on TCP 443. Defaults to the cluster VPC CIDR. Add peered VPC, VPN, or Direct Connect ranges here."
  type        = list(string)
  default     = null
  nullable    = true
}

variable "ns_instance_type" {
  description = "OPTIONAL: NeuralSearch EC2 instance type. Null uses the provider default (m6a.4xlarge)."
  type        = string
  default     = null
  nullable    = true
}

variable "ns_provision" {
  description = "OPTIONAL: true/false to enable deployment of the NeuralSearch appliance."
  type        = bool
  default     = false
  nullable    = false
}

variable "permissions_boundary_arn" {
  description = "OPTIONAL: IAM permissions boundary ARN applied to cluster and provisioner roles"
  type        = string
  default     = null
  nullable    = true
}

variable "placement_group" {
  description = "OPTIONAL: Launch the cluster's nodes into an EC2 cluster placement group, for low latency between nodes. Defaults to true. Set to false when AWS doesn't have enough capacity to launch every node into one placement group. Multi-AZ clusters this module creates never use one, but a multi-AZ cluster imported from aws-terraform-cnq can, and then this setting applies to its scale-ups. Changing it doesn't move running nodes. The new value applies to nodes added or replaced afterwards."
  type        = bool
  default     = null
  nullable    = true
}

variable "provider_timeout_minutes" {
  description = "The total time after which Terraform will abondon the provider deployment of the Qumulo cluster and timeout. In minutes."
  type        = number
  default     = 30
  nullable    = false
}

variable "provisioner_hooks_files" {
  description = "OPTIONAL: Pre and post userdata hooks files for the provisioner."
  type        = map(string)
  default     = null
  nullable    = true
  validation {
    condition     = alltrue([for k in try(keys(var.provisioner_hooks_files), []) : contains(["pre_run_file", "post_run_file", "override_file"], k)])
    error_message = "provisioner_hooks_files keys must be pre_run_file, post_run_file or override_file."
  }
}

variable "provisioner_iam_role_arn" {
  type        = string
  default     = null
  nullable    = true
  description = "OPTIONAL: When set, the provider performs no IAM writes for that role — no creation, policy updates, tagging, or deletion — and instead launches instances with your role's instance profile"

  validation {
    condition     = var.provisioner_iam_role_arn == null || can(regex("^arn:aws:iam::[0-9]{12}:role/.+$", var.provisioner_iam_role_arn))
    error_message = "Must be either null or a valid AWS IAM ARN for the role the provisioner will use."
  }
}

variable "provisioner_instance_type" {
  description = "OPTIONAL: EC2 instance type for the provisioner VM (used during deploy operations). Default: m5.xlarge."
  type        = string
  default     = "m5.xlarge"
  nullable    = false
}

variable "provisioner_security_group_id" {
  description = "OPTIONAL: Bring-your-own security group ID for the provisioner instance. Required together with cluster_security_group_id. See cluster_security_group_id."
  type        = string
  default     = null
  nullable    = true
}

variable "r53_second_subnet_id" {
  description = "OPTIONAL: A second subnet ID, in a unique AZ other than the cluster AZ, for single AZ clusters.  This is then used to build a R53 Resolver to forward traffic to Qumulo DNS for Floating IP resolution."
  type        = string
  default     = null
  validation {
    condition     = var.r53_second_subnet_id == null || can(regex("^subnet-", var.r53_second_subnet_id))
    error_message = "The r53_second_subnet_id must be a valid Subnet ID of the form 'subnet-'."
  }
}

variable "region" {
  description = "AWS region for deployment"
  type        = string
  nullable    = false
}

variable "s3_gateway_validation" {
  description = "OPTIONAL: Terraform will test for an S3 gateway if this is left at null or set to true.  Set to false for environments that have complex VPC networking."
  type        = bool
  default     = null
  nullable    = true
}

variable "s3_log_bucket_name" {
  description = "OPTIONAL: Bucket name for S3 logging"
  type        = string
  default     = null
  nullable    = true
}

variable "s3_log_bucket_prefix" {
  description = "OPTIONAL: Bucket prefix for S3 logging"
  type        = string
  default     = null
  nullable    = true
}

variable "soft_capacity_limit_tb" {
  description = "OPTIONAL: Soft capacity limit in TB (50 to 50000). Default is 2000TB per instance at first quorum formation. Can be increased to add storage, but cannot be decreased.  It's like a quota, unused capacity is not billed."
  type        = number
  default     = null
  nullable    = true
}

variable "storage_class" {
  description = "HOT cluster default is INTELLIGENT_TIERING or STANDARD, COLD cluster default is GLACIER_IR or STANDARD_IA"
  type        = string
  default     = null
  nullable    = true
}

variable "subnet_ids" {
  description = "Subnet ID for a single AZ deployment or 3+ subnets, one per AZ, for a multi-AZ deployment)"
  type        = list(string)
  nullable    = false
}

variable "tags" {
  description = "OPTIONAL: Tags to apply to all AWS resources created for this cluster."
  type        = map(string)
  default     = null
  nullable    = true
}

variable "vpc_id" {
  description = "VPC ID for the cluster"
  type        = string
  nullable    = false
}
