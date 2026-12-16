---
title: Terraform/OpenTofu
tags: [iac]
---

[Can I Terraform?](https://cani.tf/)

## Terraform

[Terraform](https://developer.hashicorp.com/terraform/docs) is an infrastructure as code tool. It uses HashiCorp Configuration Language (HCL) to describe the desired state of resources.

## OpenTofu

[OpenTofu](https://opentofu.org/docs/) is an open source fork of Terraform. It uses the same configuration language and supports many of the same providers.

The [OpenTofu Kubernetes Operator](https://tofu-k8s-operator.readthedocs.io/en/latest/) runs OpenTofu plans and applies changes through Kubernetes custom resources.

LLDAP currently uses a bootstrap script but may be able to work through a [unofficial Terraform provider](https://search.opentofu.org/provider/tasansga/lldap/latest).
