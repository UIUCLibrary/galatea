Feature: clean tsv data
  Scenario: Clean a tsv file with duplicates values in content
    Given Tsv file with duplicate values named sample_with_duplicates.tsv
    And I have opened the application
    And I have an output directory to save the cleaned tsv file
    When I load sample_with_duplicates.tsv into the application
    And I open the clean dialog box
    Then the clean dialog box should be displayed
    When set the clean options
    And I click the ok button
    And I save the current document as a new file named cleaned_output.tsv
    Then cleaned_output.tsv file should contain the cleaned tsv data

  Scenario: Clean a tsv file with duplicates values in content but open another file before saving
    Given Tsv file with duplicate values named sample_with_duplicates.tsv
    And Tsv file with duplicate values named sample_with_duplicates2.tsv
    And I have opened the application
    And I have an output directory to save the cleaned tsv file
    When I load sample_with_duplicates.tsv into the application
    And I open the clean dialog box
    And set the clean options
    And I click the ok button
    Then trying to load another file triggers a confirmation dialog box
#    Then I get a confirmation dialog box asking if I want to save the current document before opening another file
