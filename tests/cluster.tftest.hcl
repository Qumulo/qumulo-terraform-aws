mock_provider "aws" {
  mock_data "aws_vpc" {
    defaults = {
      cidr_block = "10.0.0.0/16"
    }
  }
}

mock_provider "null" {}

mock_provider "random" {}

mock_provider "qumulo" {}

variables {
  admin_pwd_or_secrets_arn       = "Passw0rd!Example"
  cluster_name                   = "CNQ-HOT"
  cluster_product_type           = "HOT"
  deployment_name                = "my-deployment-name"
  ec2_key_pair                   = "my-key-pair"
  instance_type                  = "i7i.2xlarge"
  nexus_api_token_or_secrets_arn = "arn:aws:secretsmanager:us-west-2:123456789012:secret:nexus-token-AbCdEf"
  node_count                     = 3
  region                         = "us-west-2"
  s3_gateway_validation          = false
  subnet_ids                     = ["subnet-0123456789abcdef1"]
  vpc_id                         = "vpc-0123456789abcdef1"
}

run "hooks_files_left_out" {
  command = plan

  variables {
    node_hooks_files        = null
    provisioner_hooks_files = null
  }

  assert {
    condition     = qumulo_filesystem_aws.cluster.node_hooks.pre_run == null && qumulo_filesystem_aws.cluster.node_hooks.post_run == null && qumulo_filesystem_aws.cluster.node_hooks.override == null
    error_message = "A null node_hooks_files must mean no node hooks."
  }

  assert {
    condition     = qumulo_filesystem_aws.cluster.provisioner_hooks.pre_run == null && qumulo_filesystem_aws.cluster.provisioner_hooks.post_run == null && qumulo_filesystem_aws.cluster.provisioner_hooks.override == null
    error_message = "A null provisioner_hooks_files must mean no provisioner hooks."
  }
}

run "hooks_files_partial" {
  command = plan

  variables {
    node_hooks_files        = { pre_run_file = "readme.md" }
    provisioner_hooks_files = { override_file = "readme.md" }
  }

  assert {
    condition     = qumulo_filesystem_aws.cluster.node_hooks.pre_run == file("hooks/readme.md") && qumulo_filesystem_aws.cluster.node_hooks.post_run == null && qumulo_filesystem_aws.cluster.node_hooks.override == null
    error_message = "A key left out of node_hooks_files must mean no hook for it."
  }

  assert {
    condition     = qumulo_filesystem_aws.cluster.provisioner_hooks.pre_run == null && qumulo_filesystem_aws.cluster.provisioner_hooks.post_run == null && qumulo_filesystem_aws.cluster.provisioner_hooks.override == file("hooks/readme.md")
    error_message = "A key left out of provisioner_hooks_files must mean no hook for it."
  }
}

run "hooks_files_read_from_hooks_dir" {
  command = plan

  variables {
    node_hooks_files        = { pre_run_file = "readme.md", post_run_file = "../main.tf", override_file = "../variables.tf" }
    provisioner_hooks_files = { pre_run_file = "../outputs.tf", post_run_file = "../README.md", override_file = "../versions.tf" }
  }

  assert {
    condition     = qumulo_filesystem_aws.cluster.node_hooks.pre_run == file("hooks/readme.md") && qumulo_filesystem_aws.cluster.node_hooks.post_run == file("main.tf") && qumulo_filesystem_aws.cluster.node_hooks.override == file("variables.tf")
    error_message = "Each node_hooks_files entry must pass its own file's contents from hooks/."
  }

  assert {
    condition     = qumulo_filesystem_aws.cluster.provisioner_hooks.pre_run == file("outputs.tf") && qumulo_filesystem_aws.cluster.provisioner_hooks.post_run == file("README.md") && qumulo_filesystem_aws.cluster.provisioner_hooks.override == file("versions.tf")
    error_message = "Each provisioner_hooks_files entry must pass its own file's contents from hooks/."
  }
}

run "hooks_files_reject_unknown_key" {
  command = plan

  variables {
    node_hooks_files        = { pre_run = "readme.md" }
    provisioner_hooks_files = { post_run = "readme.md" }
  }

  expect_failures = [var.node_hooks_files, var.provisioner_hooks_files]
}
