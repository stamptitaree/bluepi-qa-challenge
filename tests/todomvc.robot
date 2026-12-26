*** Settings ***
Documentation      BluePi QA Challenge #2: React TodoMVC functional regression.
...                Every case starts with an isolated browser context. No fake PASS results.
Resource           ../resources/todo.resource
Test Setup         Start Clean Todo Session
Test Teardown      End Todo Session

*** Test Cases ***
TD01 Add Multiple Tasks
    [Tags]    TD01    P0    smoke    create
    Add Todo    Buy milk
    Add Todo    Read book
    Add Todo    Pay bill
    Todo Labels Should Match    Buy milk    Read book    Pay bill
    Remaining Count Should Be    3
    Input Should Be Empty

TD02-01 Ignore Empty Input
    [Tags]    TD02    P1    negative
    Add Todo    Existing
    Add Todo    ${EMPTY}
    Todo Labels Should Match    Existing
    Remaining Count Should Be    1

TD02-02 Ignore Single Space Input
    [Tags]    TD02    P1    negative
    Add Todo    Existing
    Add Todo    ${SPACE}
    Todo Labels Should Match    Existing
    Remaining Count Should Be    1

TD02-03 Ignore Whitespace Only Input
    [Tags]    TD02    P1    negative
    Add Todo    Existing
    Add Todo    ${SPACE}${SPACE}${SPACE}
    Todo Labels Should Match    Existing
    Remaining Count Should Be    1

TD03-01 Trim Surrounding Whitespace
    [Tags]    TD03    P1    boundary
    Add Todo    ${SPACE}${SPACE}Buy milk${SPACE}${SPACE}
    Todo Labels Should Match    Buy milk

TD03-02 Preserve Thai Unicode
    [Tags]    TD03    P1    unicode
    Add Todo    ทดสอบภาษาไทย
    Todo Labels Should Match    ทดสอบภาษาไทย

TD03-03 HTML-Like Input Is Treated As Text
    [Tags]    TD03    P1    security
    Add Todo    <b>text</b> & 123
    Todo Labels Should Match    <b>text</b> & 123
    Get Element Count    ${TODO_ITEMS} >> css=label b    ==    0

TD04 Complete And Reactivate
    [Tags]    TD04    P0    smoke    state
    Add Todo    A
    Add Todo    B
    Complete Todo At Index    0
    Todo Checkbox Should Be    0    ${TRUE}
    Remaining Count Should Be    1
    Reactivate Todo At Index    0
    Todo Checkbox Should Be    0    ${FALSE}
    Remaining Count Should Be    2

TD05 Edit On Enter
    [Tags]    TD05    P0    edit
    Add Todo    Old
    Edit Todo At Index    0    New
    Todo Labels Should Match    New
    Remaining Count Should Be    1

TD06 Cancel Edit On Escape
    [Tags]    TD06    P1    edit
    Add Todo    Original
    Edit Todo At Index    0    Discard    Escape
    Todo Labels Should Match    Original

TD07 Empty Edit Removes Task
    [Tags]    TD07    P1    edit    boundary
    Add Todo    Keep
    Add Todo    Remove
    Edit Todo At Index    1    ${SPACE}${SPACE}${SPACE}
    Todo Labels Should Match    Keep
    Remaining Count Should Be    1

TD08 Delete One Todo
    [Tags]    TD08    P0    delete
    Add Todo    Keep
    Add Todo    Remove
    Delete Todo At Index    1
    Todo Labels Should Match    Keep
    Remaining Count Should Be    1

TD09 Filter All Active And Completed
    [Tags]    TD09    P0    smoke    filter
    Add Todo    Active task
    Add Todo    Completed task
    Complete Todo At Index    1
    Filter Todos    Active
    Todo Labels Should Match    Active task
    Remaining Count Should Be    1
    Filter Todos    Completed
    Todo Labels Should Match    Completed task
    Filter Todos    All
    Todo Labels Should Match    Active task    Completed task

TD10 Clear Completed Preserves Active
    [Tags]    TD10    P0    clear
    Add Todo    Active
    Add Todo    Done
    Complete Todo At Index    1
    Click    ${CLEAR_COMPLETED}
    Todo Labels Should Match    Active
    Remaining Count Should Be    1
    Wait For Elements State    ${CLEAR_COMPLETED}    hidden

TD11 Toggle All Twice
    [Tags]    TD11    P1    state
    Add Todo    A
    Add Todo    B
    Click    ${TOGGLE_ALL_LABEL}
    Todo Checkbox Should Be    0    ${TRUE}
    Todo Checkbox Should Be    1    ${TRUE}
    Remaining Count Should Be    0
    Click    ${TOGGLE_ALL_LABEL}
    Todo Checkbox Should Be    0    ${FALSE}
    Todo Checkbox Should Be    1    ${FALSE}
    Remaining Count Should Be    2

TD12 Persist Tasks And States After Reload
    [Tags]    TD12    P0    smoke    persistence
    Add Todo    Keep active
    Add Todo    Keep completed
    Complete Todo At Index    1
    Go To    ${BASE_URL}
    Todo Labels Should Match    Keep active    Keep completed
    Todo Checkbox Should Be    0    ${FALSE}
    Todo Checkbox Should Be    1    ${TRUE}
    Remaining Count Should Be    1

TD13 Duplicate Titles Have Independent State
    [Tags]    TD13    P1    state
    Add Todo    Same
    Add Todo    Same
    Todo Labels Should Match    Same    Same
    Complete Todo At Index    0
    Todo Checkbox Should Be    0    ${TRUE}
    Todo Checkbox Should Be    1    ${FALSE}
    Remaining Count Should Be    1

TD14 Save Edit On Blur
    [Tags]    TD14    P1    edit
    Add Todo    Old
    Open Todo Editor At Index    0
    Fill Text    ${TODO_ITEMS} >> nth=0 >> css=input.edit    Updated
    Click    ${NEW_TODO}
    Todo Labels Should Match    Updated

TD15 Clear Last Completed Task
    [Tags]    TD15    P1    clear
    Add Todo    A
    Complete Todo At Index    0
    Click    ${CLEAR_COMPLETED}
    Todo Count Should Be    0
    Wait For Elements State    ${NEW_TODO}    visible
    Input Should Be Empty
