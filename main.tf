terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "=4.1.0"
    }

    random = {
      source  = "hashicorp/random"
      version = "=3.8.1"
    }

  }
}

provider "azurerm" {
  features {}
  subscription_id = "3556e95d-01ce-4530-a696-7b54261a79c2"
}


resource "random_integer" "ri" {
  min = 10000
  max = 99999
}


resource "azurerm_resource_group" "arg" {
  name     = "ContactBook${random_integer.ri.result}"
  location = "Poland Central"
}

resource "azurerm_service_plan" "app-service-plan" {
  name                = "contact-book-service-plan-${random_integer.ri.result}"
  resource_group_name = azurerm_resource_group.arg.name
  location            = azurerm_resource_group.arg.location
  sku_name            = "F1"
  os_type             = "Linux"
}

resource "azurerm_linux_web_app" "web-app" {
  name                = "contact-book-web-app-${random_integer.ri.result}"
  location            = azurerm_resource_group.arg.location
  resource_group_name = azurerm_resource_group.arg.name
  service_plan_id     = azurerm_service_plan.app-service-plan.id

  site_config {
    application_stack {
      node_version = "20-lts"
    }

    always_on = false
  }
}

resource "azurerm_app_service_source_control" "source-control" {
  app_id                 = azurerm_linux_web_app.web-app.id
  repo_url               = "https://github.com/nakov/ContactBook"
  branch                 = "master"
  use_manual_integration = true
}



