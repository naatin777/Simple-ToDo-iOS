import UIKit
import CoreData

class EditViewController: UIViewController {
    
    @IBOutlet weak var themeSegmentedControl: UISegmentedControl!
    
    override func viewDidLoad() {
        view.backgroundColor = .systemBackground
        
        let savedIndex = UserDefaults.standard.integer(forKey: K.UserDefaults.themeIndex)
        themeSegmentedControl.selectedSegmentIndex = savedIndex
    }
    
    @IBAction func themeChanged(_ sender: UISegmentedControl) {
        let style: UIUserInterfaceStyle
        switch sender.selectedSegmentIndex {
        case 0:
            style = .light
        case 1:
            style = .unspecified
        case 2:
            style = .dark
        default:
            style = .unspecified
        }
        view.window?.overrideUserInterfaceStyle = style
        
        UserDefaults.standard.set(sender.selectedSegmentIndex, forKey: K.UserDefaults.themeIndex)
    }
}
