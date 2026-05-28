import XCTest

final class ToDoUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
        
        let app = XCUIApplication()
        app.launchArguments.append("-UITest")
        app.launch()
    }

    func testAddTaskAutomation() throws {
        let app = XCUIApplication()
        
        let textField = app.textFields.firstMatch
        XCTAssertTrue(textField.exists, "Text field not found")
        textField.tap()
        
        textField.typeText("UI Test Task")
        
        let addButton = app.buttons["AddButton"]
        
        addButton.tap()
        
        let newCell = app.staticTexts["UI Test Task"]
        XCTAssertTrue(newCell.exists, "I cannot find the automatically added task on the screen")
    }
    
    func testAddMultipleTasks() throws {
        let app = XCUIApplication()
        let textField = app.textFields.firstMatch
        let addButton = app.buttons["AddButton"]
            
        textField.tap()
        textField.typeText("Task 1")
        addButton.tap()
            
        textField.tap()
        textField.typeText("Task 2")
        addButton.tap()
            
        XCTAssertTrue(app.staticTexts["Task 1"].exists)
        XCTAssertTrue(app.staticTexts["Task 2"].exists)
    }
    
    func testAddEmptyTask() throws {
        let app = XCUIApplication()
        let addButton = app.buttons["AddButton"]
            
        addButton.tap()
        
        let emptyCell = app.staticTexts[""]
        XCTAssertFalse(emptyCell.exists, "An empty task is incorrectly added")
    }
    
    func testDeleteTask() throws {
        let app = XCUIApplication()
        
        let textField = app.textFields.firstMatch
        textField.tap()
        textField.typeText("A task to be deleted")
        app.buttons["AddButton"].tap()
        
        let taskToSwipe = app.staticTexts["A task to be deleted"]
        XCTAssertTrue(taskToSwipe.exists)
  
        taskToSwipe.swipeLeft()
        
        let dynamicDeleteButton = app.tables.buttons.firstMatch
        if dynamicDeleteButton.exists {
            dynamicDeleteButton.tap()
        } else {
            XCTFail("Swiping the task does not show the option to delete")
        }
        
        XCTAssertFalse(taskToSwipe.exists, "The deleted task is still showing on the screen")
    }
    
    func testCheckTask() throws {
        let app = XCUIApplication()
        
        let textField = app.textFields.firstMatch
        textField.tap()
        textField.typeText("A task to be checked")
        app.buttons["AddButton"].tap()
        
        let targetCell = app.cells.containing(.staticText, identifier: "A task to be checked").firstMatch
        XCTAssertTrue(targetCell.exists)
        
        XCTAssertFalse(targetCell.isSelected, "Initially, it is unchecked")
        targetCell.tap()
        XCTAssertTrue(targetCell.isSelected, "It is not checked after being tapped.")
        targetCell.tap()
        XCTAssertFalse(targetCell.isSelected, "It remains checked even after being tapped again")
    }
}
 
