variable "sg-name" {
  description = "Name for the DB subnet group."
  type        = string
}

variable "private-subnet-name1" {
  description = "Name tag of private subnet 1, used to look it up by tag."
  type        = string
}

variable "private-subnet-name2" {
  description = "Name tag of private subnet 2, used to look it up by tag."
  type        = string
}

variable "db-sg-name" {
  description = "Name tag of the database security group, used to look it up by tag."
  type        = string
}

variable "rds-username" {
  description = "Master username for the Aurora cluster."
  type        = string
}

variable "rds-pwd" {
  description = "Master password for the Aurora cluster. Never commit a real value."
  type        = string
  sensitive   = true
}

variable "db-name" {
  description = "Name of the initial database created on the Aurora cluster."
  type        = string
}

variable "rds-name" {
  description = "Name tag for the Aurora cluster."
  type        = string
}

variable "deletion-protection" {
  description = "Block deletion of the Aurora cluster. Defaults to false so the demo stack tears down with one destroy; set true before storing data you care about."
  type        = bool
  default     = false
}
