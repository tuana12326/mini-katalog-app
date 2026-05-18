import UIKit

class CartViewController: UIViewController {

    private var items: [Product] { CartManager.shared.items }

    private lazy var tableView: UITableView = {
        let tv = UITableView()
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.register(CartCell.self, forCellReuseIdentifier: CartCell.identifier)
        tv.delegate = self
        tv.dataSource = self
        tv.rowHeight = UITableView.automaticDimension
        tv.estimatedRowHeight = 80
        return tv
    }()

    private let totalContainerView: UIView = {
        let v = UIView()
        v.backgroundColor = .systemBackground
        v.translatesAutoresizingMaskIntoConstraints = false
        let separator = UIView()
        separator.backgroundColor = .systemGray5
        separator.translatesAutoresizingMaskIntoConstraints = false
        v.addSubview(separator)
        NSLayoutConstraint.activate([
            separator.topAnchor.constraint(equalTo: v.topAnchor),
            separator.leadingAnchor.constraint(equalTo: v.leadingAnchor),
            separator.trailingAnchor.constraint(equalTo: v.trailingAnchor),
            separator.heightAnchor.constraint(equalToConstant: 0.5)
        ])
        return v
    }()

    private let totalLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 17, weight: .semibold)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let emptyStateLabel: UILabel = {
        let l = UILabel()
        l.text = "Sepetiniz boş\n🛒"
        l.textAlignment = .center
        l.numberOfLines = 0
        l.font = .systemFont(ofSize: 18)
        l.textColor = .systemGray
        l.translatesAutoresizingMaskIntoConstraints = false
        l.isHidden = true
        return l
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Sepet"
        view.backgroundColor = .systemBackground
        setupLayout()
        updateTotal()
        NotificationCenter.default.addObserver(self, selector: #selector(cartUpdated), name: .cartUpdated, object: nil)
    }

    private func setupLayout() {
        view.addSubview(tableView)
        view.addSubview(totalContainerView)
        view.addSubview(emptyStateLabel)
        totalContainerView.addSubview(totalLabel)

        NSLayoutConstraint.activate([
            totalContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            totalContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            totalContainerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            totalContainerView.heightAnchor.constraint(equalToConstant: 60),

            totalLabel.centerYAnchor.constraint(equalTo: totalContainerView.centerYAnchor),
            totalLabel.leadingAnchor.constraint(equalTo: totalContainerView.leadingAnchor, constant: 20),
            totalLabel.trailingAnchor.constraint(equalTo: totalContainerView.trailingAnchor, constant: -20),

            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: totalContainerView.topAnchor),

            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    @objc private func cartUpdated() {
        tableView.reloadData()
        updateTotal()
    }

    private func updateTotal() {
        let total = CartManager.shared.totalPrice
        totalLabel.text = String(format: "Toplam: $%.2f  ·  %d ürün", total, CartManager.shared.itemCount)
        let isEmpty = CartManager.shared.itemCount == 0
        emptyStateLabel.isHidden = !isEmpty
        tableView.isHidden = isEmpty
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

extension CartViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CartCell.identifier, for: indexPath) as! CartCell
        cell.configure(with: items[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            CartManager.shared.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)
        }
    }

    func tableView(_ tableView: UITableView, titleForDeleteConfirmationButtonTitle forRowAt: IndexPath) -> String? {
        return "Sil"
    }
}
