# ---------------------------------------------------------------
# AWS
# ---------------------------------------------------------------

variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
}

variable "tags" {
  description = "Common tags applied to all resources via provider default_tags"
  type        = map(string)
}

# ---------------------------------------------------------------
# VPC — core network configuration
# ---------------------------------------------------------------

variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

# ---------------------------------------------------------------
# Subnets & Availability Zones
# ---------------------------------------------------------------

variable "azs" {
  description = "List of availability zones"
  type        = list(string)
}

variable "private_subnets" {
  description = "List of private subnet CIDR blocks"
  type        = list(string)
}

variable "public_subnets" {
  description = "List of public subnet CIDR blocks"
  type        = list(string)
}

# ---------------------------------------------------------------
# NAT Gateway
# Three modes: single NAT, one NAT per AZ, one NAT per subnet.
# ---------------------------------------------------------------

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for private subnets"
  type        = bool
}

variable "single_nat_gateway" {
  description = "Use a single NAT Gateway for all private subnets (cost saving)"
  type        = bool
}

variable "one_nat_gateway_per_az" {
  description = "Create one NAT Gateway per availability zone (high availability)"
  type        = bool
}