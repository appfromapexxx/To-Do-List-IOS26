//
//  CategoryTableViewController.swift
//  To-Do-List-IOS26
//
//  Created by 程式猿 on 2021/3/24.
//

import UIKit
import RealmSwift
import ChameleonFramework

class CategoryTableViewController: UITableViewController {
    
    private let realm = try! Realm()
    private var categories: Results<Category>?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.rowHeight = 56
        tableView.backgroundColor = .systemBackground
        loadCategories()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationItem.title = "清單分類"
        applyNavigationBarAppearance(backgroundColor: .systemBackground, foregroundColor: .label)
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return categories?.count ?? 0
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell", for: indexPath)
        guard let category = categories?[indexPath.row] else {
            return cell
        }
        let backgroundColor = resolvedColor(for: category)
        let textColor = UIColor(contrastingBlackOrWhiteColorOn: backgroundColor, isFlat: true) ?? .label
        
        var content = cell.defaultContentConfiguration()
        content.text = category.name
        content.textProperties.color = textColor
        cell.contentConfiguration = content
        cell.backgroundColor = backgroundColor
        cell.contentView.backgroundColor = backgroundColor
        return cell
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        performSegue(withIdentifier: "GoToItem", sender: self)
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        let destnationVC = segue.destination as! TosoListViewController
        if let indexPath = tableView.indexPathForSelectedRow {
            destnationVC.selectedCategory = categories?[indexPath.row]
        }
    }

    @IBAction func addBtnPressed(_ sender: UIBarButtonItem) {
        var textField = UITextField()
        let alert = UIAlertController(title: "加新的 TODO", message: "", preferredStyle: .alert)
        let action = UIAlertAction(title: "加一個項目", style: .default) { (action) in
            guard let name = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !name.isEmpty else { return }
            let newCategory = Category()
            newCategory.name = name
            let color = UIColor.randomFlat() ?? .systemBlue
            newCategory.colorHex = color.hexValue()
            self.save(category: newCategory)
        }
        alert.addTextField { (alertTextField) in
            alertTextField.placeholder = "增加新項目"
            textField = alertTextField
        }
        alert.addAction(action)
        present(alert, animated: true, completion: nil)
    }
    
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            guard let deletItem = categories?[indexPath.row] else { return }
            do {
                try realm.write {
                    realm.delete(deletItem)
//                    realm.delete(deletItem.items)
                }
                tableView.deleteRows(at: [indexPath], with: .fade)
            } catch {
                print("Realm delete failed: \(error)")
            }
            tableView.reloadData()
        } else if editingStyle == .insert {
            // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view.
        }
    }
    
    private func save(category: Category) {
        do {
            try realm.write {
                realm.add(category)
            }
        } catch {
            print("Error:\(error)")
        }
        tableView.reloadData()
    }
    
    private func loadCategories() {
        categories = realm.objects(Category.self).sorted(byKeyPath: "name", ascending: true)
        tableView.reloadData()
    }
    
    private func resolvedColor(for category: Category) -> UIColor {
        if let color = UIColor(hexString: category.colorHex) {
            return color
        }
        let color = UIColor.randomFlat() ?? .systemBlue
        do {
            try realm.write {
                category.colorHex = color.hexValue()
            }
        } catch {
            print("Failed to persist category color: \(error)")
        }
        return color
    }
    
}
