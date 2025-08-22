terraform {
  backend "s3" {
    bucket = "tf-state"
    key    = "test.tfstate"
    region = "main"
    endpoints = {
      s3 = "https://192.168.40.11:8444"
    }
    access_key                  = "DD2HPMQ7MY8T0GF66KHL"
    secret_key                  = "OfrfYqTSQPz3kLfAYOGFEAujgPeBXkMh2Fu2hw8H"
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    insecure                    = true
  }
}