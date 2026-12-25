# Deployment evidence

Original project screenshots from 24–25 December 2026. Cropped to remove unrelated desktop content; selected infrastructure identifiers and endpoints masked.

01: Incremental Terraform apply creating the Auto Scaling group.
02: RDS PostgreSQL 16.16 available, not publicly accessible.
03: Two healthy targets on port 8000 during migration (not proof of automatic scaling by itself).
04: HTTP 200 and JSON from /tasks via ALB.
05–07: Desired capacity 1, then 2, then 1.
08: Successful EC2 termination activity.
09: 35 resources destroyed and empty Terraform state list.

No standalone VPC architecture image or single full-stack apply screenshot included. No resources recreated.
