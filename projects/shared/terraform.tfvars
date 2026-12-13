
# ---------------------------------------------------------------
# AWS
# ---------------------------------------------------------------

aws_region = "ap-south-1"

tags = {
  Project     = "shared"
  Environment = "shared"
  ManagedBy   = "terraform"
  Owner       = "Praful Gadbail"
}

# ---------------------------------------------------------------
# VPC
# ---------------------------------------------------------------

vpc_name = "shared-vpc"
vpc_cidr = "10.0.0.0/16"

azs = ["ap-south-1a", "ap-south-1b"]

private_subnets = ["10.0.30.0/24", "10.0.40.0/24"]
public_subnets  = ["10.0.10.0/24", "10.0.20.0/24"]

enable_nat_gateway     = false
single_nat_gateway     = false
one_nat_gateway_per_az = false
