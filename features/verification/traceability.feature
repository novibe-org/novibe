@id:novibe-87
Feature: Traceability
  As the driver of a repository that already has its own tests,
  I want a scenario I agreed to be proven by the test that already checks it,
  so that what my team has already tested is not tested a second time.

  Scenario: The driver is offered the existing test that checks the scenario
    Given the shop already lets customers pay by card, checked by the test "pays an order with a card" that the shop's repository runs
    And the driver agreed the scenario "Customer 10042 pays order 5001 by card"
    When the scenario is built
    Then the driver is offered "pays an order with a card", retold step by step against the scenario, with what it does not check
    And nothing is written for the scenario until the driver answers

  Rule: An existing test proves a scenario only once it was seen failing when the scenario's outcome is broken

    Scenario: The existing test fails when the outcome is broken, and is adopted
      Given the driver accepted "pays an order with a card" for "Customer 10042 pays order 5001 by card"
      When "pays an order with a card" fails with order 5001 deliberately left unpaid, and passes once that is undone
      Then the pull request lists the scenario as proven by "pays an order with a card", failing when order 5001 is left unpaid
      And every later run of the scenario runs "pays an order with a card" as its steps

    Scenario: The existing test still passes when the outcome is broken, and is not adopted
      Given the driver accepted "pays an order with a card" for "Customer 10042 pays order 5001 by card"
      When "pays an order with a card" still passes with order 5001 deliberately left unpaid
      Then the driver is told "pays an order with a card" does not check that order 5001 is paid
      And the scenario gets a test of its own, seen failing before it passes
