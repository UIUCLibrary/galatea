Feature: clean tsv data
  Scenario: Clean a tsv file with duplicates values in content
    Given Tsv file with duplicate values
    And I have opened the application
    And I have an output directory to save the cleaned tsv file
    And I loaded the tsv file into the application
    When I open the clean dialog box
    Then the clean dialog box should be displayed
    When set the clean options
    And I click the ok button
    And I save the current document as a new file named "cleaned_output.tsv"
    Then "cleaned_output.tsv" file should contain the cleaned tsv data
