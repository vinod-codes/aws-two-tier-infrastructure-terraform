variable "vpc-name" {
  description = "Name tag for the VPC."
  type        = string
}

variable "vpc-cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "igw-name" {
  description = "Name tag for the Internet Gateway."
  type        = string
}

variable "public-cidr1" {
  description = "CIDR block for public subnet 1."
  type        = string
}

variable "public-subnet1" {
  description = "Name tag for public subnet 1."
  type        = string
}

variable "public-cidr2" {
  description = "CIDR block for public subnet 2."
  type        = string
}

variable "public-subnet2" {
  description = "Name tag for public subnet 2."
  type        = string
}

variable "private-cidr1" {
  description = "CIDR block for private subnet 1."
  type        = string
}

variable "private-subnet1" {
  description = "Name tag for private subnet 1."
  type        = string
}

variable "private-cidr2" {
  description = "CIDR block for private subnet 2."
  type        = string
}

variable "private-subnet2" {
  description = "Name tag for private subnet 2."
  type        = string
}

variable "eip-name1" {
  description = "Name tag for the Elastic IP of NAT Gateway 1."
  type        = string
}

variable "eip-name2" {
  description = "Name tag for the Elastic IP of NAT Gateway 2."
  type        = string
}

variable "ngw-name1" {
  description = "Name tag for NAT Gateway 1."
  type        = string
}

variable "ngw-name2" {
  description = "Name tag for NAT Gateway 2."
  type        = string
}

variable "public-rt-name1" {
  description = "Name tag for public route table 1."
  type        = string
}

variable "public-rt-name2" {
  description = "Name tag for public route table 2."
  type        = string
}

variable "private-rt-name1" {
  description = "Name tag for private route table 1."
  type        = string
}

variable "private-rt-name2" {
  description = "Name tag for private route table 2."
  type        = string
}
