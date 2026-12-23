@id:issue-start
Feature: Start on an issue
  As a developer with an idea written down as an issue
  I want NoVibe to start on it when I label it
  So that work begins without me opening a session or staying connected

  Scenario: NoVibe starts on an issue the developer labels
    Given "acme/app" has issue 12 "Export orders as CSV"
    When developer "dev-42" puts the label "novibe" on issue 12
    Then within a minute NoVibe comments on issue 12 that it has started
    And the comment links the run, where "dev-42" can follow its log

  Scenario: The developer gets a spec to agree as a draft pull request
    Given "acme/app" has issue 12 "Export orders as CSV"
    And developer "dev-42" put the label "novibe" on issue 12
    When NoVibe has finished its run on issue 12
    Then "acme/app" has a draft pull request by NoVibe with a spec for "Export orders as CSV"
    And the pull request links issue 12 and lists what NoVibe assumed

  @backlog
  Scenario: NoVibe splits an issue and starts on the smaller ones
    Given developer "dev-42" put the label "novibe" on issue 12 "Export orders as CSV" of "acme/app"
    When NoVibe splits issue 12 into "Export one order", "Export a month of orders" and "Choose the columns"
    Then "acme/app" has the three new issues, each linked to issue 12 and labelled "novibe"
    And NoVibe comments on each of the three that it has started
