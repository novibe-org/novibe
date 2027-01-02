@id:126
Feature: Guard rail enforcement
  As the driver of a repository that works the NoVibe way
  I want every pull request to show whether the guard rails held, and why one was overridden
  So that I know it for everything I merge, also when someone skipped the hooks

  The pull request is judged by the guard rails of the default branch, never by those it brings.

  Background:
    Given pull request 12 of "acme/shop" has the commit "spec: refunds", which also changes "src/refund.ts"
    And it was pushed with the hooks skipped

  Rule: A broken guard rail stops the pull request, unless its description gives a reason

    Scenario: A guard rail broken with the hooks skipped
      Given the description of pull request 12 names no override
      When the guard rails judge pull request 12
      Then its check is red and names "phases", the commit "spec: refunds" and "src/refund.ts"

    Scenario: A guard rail overridden with a reason
      Given the description of pull request 12 says "Guard override: phases — the client is generated from the spec"
      When the guard rails judge pull request 12
      Then its check is green and shows "phases" as overridden, because "the client is generated from the spec"

    Scenario: A guard rail overridden without a reason
      Given the description of pull request 12 says "Guard override: phases"
      When the guard rails judge pull request 12
      Then its check is red and says that the override of "phases" gives no reason

  @backlog
  Rule: The guard rails that need a tool of the project hold on the pull request too

    Scenario: A feature without an id, pushed with the hooks skipped
      Given pull request 12 also adds "features/refunds/refund.feature" without an id
      When the guard rails judge pull request 12
      Then its check is red and names "gherkin" and "features/refunds/refund.feature"
