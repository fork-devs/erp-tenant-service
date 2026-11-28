@US06 @EP02 @erp-tenant-service
# User Story: US06 - Manage physical branches and commercial subscriptions per location
Feature: Physical Branches and Location Subscriptions
  As a workshop administrator
  I want to register, update, and manage commercial subscriptions for physical workshop branches
  So that multi-branch operations scale within the contracted SaaS plan limits

  Background:
    Given the "erp-tenant-service" REST API is available at "/api/v1"

  @US06 @happy-path
  # User Story: US06 - Create a physical branch under an authorized workshop
  Scenario: Workshop administrator creates a new physical branch
    Given an authenticated user with role "WORKSHOP_ADMIN" authorized for workshop "workshop-uuid-01"
    When the client sends a "POST" request to "/api/v1/branches" with JSON payload:
      """
      {
        "workshopId": "workshop-uuid-01",
        "name": "Sede Surquillo",
        "address": "Av. Angamos Este 2100",
        "phone": "+51987654321",
        "bayCapacity": 6
      }
      """
    Then the response status code should be 201
    And the JSON response should contain a generated "id"
    And the JSON response field "name" should equal "Sede Surquillo"

  @US06 @negative
  # User Story: US06 - Reject branch query for non-existent branch ID
  Scenario: Fetching a non-existent branch returns HTTP 404 Not Found
    Given an authenticated user with role "WORKSHOP_ADMIN"
    When the client sends a "GET" request to "/api/v1/branches/00000000-0000-0000-0000-000000009999"
    Then the response status code should be 404
    And the JSON response should contain an error message indicating branch not found

  @US06 @happy-path @b2c-catalog
  # User Story: US06 - Query B2C branch catalog and resolve branch operating hours availability
  Scenario: Authenticated customer queries the B2C branch catalog and branch availability
    Given an authenticated user with role "CUSTOMER"
    When the client sends a "GET" request to "/api/v1/branches/catalog"
    Then the response status code should be 200
    When the client sends a "GET" request to "/api/v1/branches/branch-uuid-01/availability?date=2026-11-30"
    Then the response status code should be 200
    And the JSON response should contain availability fields "open", "openTime", and "closeTime"

  @US06 @happy-path @operating-hours
  # User Story: US06 - Configure workshop operating hours and branch holiday exceptions
  Scenario: Workshop administrator configures weekly operating hours for a workshop
    Given an authenticated user with role "WORKSHOP_ADMIN" authorized for workshop "workshop-uuid-01"
    When the client sends a "PUT" request to "/api/v1/workshops/workshop-uuid-01/operating-hours" with JSON payload:
      """
      {
        "schedule": [
          {
            "dayOfWeek": "MONDAY",
            "openTime": "08:00:00",
            "closeTime": "18:00:00",
            "active": true
          }
        ]
      }
      """
    Then the response status code should be 200

  @US06 @negative @operating-hours
  # User Story: US06 - Reject unauthorized operating hours mutation by customer
  Scenario: Customer attempting to update branch operating hours receives HTTP 403 Forbidden
    Given an authenticated user with role "CUSTOMER"
    When the client sends a "PUT" request to "/api/v1/branches/branch-uuid-01/operating-hours" with JSON payload:
      """
      {
        "schedule": [
          {
            "dayOfWeek": "MONDAY",
            "openTime": "09:00:00",
            "closeTime": "17:00:00",
            "active": true
          }
        ]
      }
      """
    Then the response status code should be 403
