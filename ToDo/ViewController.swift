import UIKit
import CoreData

class ViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    var todoList: [NSManagedObject] = []

    @IBOutlet weak var inputTask: UITextField!
    @IBOutlet weak var todoTableView: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        todoTableView.dataSource = self
        todoTableView.delegate = self
        
        loadContext()
        
        let longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        todoTableView.addGestureRecognizer(longPressGesture)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        let themeIndex = UserDefaults.standard.integer(forKey: K.UserDefaults.themeIndex)
        let style: UIUserInterfaceStyle
        switch themeIndex {
        case 0: style = .light
        case 1: style = .unspecified
        case 2: style = .dark
        default: style = .unspecified
        }
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            windowScene.windows.forEach { window in
                window.overrideUserInterfaceStyle = style
            }
        }
    }
    
    func loadContext() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let context = appDelegate.persistentContainer.viewContext
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: K.CoreData.entityName)
        
        do {
            todoList = try context.fetch(fetchRequest)
            todoTableView.reloadData()
        } catch let error as NSError {
            print("\(error)")
        }
    }

    @IBAction func addTaskTapped(_ sender: UIButton) {
        guard let taskText = inputTask.text, !taskText.isEmpty else { return }
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let context = appDelegate.persistentContainer.viewContext
        
        guard let entity = NSEntityDescription.entity(forEntityName: K.CoreData.entityName, in: context) else { return }
        let todo = NSManagedObject(entity: entity, insertInto: context)
                
        todo.setValue(taskText, forKey: K.CoreData.keyTitle)
        todo.setValue(false, forKey: K.CoreData.keyCheck)
        
        do {
            try context.save()
            todoList.append(todo)
            todoTableView.reloadData()
            inputTask.text = ""
        } catch let error as NSError {
            print("\(error)")
        }
    }
    
    @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        if gesture.state != .began { return }
        
        let touchPoint = gesture.location(in: todoTableView)
        
        if let indexPath = todoTableView.indexPathForRow(at: touchPoint) {
            let todo = todoList[indexPath.row]
            let currentTitle = todo.value(forKeyPath: K.CoreData.keyTitle) as? String ?? ""
            let alert = UIAlertController(
                title: NSLocalizedString("alert_title", comment: ""),
                message: NSLocalizedString("alert_message", comment: ""),
                preferredStyle: .alert
            )
            alert.addTextField { textField in
                textField.text = currentTitle
            }
            let saveAction = UIAlertAction(title: NSLocalizedString("save", comment: ""), style: .default) { _ in
                if let textField = alert.textFields?.first, let newTitle = textField.text, !newTitle.isEmpty {
                    todo.setValue(newTitle, forKeyPath: K.CoreData.keyTitle)
                    
                    guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
                    let context = appDelegate.persistentContainer.viewContext
                    
                    do {
                        try context.save()
                        self.todoTableView.reloadRows(at: [indexPath], with: .fade)
                    } catch let error as NSError {
                        print("\(error)")
                    }
                }
            }
            let cancelAction = UIAlertAction(title: NSLocalizedString("cancel", comment: ""), style: .cancel)
            alert.addAction(saveAction)
            alert.addAction(cancelAction)
            present(alert, animated: true, completion: nil)
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return todoList.count
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let todo = todoList[indexPath.row]
        
        let currentStatus = todo.value(forKey: K.CoreData.keyCheck) as? Bool ?? false
        todo.setValue(!currentStatus, forKey: K.CoreData.keyCheck)
        
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let context = appDelegate.persistentContainer.viewContext
        
        do {
            try context.save()
            tableView.reloadRows(at: [indexPath], with: .fade)
        } catch let error as NSError {
            print("\(error)")
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: K.Cell.identifier, for: indexPath)
        let todo = todoList[indexPath.row]
        
        cell.textLabel?.text = todo.value(forKeyPath: K.CoreData.keyTitle) as? String
        
        let isChecked = todo.value(forKeyPath: K.CoreData.keyCheck) as? Bool ?? false
        
        if isChecked {
            cell.accessoryType = .checkmark
        } else {
            cell.accessoryType = .none
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let todoToDelete = todoList[indexPath.row]
            guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
            let context = appDelegate.persistentContainer.viewContext
            context.delete(todoToDelete)
            
            do {
                try context.save()
                todoList.remove(at: indexPath.row)
                tableView.deleteRows(at: [indexPath], with: .fade)
            } catch let error as NSError {
                print("\(error)")
            }
        }
    }
}

