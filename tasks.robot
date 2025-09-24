*** Settings ***
Documentation       Orders robots from RobotSpareBin Industries Inc.
...                 Saves the order HTML receipt as a PDF file.
...                 Saves the screenshot of the ordered robot.
...                 Embeds the screenshot of the robot to the PDF receipt.
...                 Creates ZIP archive of the receipts and the images.

Library             RPA.Browser.Selenium    auto_close=${FALSE}
Library             RPA.HTTP
Library             RPA.Tables
Library             RPA.PDF
Library             RPA.Archive
Library             RPA.RobotLogListener


*** Variables ***
${count}    ${1}


*** Tasks ***
Order robots from RobotSpareBin Industries Inc
    Open the robot orders website

    ${orders}=    Get Orders

    ${x}=    Set Variable    ${0}
    FOR    ${row}    IN    @{orders}
        ${x}=    Evaluate    ${x} + 1    # workaround per l'errore 'not appear in x seconds'
        IF    ${x} > 3    BREAK

        Close the annoying modal
        Fill the form    ${row}
        Download e store the response    ${row}
        Order another Robot
    END

    Archive output PDFs
    [Teardown]    Close RobotsSpareBin Browser


*** Keywords ***
Open the robot orders website
    Open Available Browser    https://robotsparebinindustries.com/#/robot-order

Get orders
    # [Arguments]    ${_order}
    Download the Csv file
    ${orders}=    Read table from CSV    orders.csv    header=${True}
    RETURN    ${orders}

Close the annoying modal
    Click Button    OK

Download the Csv file
    Download    https://robotsparebinindustries.com/orders.csv    overwrite=True

Fill the form
    [Arguments]    ${row}
    Log    ${row}
    Select From List By Index    head    ${row}[Head]
    Select Radio Button    body    ${row}[Body]
    Input Text    css:input.form-control    ${row}[Legs]
    Input Text    address    ${row}[Address]
    Scroll Element Into View    preview
    Click Button    preview

Store the receipt as a PDF file
    [Arguments]    ${Order_number}
    ${pdf_path}=    Set Variable    ${OUTPUT_DIR}${/}receipts${/}OrderResults${Order_number}.pdf
    # Wait Until Element Is Visible    id:receipt
    Mute Run On Failure    Get Element Attribute    # non genera o scrinshot dell'errore?
    ${order_results_html}=    Get Element Attribute    id:receipt    outerHTML
    Html To Pdf    ${order_results_html}    ${pdf_path}
    RETURN    ${pdf_path}

Take a screenshot of the robot
    [Arguments]    ${Order_number}
    ${img_path}=    Set Variable    ${OUTPUT_DIR}${/}images${/}robotImage${Order_number}.png
    Screenshot    robot-preview-image
    ...    ${img_path}    # ${OUTPUT_DIR}${/}images${/}robot-image-${Order_number}.png
    RETURN    ${img_path}

Embed the robot screenshot to the receipt PDF file
    [Arguments]    ${Order_number}    # ${screenshot_path}    ${pdf}
    ${file}=    Set Variable    ${OUTPUT_DIR}${/}receipts${/}OrderResults${Order_number}.pdf

    Open Pdf    ${file}    # ${OUTPUT_DIR}${/}receipts${/}Order_results-${Order_number}.pdf
    Add Watermark Image To Pdf
    ...    image_path=output${/}images${/}robotImage${Order_number}.png    # ${screenshot_path}    # ${OUTPUT_DIR}${/}images${/}robotImage${Order_number}.png
    ...    output_path=output${/}receiptsWithImage${/}OrderResults${Order_number}.pdf
    # ...    source_path= ${pdf}    # ${OUTPUT_DIR}${/}receipts${/}Order_results-${Order_number}.pdf
    Close Pdf    ${file}

Download e store the response
    [Arguments]    ${row}
    ${_screenshot}=    Take a screenshot of the robot    ${row}[Order number]
    submit order
    ${_pdf}=    Store the receipt as a PDF file    ${row}[Order number]
    Embed the robot screenshot to the receipt PDF file
    ...    ${row}[Order number]
    # ...    ${_screenshot}
    # ...    ${_pdf}

Order another Robot
    Wait Until Page Contains Element    order-another    10
    Scroll Element Into View    order-another
    Click Button    order-another

submit order
    Scroll Element Into View    order
    Wait Until Page Contains Element    order    10
    Click Button    order

Close RobotsSpareBin Browser
    Close Browser

Archive output PDFs
    Archive Folder With Zip
    ...    ${OUTPUT_DIR}${/}receiptsWithImage
    ...    ${OUTPUT_DIR}${/}robotSpareBinIndustries.zip
