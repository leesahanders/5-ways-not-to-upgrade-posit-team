Feature: Sales dashboard
  @connect
  Scenario: The sales team can get their regional report
    Given the sales dashboard is deployed
    When a person opens the dashboard
    And they pick the "West" region
    Then the total revenue is "$97,950"
    And they can download a report for "West"
