locals {

  public_subnets = {

    for key, value in var.subnets :

    key => value

    if value.map_public_ip_on_launch

  }

  private_subnets = {

    for key, value in var.subnets :

    key => value

    if !value.map_public_ip_on_launch

  }

}