# Terraform Commands (All Required Commands)

## 1. Initialize Terraform
```
terraform init
```

## 2. Validate Terraform Configuration
```
terraform validate
```

## 3. Format Terraform Files
```
terraform fmt
```

## 4. Plan for DEV Environment
```
terraform plan -var-file="input-dev.tfvars"
```

## 5. Apply for DEV Environment
```
terraform apply -var-file="input-dev.tfvars"
```

## 6. Show Outputs
```
terraform output
```

## 7. Show Full Terraform State
```
terraform show
```

## 8. Plan for QA Environment
```
terraform plan -var-file="input-qa.tfvars"
```

## 9. Apply for QA Environment
```
terraform apply -var-file="input-qa.tfvars"
```

## 10. Plan for PROD Environment
```
terraform plan -var-file="input-prod.tfvars"
```

## 11. Apply for PROD Environment
```
terraform apply -var-file="input-prod.tfvars"
```

## 12. Destroy DEV Environment
```
terraform destroy -var-file="input-dev.tfvars"
```

## 13. Destroy QA Environment
```
terraform destroy -var-file="input-qa.tfvars"
```

## 14. Destroy PROD Environment
```
terraform destroy -var-file="input-prod.tfvars"
```

## 15. List Resources in Terraform State
```
terraform state list
```

## 16. Show Single Resource Details
```
terraform state show <resource_name>
```

## 17. Refresh Terraform State
```
terraform refresh -var-file="input-dev.tfvars"
```

