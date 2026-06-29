variable "aws_region" {

  type = string

}

variable "project_name" {

  type = string

}

variable "environment" {

  type = string

}

variable "common_tags" {

  type = map(string)

}

variable "vpc" {

  type = object({

    name                 = string
    cidr                 = string
    enable_dns_support   = bool
    enable_dns_hostnames = bool

  })

}

variable "subnets" {

  type = map(object({

    name                    = string
    cidr                    = string
    az                      = string
    map_public_ip_on_launch = bool

  }))

}