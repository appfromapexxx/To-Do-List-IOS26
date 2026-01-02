//
//  ViewController.swift
//  To-Do-List-IOS26
//
//  Created by 程式猿 on 2021/3/22.
//

import UIKit
import RealmSwift
import ChameleonFramework

class TosoListViewController: UITableViewController {
    
    private let realm = try! Realm()
    private var items: Results<Item>?
    var selectedCategory: Category? {
        didSet {
            loadItems()
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.rowHeight = 56
        tableView.backgroundColor = .systemBackground
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard let category = selectedCategory else { return }
        navigationItem.title = category.name
        let textColor = UIColor(contrastingBlackOrWhiteColorOn: categoryColor, isFlat: true) ?? .label
        applyNavigationBarAppearance(backgroundColor: categoryColor, foregroundColor: textColor)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        applyNavigationBarAppearance(backgroundColor: .systemBackground, foregroundColor: .label)
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items?.count ?? 0
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ToDoItemCell", for: indexPath)
        guard let item = items?[indexPath.row] else { return cell }
        
        let backgroundColor = color(for: indexPath.row)
        let textColor = UIColor(contrastingBlackOrWhiteColorOn: backgroundColor, isFlat: true) ?? .label
        var content = cell.defaultContentConfiguration()
        content.text = item.title
        content.textProperties.color = textColor
        cell.contentConfiguration = content
        cell.accessoryType = item.done ? .checkmark : .none
        cell.tintColor = textColor
        cell.backgroundColor = backgroundColor
        cell.contentView.backgroundColor = backgroundColor
        return cell
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let item = items?[indexPath.row] else { return }
        do {
            try realm.write {
                item.done.toggle()
            }
        } catch {
            print("Toggle failed: \(error)")
        }
        tableView.reloadRows(at: [indexPath], with: .automatic)
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    @IBAction func addBtnPressed(_ sender: UIBarButtonItem) {
        var textField = UITextField()
        let alert = UIAlertController(title: "加新的 TODO", message: "", preferredStyle: .alert)
        let action = UIAlertAction(title: "加一個項目", style: .default) { (action) in
            guard let text = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !text.isEmpty,
                  let currentCategory = self.selectedCategory else { return }
            do {
                try self.realm.write {
                    let newItem = Item()
                    newItem.title = text
                    newItem.done = false
                    currentCategory.items.append(newItem)
                }
            } catch {
                print("Add item failed: \(error)")
            }
            self.tableView.reloadData()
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
            guard let deletItem = items?[indexPath.row] else { return }
            do {
                try realm.write {
                    realm.delete(deletItem)
                }
                tableView.deleteRows(at: [indexPath], with: .fade)
            } catch {
                print("Delete item failed: \(error)")
            }
            tableView.reloadData()
        } else if editingStyle == .insert {
            // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view.
        }
    }
    
    func loadItems() {
        items = selectedCategory?.items.sorted(byKeyPath: "title", ascending: true)
        tableView.reloadData()
    }
    
    private var categoryColor: UIColor {
        if let hexString = selectedCategory?.colorHex,
           let color = UIColor(hexString: hexString) {
            return color
        }
        return .systemBackground
    }
    
    private func color(for index: Int) -> UIColor {
        guard let total = items?.count, total > 0 else { return categoryColor }
        let percentage = CGFloat(index) / CGFloat(max(total - 1, 1))
        return categoryColor.darken(byPercentage: min(percentage * 0.35, 0.35)) ?? categoryColor
    }
    
    private func filterItems(with query: String?) {
        let trimmed = query?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmed.isEmpty else {
            loadItems()
            return
        }
        items = selectedCategory?.items
            .filter("title CONTAINS[cd] %@", trimmed)
            .sorted(byKeyPath: "title", ascending: true)
        tableView.reloadData()
    }
    
}

extension TosoListViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        filterItems(with: searchBar.text)
    }
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            loadItems()
            DispatchQueue.main.async {
                searchBar.resignFirstResponder()
            }
        } else {
            filterItems(with: searchText)
        }
    }
}
