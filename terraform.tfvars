# ****************************** QUMULO PROVIDER VARIABLES ********************
# *********** AWS Variables ***********
# deployment_name               - A name for this deployment, lower case, 2-36 characters.
# ec2_key_pair                  - Pre-configured EC2 key pair name for SSH access to cluster nodes.
# instance_type                 - EC2 instance type for cluster nodes. i7i, i8g, i4i, and i7ie preferred.  Supported families include m6idn, m6i, m7i, i3en, i4i, i7i, i7ie, i8g.
# region                        - AWS region for deployment.
# subnet_ids                    - Pre-configured Subnet IDs for cluster nodes.  One subnet ID for single AZ.  Must be 3+ subnets for multi-AZ, each in a distinct availability zone.
# vpc_id                        - Pre-configured VPC ID. Set explicitly in production rather than relying on derivation.
# additional_security_group_ids - (OPTIONAL) Use for adding custom ingress rules beyond those the provider creates ie: ["sg-abc123", "sg-def456"]
# allow_cidrs                   - (OPTIONAL) CIDR blocks allowed to access the cluster (the VPC CIDR is used by default). Production clusters should restrict to known client/management networks. ie: 10.0.1.0/24
# amid_id                       - (OPTIONAL) AMI ID for cluster nodes. If omitted, the default AWS AMI (Ubuntu 24.04) is used. Supports Ubuntu and RHEL 8, 9, and 10 AMIs. See aws-custom-images.md for details.
# ami_parameter_name            - (OPTIONAL) AWS Systems Manager Parameter Store parameter name to lookup the AMI. Takes priority over ami_id if provided.
# cluster_iam_role_arn          - (OPTIONAL) When set, the provider performs no IAM writes for that role — no creation, policy updates, tagging, or deletion — and instead launches instances with your role's instance profile.
# cluster_security_group_id     - (OPTIONAL) Bring-your-own security group ID for cluster nodes. When set, the provider will not create or modify a cluster security group; 
#                                            you must pre-create it in the VPC owner account with the rules documented in the Bring-your-own Security Groups guide. Required together with provisioner_security_group_id. 
#                                            Required for RAM-shared subnets where the consumer account cannot create security groups in the owner's VPC."
# kms_key_id                    - (OPTIONAL) KMS key ARN for encrypting AWS services like EBS and S3 (immutable after creation). Qumulo encrypts all data independent of AWS default or KMS keys.
# permissions_boundary_arn      - (OPTIONAL) IAM permissions boundary ARN applied to the cluster and provisioner roles. The provider attaches the same boundary to both roles it creates.
# placement_group               - (OPTIONAL) Launch the cluster's nodes into an EC2 cluster placement group, for low latency between nodes. Defaults to true. 
#                                            Set to false when AWS doesn't have enough capacity to launch every node into one placement group. Multi-AZ clusters this module creates never use one.
#                                            Setting also applies to scale-ups. Changing it doesn't move running nodes. The new value applies to nodes added or replaced afterwards.
# provisioner_iam_role_arn      - (OPTIONAL) When set, the provider performs no IAM writes for that role — no creation, policy updates, tagging, or deletion — and instead launches instances with your role's instance profile.
# provisioner_instance_type     - (OPTIONAL) EC2 instance type for the provisioner VM (used during deploy operations). Default: m5.xlarge.
# provisioner_security_group_id - (OPTIONAL) Bring-your-own security group ID for the provisioner instance. Required together with cluster_security_group_id. See cluster_security_group_id.
# s3_gateway_validation         - (OPTIONAL) Terraform will test for an S3 gateway if this is left at null or set to true.  Set to false for environments that have complex VPC networking.  
# s3_log_bucket_name            - (OPTIONAL) A bucket name to send S3 logs to.
# s3_log_bucket_prefix          - (OPTIONAL) A prefix in the bucket (path) to send S3 logs to.
# tags                          - (OPTIONAL) Tags to apply to all AWS resources created for this cluster.

#-----------REQUIRED-------------------
deployment_name = "my-deployment-name"
ec2_key_pair    = "my-key-pair"
instance_type   = "i7i.2xlarge"
region          = "us-west-2"
subnet_ids      = ["subnet-0123456789abcdef1"]
vpc_id          = "vpc-0123456789abcdef1"

#------------OPTIONAL------------------
additional_security_group_ids = null
allow_cidrs                   = null
ami_id                        = null
ami_parameter_name            = null
cluster_iam_role_arn          = null
cluster_security_group_id     = null
kms_key_id                    = null
permissions_boundary_arn      = null
placement_group               = null
provisioner_iam_role_arn      = null
provisioner_instance_type     = null
provisioner_security_group_id = null
s3_gateway_validation         = null
s3_log_bucket_name            = null
s3_log_bucket_prefix          = null
tags = {
  owner      = "smith"
  department = "it"
  purpose    = "prod"
}

# ***** Qumulo Cluster Variables ******
# admin_pwd_or_secrets_arn       - The password may be provided as text OR may be pulled from AWS Secrets Manager by referencing the ARN.  When creating a secret the key is: password. Admin password requirements:
#                                   8-128 characters long containing at least one uppercase letter, one lowercase letter, and one number or special character. Sensitive -- not stored in Terraform state.
# cluster_name                   - Cluster name (2-15 alphanumeric characters). Dash (-) is allowed if not the first or last character. Used as a prefix for AWS resources created for this cluster.
# cluster_product_type           - Cluster storage product type (immutable after creation). HOT: Optimized for frequently accessed data. COLD: Optimized for archival/infrequently accessed data.
# deletion_protection            - Causes Terraform to throw an error upon destroy for the Qumulo Cluster resource.  Safegaurd your cluster.  Default = true.  Set to false to destroy.
# nexus_api_token_or_secrets_arn - Qumulo Nexus API token to register with Nexus. Obtain from https://nexus.qumulo.com/user/tokens. When creating a secret the key is: token
# node_count                     - Number of nodes in the cluster. Valid values: 1 (single node), or 3-24. 1 and 4 not allowed for multi-AZ.
# audit_logging                  - (OPTIONAL) Send Qumulo audit logs to AWS CloudWatch logs.
# cluster_stall_window_minutes   - (OPTIONAL) The time after which Terraform will abondon the provider deployment if the Qumulo cluster is not progressing with the deployment. Default is 20 minutes.
# cluster_version                - (OPTIONAL) Qumulo software version. Defaults to latest. Immutable after creation. Upgrade version via cluster UI/API.
# floating_ip_count              - (OPTIONAL) Number of floating IPs. Must be 0, or between 3 and 100. Default=12. NOT applicable with multi-AZ deployments.  
# ip_v4_or_v6                    - (OPTIONAL) Only change this from default (v4) if connecting to the cluster via IPv6.  Not supported for clusters deployed without the Qumulo Terraform Provider.
# node_replacement_when_changed  - (OPTIONAL) Changing the random string will trigger a node replacement with the same EC2 instance type. A typical use case would be to put in yyyy-mm-dd that you trigger a replace.
# provider_timeout_minutes       - (OPTIONAL) The total time, in minutes, after which Terraform will abondon the provider deployment of the Qumulo cluster and timeout. Default is 30 minutes.
# soft_capacity_limit_tb         - (OPTIONAL) Cluster soft capacity limit in TB (50 to 50000). Default is 2000TB per instance at first quorum formation. Can be increased to add storage, but cannot be decreased.  It's like a quota, unused capacity is not billed."
# storage_class                  - (OPTIONAL) HOT cluster default is INTELLIGENT_TIERING or override to STANDARD, COLD cluster default is GLACIER_IR or override to STANDARD_IA

#-----------REQUIRED-------------------
admin_pwd_or_secrets_arn       = "arn:aws:secretsmanager:us-west-2:<aws account number>:secret:/<secret path>/<secret_name>"
cluster_name                   = "CNQ-HOT"
cluster_product_type           = "HOT"
deletion_protection            = true
nexus_api_token_or_secrets_arn = "arn:aws:secretsmanager:us-west-2:<aws account number>:secret:/<secret path>/<secret_name>"
node_count                     = 3

#------------OPTIONAL------------------
audit_logging                 = false
cluster_stall_window_minutes  = 20
cluster_version               = null
floating_ip_count             = 12
ip_v4_or_v6                   = "v4"
node_replacement_when_changed = null
provider_timeout_minutes      = 30
soft_capacity_limit_tb        = null
storage_class                 = null

# ***** Miscellaneous Variables *******
# If userdata needs to be completely overridden contact support@qumulo.com or your Qumulo SE/SA.  Typically most needs can be accomodated with these pre/post hooks. Hooks look in the /hook directory for the file.
# node_hooks          - OPTIONAL: Advanced use only.  Hooks run pre-user-data execution or post-user-data execution.  Override completely replaces user-data. Executed only on first boot cycle.  See the docs.
# provisioner_hooks   - OPTIONAL: Advanced use only.  Hooks run pre-user-data execution or post-user-data execution.   Override completely replaces user-data. Executed on every boot cycle.  See the docs.

node_hooks_files = {
  pre_run_file  = null
  post_run_file = null
  override_file = null
}
provisioner_hooks_files = {
  pre_run_file  = null
  post_run_file = null
  override_file = null
}

# ****************************** OPTIONAL MODULES *****************************

# ***** OPTIONAL Route53 Resolver Module *****
# ----- This module builds a Route 53 Resolver to forward cluster_fqdn DNS requests to the Qumulo cluster.
# ----- The Qumulo cluster will then respond to DNS queries with floating IP addresses for clients to mount, providing load balancing and availability.
# ----- It is only invoked if two private subnets have been provided in unique AZs for availability.
# ----- It is also only applicable to single AZ clusters that are not using a load balancer.
# ----- With this approach floating IP addresses no longer have to be maintained and updated in your chosen DNS solution.
#
# cluster_fqdn                    - For Single AZ clusters. A Fully Qualified Domain Name for Qumulo Cluster DNS.  This is only applicable for single AZ clusters with no NLB.
#                                   This may be left 'null' to bypass any FQDN DNS resolution on the Qumulo cluster
# r53_second_subnet_id            - For Single AZ clusters. If you provide a second private subnet in a second unique AZ, a R53 resolver will be configured.
#                                   The resolver will forward the q_cluster_fqdn DNS requests to the Qumulo cluster for DNS resolution of floating IPs. 
#                                   This may be left 'null' to skip R53 Resolver configuration
cluster_fqdn         = null
r53_second_subnet_id = null

# ***** OPTIONAL NLB Module *****
# ----- Disables any R53 Resolver provisioning and floating IPs. Automatically used for multi-AZ deployments.  May be specified for single AZ deployments that require PrivateLink.
#
# nlb_cross_zone                  - true/false to enable cross AZ load balancing.  Only relevant for multi-AZ deployments.
# nlb_deletion_protection         - Causes Terraform to throw an error upon destroy for the NLB.  Safegaurd your NLB.  Default = true.  Set to false to destroy.
# nlb_override_subnet_ids         - Default = null.  If nlb_provision = true, the NLB will be deployed in the same subnet(s) as the cluster.
#                                       To override enter a list with one subnet for single AZ or three subnets if deploying a multi-AZ distributed cluster
# nlb_provision                   - true/false to enable deployment of the NLB.  If the qconfig module senses multi-AZ it will deploy the NLB in the same subnets as the cluster
# nlb_public                      - Set to true to make the NLB publicly accessible.  Not recommended for produciton deployments.  A firewall should front-end the cluster for public access.
# nlb_stickiness                  - true/false to enable sticky sessions
nlb_cross_zone          = false
nlb_deletion_protection = true
nlb_override_subnet_ids = null
nlb_provision           = false
nlb_public              = false
nlb_stickiness          = true

# ***** OPTIONAL NeuralProtect Deployment *****
# ----- Realtime Ransomware Detection with Qumulo NeuralProtect.  Additional charges apply.
# ----- Deploys a single EC2 VM running Qumulo NeuralProtect in the cluster VPC and first subnet. 
# ----- Configured and monitored with the Qumulo Nexus UI.  Look for the Threat Detection tab for the cluster.
# ----- NOTE: This Terraform requires connectivity to the CNQ cluster to create the RBAC role.  If you only have AWS API connectivity in your Terraform environment this module will fail.
#
# cluster_dns_name                - DNS Name for the cluster.  Leave null to automatically pickup the QDNS or NLB DNS name.
#                                   Ignored if using floating IPs without QDNS
# np_deletion_protection          - Causes Terraform to throw an error upon destroy for the NeuralProtect resource.  Safegaurd your NeuralProtect instance.  Default = true.  Set to false to destroy.
# np_instance_type                - The EC2 instance type for NeuralProtect
# np_provision                    - true/false to enable deployment of the NeuralProtect.
cluster_dns_name       = null
np_deletion_protection = false
np_instance_type       = "m8a.4xlarge"
np_provision           = false

# ***** OPTIONAL NeuralSearch Deployment *****
# ----- Realtime metadata index with natural language query and visualization.
# ----- Deploys a single EC2 VM running Qumulo NeuralSearch in the cluster VPC and first subnet. 
# ----- The web UI is served on TCP 443 at the appliance private IP.
#
#  ----- The appliance subnet needs outbound HTTPS (for example through a NAT gateway) to the following endpoints. Without them the apply waits until the provider timeout.
#  -----   qumulo-neuralsearch.s3.us-west-2.amazonaws.com, get.docker.com, download.docker.com, public.ecr.aws, Ubuntu package mirrors,
#  -----   and ssm.<region>.amazonaws.com (or an SSM interface endpoint).
#  ----- The appliance must reach the cluster on TCP 8000 and NFS. The default allow_cidrs covers this because the VPC CIDR is always included.
#  ----- This is not automatic if you bring your own cluster security group (cluster_security_group_id).
#  ----- Deletion protection follows deletion_protection because the realtime index is stored on the Qumulo Cluster, not the search instance.
#
# ns_allow_cidrs        - CIDR blocks allowed to reach the NeuralSearch UI on TCP 443.  Default = null, which allows the cluster VPC CIDR.
#                                       Add peered VPC, VPN, or Direct Connect ranges here.
# ns_instance_type      - EC2 instance type.  Default = null, which uses the provider default (m6a.4xlarge).
# ns_provision          - true/false to enable deployment of NeuralSearch.  Default = false.
ns_allow_cidrs   = null
ns_instance_type = "m8a.4xlarge"
ns_provision     = false