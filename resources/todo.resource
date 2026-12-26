*** Settings ***
Library       Browser    timeout=10s
Library       Collections
Resource      locators.resource

*** Variables ***
${BASE_URL}       https://demo.playwright.dev/todomvc/#/
${HEADLESS}       ${TRUE}

*** Keywords ***
Start Clean Todo Session
    [Documentation]    Fresh browser/context prevents LocalStorage contamination between tests.
    New Browser    chromium    headless=${HEADLESS}
    New Context
    New Page    ${BASE_URL}
    Wait For Elements State    ${NEW_TODO}    visible
    Todo Count Should Be    0

End Todo Session
    Close Browser

Add Todo
    [Arguments]    ${title}
    Fill Text    ${NEW_TODO}    ${title}
    Press Keys    ${NEW_TODO}    Enter

Todo Count Should Be
    [Arguments]    ${expected}
    Get Element Count    ${TODO_ITEMS}    ==    ${expected}

Todo Labels Should Match
    [Arguments]    @{expected}
    [Documentation]    Wait for the rendered list to match after asynchronous UI updates.
    Wait Until Keyword Succeeds    5s    100ms    Assert Todo Labels    @{expected}

Assert Todo Labels
    [Arguments]    @{expected}
    ${count}=    Get Length    ${expected}
    Todo Count Should Be    ${count}
    FOR    ${index}    ${title}    IN ENUMERATE    @{expected}
        ${actual}=    Get Text    ${TODO_ITEMS} >> nth=${index} >> css=label
        Should Be Equal As Strings    ${actual}    ${title}
    END

Remaining Count Should Be
    [Arguments]    ${n}
    ${text}=    Get Text    ${REMAINING_COUNT}
    ${word}=    Set Variable If    ${n} == 1    item    items
    Should Contain    ${text}    ${n} ${word} left

Todo Checkbox Should Be
    [Arguments]    ${index}    ${expected}
    ${checked}=    Get Checkbox State    ${TODO_ITEMS} >> nth=${index} >> css=input.toggle
    Should Be Equal    ${checked}    ${expected}

Complete Todo At Index
    [Arguments]    ${index}
    Check Checkbox    ${TODO_ITEMS} >> nth=${index} >> css=input.toggle

Reactivate Todo At Index
    [Arguments]    ${index}
    Uncheck Checkbox    ${TODO_ITEMS} >> nth=${index} >> css=input.toggle

Open Todo Editor At Index
    [Arguments]    ${index}
    Click With Options    ${TODO_ITEMS} >> nth=${index} >> css=label    clickCount=2
    Wait For Elements State    ${TODO_ITEMS} >> nth=${index} >> css=input.edit    visible

Edit Todo At Index
    [Arguments]    ${index}    ${new_text}    ${commit_key}=Enter
    Open Todo Editor At Index    ${index}
    Fill Text    ${TODO_ITEMS} >> nth=${index} >> css=input.edit    ${new_text}
    Press Keys    ${TODO_ITEMS} >> nth=${index} >> css=input.edit    ${commit_key}

Delete Todo At Index
    [Arguments]    ${index}
    Hover    ${TODO_ITEMS} >> nth=${index}
    Click    ${TODO_ITEMS} >> nth=${index} >> css=button.destroy

Filter Todos
    [Arguments]    ${name}
    IF    '${name}' == 'Active'
        Click    ${FILTER_ACTIVE}
    ELSE IF    '${name}' == 'Completed'
        Click    ${FILTER_COMPLETED}
    ELSE
        Click    ${FILTER_ALL}
    END

Input Should Be Empty
    ${value}=    Get Property    ${NEW_TODO}    value
    Should Be Empty    ${value}
