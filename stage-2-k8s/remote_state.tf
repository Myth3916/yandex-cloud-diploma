data "terraform_remote_state" "stage1" {
  backend = "local"
  config = {
    path = "../stage-1-infra/.terraform/terraform.tfstate"
  }
}