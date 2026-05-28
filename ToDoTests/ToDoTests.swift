import XCTest
import CoreData
import SnapshotTesting

@testable import ToDo

final class ToDoTests: XCTestCase {
    var viewController: ViewController!

    override func setUpWithError() throws {
        try super.setUpWithError()
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        viewController = storyboard.instantiateViewController(withIdentifier: "ViewController") as? ViewController
        _ = viewController.view
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    override func tearDownWithError() throws {
        viewController = nil
        try super.tearDownWithError()
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    
    func testInitialState() {
        viewController.loadContext()
        XCTAssertEqual(viewController.todoList.count, 0, "The task count is zero")
    }
 
    func testLoadContext() {
        let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
        let newTask = Todo(context: context)
        newTask.title = "Test Task"
        try? context.save()
        
        viewController.loadContext()
        XCTAssertEqual(viewController.todoList.count, 1, "One saved data item is loaded")
        XCTAssertEqual((viewController.todoList.first as? Todo)?.title, "Test Task", "The name of the loaded task is correct")
    }
    
    func testViewControllerSnapshot() {
//         withSnapshotTesting(record: .all) {
//             assertSnapshot(of: viewController, as: .image(on: .iPhone13))
//         }

        assertSnapshot(of: viewController, as: .image(on: .iPhone13))
    }
}
