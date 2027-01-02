# Two-Tier AWS Infrastructure with Terraform

![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.11.0-7B42BC?logo=terraform&logoColor=white)
![AWS provider](https://img.shields.io/badge/AWS%20provider-%7E%3E%205.0-FF9900?logo=amazonaws&logoColor=white)
![Validate](https://img.shields.io/badge/terraform%20validate-passing-brightgreen)
![Status](https://img.shields.io/badge/status-not%20deployed-yellow)

A production-style two-tier web application on AWS, built entirely with
Terraform: a public web tier behind an Application Load Balancer, and a
private database tier running Amazon Aurora MySQL. The stack is split
into reusable modules, so each piece can be studied, changed, or reused
on its own.

> **Status: not deployed.** The code has been validated locally with
> `terraform fmt`, `terraform init -backend=false` and
> `terraform validate` (Terraform 1.17.3, AWS provider
> 5.100.0, re-checked 25 December 2026). No AWS resources have been
> created and no `terraform apply` has been run from this project.
> The cost figures below are estimates for a real deployment.

> **Provider version note:** AWS provider 6.x is the current major
> line (latest 6.75.0, re-checked 14 December 2026; 6.0 went GA on 18 June 2025)
> and 5.x now receives security fixes only. Terraform 1.17.3 is the
> latest CLI release (2 December 2026; dependency updates and a Go
> 1.26.11 rebuild only), and this project now validates on the local
> 1.17.3 binary. This project deliberately stays on `~> 5.0` (5.100.0)
> for now: the 6.x upgrade has breaking changes and cannot be verified
> here without running a plan against real AWS credentials. All eight
> modules re-validated clean under provider 6.74.0 on 8 December 2026,
> which lowers the upgrade risk, but a real plan is still the missing
> check. Upgrading the pin is a separate, planned task, not part of
> this validation pass. HashiCorp bulletin HCSEC-2026-64 (7 December
> 2026) also advises pausing automatic Terraform/provider upgrades
> while its CI investigation runs, so do not run
> `terraform init -upgrade` until HashiCorp clears it.

## Architecture

```mermaid
flowchart TB
    User((User)) --> CF["CloudFront CDN + WAF"]
    User --> ALB["Application Load Balancer"]
    CF --> ALB
    ALB --> ASG["Auto Scaling Group<br/>EC2 t3.micro x 2-4<br/>nginx web servers"]
    ASG --> RDS[("Aurora MySQL<br/>writer + read replica")]
    subgraph VPC["VPC 10.0.0.0/16"]
        subgraph Public["Public subnets 10.0.1.0/24, 10.0.2.0/24"]
            ALB
            ASG
            NAT1["NAT Gateway 1"]
            NAT2["NAT Gateway 2"]
        end
        subgraph Private["Private subnets 10.0.3.0/24, 10.0.4.0/24"]
            RDS
        end
    end
    ASG -. "SSM Session Manager" .-> SSM["IAM role for EC2"]
```

```
Internet
   |
   |  (optional) CloudFront + WAF + ACM + Route 53
   v
Application Load Balancer  (public, ports 80/443)
   |
   v
Auto Scaling Group  (EC2, nginx, min 2 / max 4)
   |  public subnets, but reachable ONLY from the ALB
   v
Aurora MySQL cluster  (writer + 1 read replica, private subnets)
   |  MySQL 3306, only from the web tier security group
```

## The two-tier design

**Tier 1 — Web tier (public).** EC2 instances run nginx and serve a
demo web page. They sit in public subnets behind an Application Load
Balancer, and an Auto Scaling Group keeps 2 instances running, scaling
up to 4 when CPU rises above 70% and back down below 50%. The load
balancer is the only public entry point.

**Tier 2 — Database tier (private).** An Aurora MySQL cluster (one
writer, one read replica) lives in private subnets with no public
access. Only the web tier security group can reach it on port 3306.
Storage is encrypted at rest and backups are kept for 7 days.

Traffic flows one way: internet -> load balancer -> web servers ->
database. The database can never be reached directly from the internet.

## AWS services used

| Service | What it does here |
| --- | --- |
| VPC, subnets, route tables | Isolated network, 2 public + 2 private subnets across 2 AZs |
| Internet Gateway | Public internet access for the public subnets |
| NAT Gateway (x2) | Outbound internet for the private subnets (one per AZ) |
| Application Load Balancer | Distributes HTTP traffic, health-checks instances |
| Auto Scaling Group + Launch Template | 2-4 EC2 instances, CPU-based scaling |
| EC2 (t3.micro, Ubuntu 24.04) | Web servers running nginx (IMDSv2 required, encrypted root volume) |
| Aurora MySQL | Managed database cluster, writer + read replica |
| IAM role / instance profile | Lets EC2 use SSM Session Manager (no SSH keys needed) |
| CloudWatch | CPU alarms that drive scaling, plus ASG/ALB health alarms |
| SNS | Email notifications for alarms (optional) |
| CloudFront + WAF + ACM + Route 53 | Optional CDN, firewall and HTTPS for a custom domain |

## Directory structure

```
.
|-- main.tf                  # Provider, module wiring, optional CDN module
|-- variables.tf             # All inputs (typed, with defaults)
|-- outputs.tf               # VPC id, ALB DNS name, RDS endpoint, ASG name
|-- versions.tf              # Terraform >= 1.11, AWS provider ~> 5.0
|-- backend.tf               # Local state by default, S3 example commented
|-- terraform.tfvars.example # Copy to terraform.tfvars, fill in the password
|-- modules/
|   |-- aws-vpc/                    # VPC, subnets, IGW, NAT gateways, routes
|   |-- security-group/             # ALB, web tier and database security groups
|   |-- aws-rds/                    # Aurora MySQL cluster + read replica
|   |-- alb-tg/                     # ALB, target group, listener
|   |-- aws-iam/                    # EC2 role, policy, instance profile
|   |-- aws-autoscaling/            # Launch template, ASG, scaling policies
|   |   `-- deploy.sh               # User data: installs nginx + demo site
|   |-- aws-waf-cdn-acm-route53/    # Optional: WAF, CloudFront, ACM, Route 53
|   `-- monitoring/                 # CloudWatch alarms + SNS topic
|-- docs/
|   `-- screenshots/                # Real terminal output as SVG
`-- README.md
```

## Modules

- **aws-vpc** — the network. One VPC, two public and two private
  subnets across `us-east-1a` and `us-east-1b`, an Internet Gateway,
  two NAT Gateways (one per AZ) and four route tables. Each private
  subnet routes through the NAT Gateway in its own AZ. VPC flow logs
  (ALL traffic, 60-second aggregation) go to a CloudWatch log group
  with 30-day retention, so accepted and rejected traffic can be
  checked instead of guessed at when debugging security groups; set
  `enable-vpc-flow-logs = false` to skip them. The VPC default security
  group is locked down to no rules, so an instance launched without an
  explicit group gets no network access instead of permissive defaults. CIDR inputs (`VPC-CIDR` and the four subnet CIDRs, added
  25 December 2026) are validated as IPv4 network CIDRs with a /16
  to /28 prefix and no host bits set, so a malformed CIDR fails at
  plan time with a clear message instead of an AWS API error. The same plan-time validation
  covers `DB-NAME` (Aurora MySQL initial database name rules),
  `ALB-NAME` / `TG-NAME` (AWS load balancer and target group naming
  rules: 1-32 alphanumeric characters or hyphens, no leading/trailing
  hyphen, ALB name must not begin with `internal-`), `AWS-REGION`
  (region-name shape, e.g. `ap-south-1`), `DOMAIN-NAME` (empty or a
  plain domain, no scheme or trailing dot) and the IAM names
  `IAM-ROLE` / `IAM-POLICY` / `INSTANCE-PROFILE-NAME` (IAM naming
  rules: letters, numbers and `_+=,.@-`, 64 characters for the role,
  128 for the policy and instance profile), `LAUNCH-TEMPLATE-NAME`
  (EC2 rule: 3-128 characters, letters, numbers and `()./_-`) and
  `WEB-ACL-NAME` (WAF rule: 1-128 characters, letters, numbers,
  hyphens and underscores), `SG-NAME` (DB subnet group rule: starts
  with a letter, 1-255 letters, numbers, periods, underscores,
  spaces or hyphens, never `default`) and `ASG-NAME` (Auto Scaling
  group rule: 1-255 printable ASCII characters, no colon), the last
  two added 31 December 2026 (20 plan-time validations in total);
  `RDS-PWD` (8-41 printable ASCII, never `/`, `"` or `@`) and
  `ALARM-EMAIL` (no dot-edge or doubled-dot local part, no
  hyphen-edge domain labels, at most 254 characters) were
  strengthened 2 January 2027. Re-validated 2 January 2027 (root + all 8 modules,
  Terraform 1.17.3).
- **security-group** — three security groups. The ALB group allows
  80/443 from the internet. The web tier group allows 80/443 **only
  from the ALB security group**. The database group allows MySQL 3306
  **only from the web tier group**. Egress is least-privilege too: the
  ALB reaches only the VPC on web ports, the web tier reaches package
  repositories, AWS endpoints, the database, DNS and NTP, and the
  database tier initiates no outbound connections at all. No SSH port
  is opened anywhere; instances are managed through SSM Session
  Manager.
- **aws-rds** — an Aurora MySQL cluster (`8.0.mysql_aurora.3.10.6`,
  the LTS release)
  with a writer and one read replica on `db.t3.medium`, storage
  encrypted, 7-day backups, a fixed weekly maintenance window, error
  and slow-query logs exported to CloudWatch, automatic minor upgrades,
  IAM database authentication enabled, in the private subnets. Deletion
  protection is a module variable (`deletion-protection`, default off so
  the demo tears down with one destroy).
- **alb-tg** — the Application Load Balancer (invalid headers dropped,
  strictest desync mitigation), its target group (health check on `/`
  every 10 seconds, only HTTP 200 counts as healthy, 30-second
  deregistration delay so rolling deploys drain fast) and the port 80
  listener.
- **aws-iam** — an EC2 role with the SSM permissions from the
  `AmazonSSMManagedInstanceCore` policy set, plus the instance profile
  the launch template attaches.
- **aws-autoscaling** — the launch template (Ubuntu 24.04 AMI looked
  up by name from Canonical, `t3.micro`, IMDSv2 required, encrypted
  gp3 root volume, user data from `deploy.sh`) and the Auto Scaling
  Group (min 2, max 4, ELB health checks, rolling instance refresh on
  launch-template changes, ASG group metrics published to CloudWatch),
  with step-scaling policies driven by CloudWatch CPU alarms.
- **aws-waf-cdn-acm-route53** — optional. A WAF web ACL (managed
  Anonymous IP List rule), a CloudFront distribution in front of the
  ALB, an ACM certificate and Route 53 records. Only created when
  `ENABLE-CDN-WAF = true`, because it needs a real registered domain
  with a Route 53 hosted zone.
- **monitoring** — a CloudWatch log group, a high-CPU alarm for the
  ASG, an unhealthy-host alarm and a target-5xx alarm for the load
  balancer, and an SNS topic (encrypted at rest with the AWS-managed
  SNS key) that emails you when an alarm fires (only when
  `ALARM-EMAIL` is set).

## Prerequisites

- Terraform >= 1.11.0 (the documented S3 backend uses the native lockfile)
- AWS CLI configured with credentials that can create VPC, EC2, RDS,
  IAM, ELB, CloudWatch, SNS and (optionally) CloudFront/WAF/Route 53
  resources — `aws sts get-caller-identity` should succeed
- A strong database password (you will put it in `terraform.tfvars`)
- Optional: a registered domain with a Route 53 hosted zone, only if
  you enable the CDN/WAF module

## AWS configuration

```bash
aws configure          # access key, secret key, region (us-east-1)
aws sts get-caller-identity
```

## Usage

```bash
# 1. Copy the example variables file and set the database password.
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars: replace CHANGE_ME_TO_A_STRONG_PASSWORD.

# 2. Initialise and check the plan.
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan

# 3. Create the infrastructure (takes ~15-20 minutes, mostly Aurora).
terraform apply
```

`terraform apply` prints the outputs, including `alb_dns_name`. Open
that address in a browser to see the demo site served by the Auto
Scaling Group.

## Verification

After `apply` finishes:

```bash
terraform output alb_dns_name     # open in a browser
terraform output rds_endpoint     # database endpoint (private only)
aws elbv2 describe-target-health --target-group-arn $(terraform output -raw target_group_arn)
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names $(terraform output -raw asg_name)
```

Expect: the ALB DNS name loads the demo page, both targets are
healthy, and the ASG shows 2 instances in service. If a target is
unhealthy, the most common cause is the user data script still running
(`deploy.sh` installs nginx and downloads the demo template).

## Screenshots

Real terminal output from local runs on 2 January 2027 — no
`terraform plan` or `apply` has been run (no AWS credentials here),
and there are no AWS console screenshots for the same reason. The
screenshots below are rendered from the verbatim output of the
commands shown.

### Version and formatting

![terraform version and fmt check](docs/screenshots/terraform-version-fmt.svg)

### Validation — root configuration

![terraform validate](docs/screenshots/terraform-validate.svg)

### Validation — every module

![terraform validate in all 8 modules](docs/screenshots/terraform-validate-modules.svg)

### Module files and variable count

![module file tree and variable count](docs/screenshots/module-tree.svg)

## Monitoring

- The Auto Scaling Group scales on CPU: +1 instance at >= 70% CPU
  for 2 x 2 minutes, -1 at <= 50%.
- The monitoring module adds a high-CPU alarm (70%, 2 x 5 minutes),
  an unhealthy-host alarm (1 or more unhealthy targets) and a
  target-5xx alarm (5 or more target 5xx responses in a minute), all
  notifying the SNS topic.
- Set `ALARM-EMAIL` in `terraform.tfvars` to get those alarms by email.
  If it is empty, no email subscription is created.
- The launch template attaches the SSM instance profile, so you can
  open a shell on an instance without SSH:
  `aws ssm start-session --target <instance-id>`.

## Security considerations

- The database is not publicly accessible and accepts MySQL only from
  the web tier security group. Storage is encrypted at rest.
- The web tier accepts HTTP/HTTPS only from the load balancer's
  security group — the instances are in public subnets but are not
  directly reachable from the internet.
- No SSH port is open. Use SSM Session Manager instead.
- The database password is a sensitive variable and lives only in
  `terraform.tfvars`, which is gitignored. Never commit it.
- State files are local by default and are gitignored. If you switch
  to the S3 backend in `backend.tf`, keep the bucket private and
  enable encryption (the example already sets `encrypt = true`).
- The user data script downloads a demo template from the internet
  (tooplate.com). Replace it with your own application before using
  this for anything real.

## Estimated AWS costs

> **Warning: almost everything in this stack is charged by the hour
> and runs continuously.** These are approximate us-east-1 on-demand
> prices (November 2026). Check the
> [AWS Pricing Calculator](https://calculator.aws.amazon.com/) before
> you apply. **Run `terraform destroy` when you are done learning,
> or the bill keeps growing.**

| Resource | Approx. cost |
| --- | --- |
| NAT Gateway x2 | ~$66 / month ($0.045/hr each) + $0.045/GB processed |
| Aurora MySQL db.t3.medium x2 (writer + replica) | ~$120 / month (~$0.082/hr each) + storage ~$0.10/GB-month |
| Application Load Balancer | ~$16 / month + LCU usage |
| EC2 t3.micro x2 (ASG min) | ~$15 / month (free-tier eligible on new accounts) |
| CloudWatch alarms | First 10 standard alarms are free |
| SNS email notifications | Pennies at learning scale |
| **Total, core stack** | **~$220 / month if left running** |
| CloudFront + WAF + Route 53 (optional) | +~$6-10 / month (WAF $5, hosted zone $0.50, CloudFront usage) |

**Ways to cut the cost:** use a single NAT Gateway instead of two
(~$33 saved, but you lose AZ redundancy), remove the read replica
(~$60 saved), or stop after a short test run and destroy everything.
The reference project used `db.r5.large` instances, which would have
cost roughly $420/month for the database alone — this project uses
`db.t3.medium` instead.

## Resource destruction

```bash
terraform destroy
```

This deletes everything Terraform created: the ALB, Auto Scaling Group,
EC2 instances, Aurora cluster, NAT Gateways, VPC and IAM role. Aurora
is created with `skip_final_snapshot = true`, so no final snapshot is
kept — back up anything you need first. After `destroy`, check the
AWS console for anything left behind (CloudFront distributions and
ACM certificates can take a few minutes to delete).

## Troubleshooting

| Problem | Likely cause and fix |
| --- | --- |
| `terraform init` fails on the backend | You are using the commented S3 backend without a bucket. Keep the local backend unless you created the bucket first. State locking uses the S3 native lockfile (`use_lockfile = true`); do not create a DynamoDB lock table — that method is deprecated. |
| `InvalidParameterValue` on the target group / ALB | ALB and target group names must be unique per account and region. Change `ALB-NAME` / `TG-NAME`. |
| Plan fails in `aws-waf-cdn-acm-route53` | The module needs a real domain with a Route 53 hosted zone. Leave `ENABLE-CDN-WAF = false` unless you have one. |
| Instances never become healthy | `deploy.sh` is still running, or the web security group is not attached. Check the instance's system log in the console and the target health reason. |
| `data.aws_route53_zone` not found | The hosted zone for `DOMAIN-NAME` does not exist in this account. Create it in Route 53 first, or disable the module. |
| Aurora takes a long time to create | Normal — cluster creation takes 10-15 minutes. |
| `terraform validate` fails on hyphenated variables | It should not: Terraform accepts hyphens in variable names. Re-run `terraform init -backend=false` first if you changed `versions.tf`. |

## Changes made from the reference project

The Terraform code is based on a reference two-tier project, with
the following fixes and additions. Nothing was copied word-for-word
from its README, and this README is original.

1. **Broken module paths** — the reference `main.tf` used
   `../modules/...`, which does not exist. Fixed to `./modules/...`.
2. **S3 backend pointing at someone else's bucket** — replaced with a
   local backend and a commented S3 example with placeholder names.
3. **No provider block** — added one, with the region from
   `AWS-REGION` and default project tags.
4. **App tier publicly exposed** — the web security group allowed
   80/443 from `0.0.0.0/0` despite being labelled "ALB Only".
   Removed; the web tier is now reachable only from the ALB.
5. **IAM role never attached** — the reference created the instance
   profile but the launch template did not use it. Fixed.
6. **Broken user data path** — `filebase64("../modules/...")` pointed
   nowhere. Fixed to `${path.module}/deploy.sh`.
7. **Private route table bug** — private route table 2 routed through
   NAT Gateway 1, making the second NAT Gateway pointless. It now
   routes through NAT Gateway 2.
8. **Database not encrypted** — added `storage_encrypted = true` to
   the Aurora cluster.
9. **Cost trap** — the reference used `db.r5.large` (~$212/month
   per instance). Changed to `db.t3.medium`.
10. **Domain module made optional** — Route 53 / CloudFront / WAF /
    ACM now only runs when `ENABLE-CDN-WAF = true`. The reference
    required a domain and used a domain that did not belong to this
    project.
11. **Real password in the example tfvars** — the reference committed
    a password value. Replaced with `terraform.tfvars.example`
    containing a placeholder only.
12. **`deploy.sh` hang** — `apt install unzip` had no `-y` flag and
    would wait for input in user data. Fixed.
13. **Unused variable** — `AMI-NAME` was declared but never used
    (the AMI is looked up by filter). Removed.
14. **Added** — typed variables with descriptions everywhere, outputs
    for the VPC/ALB/RDS/ASG, a monitoring module (CloudWatch alarms +
    SNS), `.gitignore`, and this README.
15. **Aurora engine version** — the reference pinned
    `8.0.mysql_aurora.3.02.2`, which Amazon RDS no longer supports
    (an `apply` with it fails). Updated to `8.0.mysql_aurora.3.10.6`,
    the Aurora MySQL LTS release, supported until 30 April 2028.
16. **Missing output** — the Verification section used
    `terraform output -raw target_group_arn`, but no such output
    existed. Added `target_group_arn` to `outputs.tf`.
17. **User data cleanup** — `deploy.sh` installed a local MySQL
    server on the web tier (pointless: the database is Aurora) and
    ran a full OS upgrade on every instance launch. Both removed;
    the script now installs nginx and the demo site only.
18. **User data directory bug (30 November 2026)** — `deploy.sh`
    ran `rm -rf 2135_mini_finance/` from *inside* that directory,
    where the path does not exist, so the empty template directory
    was left behind on every instance launch. The script now
    returns to `/var/www/html` before removing it, and `unzip -o`
    makes a re-run non-interactive.
19. **Early validation of database credentials (30 November
    2026)** — `RDS-USERNAME` and `RDS-PWD` now have validation
    blocks (Aurora MySQL rules: username starts with a letter,
    1-16 alphanumeric characters; password 8-41 characters), so a
    bad value fails fast instead of failing the apply after ~15
    minutes of cluster creation.

Known limitations: the subnets are pinned to `us-east-1a`/`us-east-1b`
(change them in `modules/aws-vpc/main.tf` for another region), the
Auto Scaling Group runs in the public subnets (as in the reference —
a stricter layout would put it in the private subnets), and
`terraform plan`/`apply` have not been run here because no AWS
credentials were available in this environment.

## License

MIT — see [LICENSE](LICENSE).

## Author

Vinod G
