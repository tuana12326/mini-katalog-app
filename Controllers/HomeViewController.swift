import UIKit

class HomeViewController: UIViewController {

    private var products: [Product] = []
    private var filteredProducts: [Product] = []
    private var isSearching = false

    private let searchController = UISearchController(searchResultsController: nil)

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        let spacing: CGFloat = 12
        let columns: CGFloat = 2
        let totalSpacing = spacing * (columns + 1)
        let itemWidth = (UIScreen.main.bounds.width - totalSpacing) / columns
        layout.itemSize = CGSize(width: itemWidth, height: 220)
        layout.minimumLineSpacing = spacing
        layout.minimumInteritemSpacing = spacing
        layout.sectionInset = UIEdgeInsets(top: spacing, left: spacing, bottom: spacing, right: spacing)

        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .systemGroupedBackground
        cv.translatesAutoresizingMaskIntoConstraints = false
        cv.register(ProductCell.self, forCellWithReuseIdentifier: ProductCell.identifier)
        cv.delegate = self
        cv.dataSource = self
        return cv
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let ai = UIActivityIndicatorView(style: .large)
        ai.translatesAutoresizingMaskIntoConstraints = false
        ai.hidesWhenStopped = true
        return ai
    }()

    private var cartBarButton: UIBarButtonItem!

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Mini Katalog"
        view.backgroundColor = .systemGroupedBackground
        setupNavigationBar()
        setupSearchController()
        setupCollectionView()
        fetchProducts()

        NotificationCenter.default.addObserver(self, selector: #selector(updateCartBadge), name: .cartUpdated, object: nil)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateCartBadge()
    }

    private func setupNavigationBar() {
        navigationController?.navigationBar.prefersLargeTitles = true
        let cartButton = UIButton(type: .system)
        cartButton.setImage(UIImage(systemName: "cart"), for: .normal)
        cartButton.addTarget(self, action: #selector(openCart), for: .touchUpInside)
        cartBarButton = UIBarButtonItem(customView: cartButton)
        navigationItem.rightBarButtonItem = cartBarButton
    }

    private func setupSearchController() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Ürün ara..."
        navigationItem.searchController = searchController
        definesPresentationContext = true
    }

    private func setupCollectionView() {
        view.addSubview(collectionView)
        view.addSubview(activityIndicator)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func fetchProducts() {
        activityIndicator.startAnimating()
        ProductService.shared.fetchProducts { [weak self] result in
            self?.activityIndicator.stopAnimating()
            switch result {
            case .success(let products):
                self?.products = products
                self?.collectionView.reloadData()
            case .failure(let error):
                self?.showError(error.localizedDescription)
            }
        }
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Hata", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Tamam", style: .default))
        present(alert, animated: true)
    }

    @objc private func openCart() {
        let cartVC = CartViewController()
        navigationController?.pushViewController(cartVC, animated: true)
    }

    @objc func updateCartBadge() {
        let count = CartManager.shared.itemCount
        if count > 0 {
            let btn = UIButton(type: .system)
            btn.setImage(UIImage(systemName: "cart.fill"), for: .normal)
            btn.addTarget(self, action: #selector(openCart), for: .touchUpInside)
            let label = UILabel()
            label.text = "\(count)"
            label.font = .systemFont(ofSize: 10, weight: .bold)
            label.textColor = .white
            label.backgroundColor = .systemRed
            label.textAlignment = .center
            label.layer.cornerRadius = 8
            label.clipsToBounds = true
            label.translatesAutoresizingMaskIntoConstraints = false
            label.widthAnchor.constraint(greaterThanOrEqualToConstant: 16).isActive = true
            label.heightAnchor.constraint(equalToConstant: 16).isActive = true
            let container = UIView()
            container.addSubview(btn)
            container.addSubview(label)
            btn.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                btn.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                btn.topAnchor.constraint(equalTo: container.topAnchor),
                btn.bottomAnchor.constraint(equalTo: container.bottomAnchor),
                btn.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                label.topAnchor.constraint(equalTo: container.topAnchor),
                label.trailingAnchor.constraint(equalTo: container.trailingAnchor)
            ])
            container.frame = CGRect(x: 0, y: 0, width: 36, height: 28)
            cartBarButton = UIBarButtonItem(customView: container)
        } else {
            let btn = UIButton(type: .system)
            btn.setImage(UIImage(systemName: "cart"), for: .normal)
            btn.addTarget(self, action: #selector(openCart), for: .touchUpInside)
            cartBarButton = UIBarButtonItem(customView: btn)
        }
        navigationItem.rightBarButtonItem = cartBarButton
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

extension HomeViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return isSearching ? filteredProducts.count : products.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ProductCell.identifier, for: indexPath) as! ProductCell
        let product = isSearching ? filteredProducts[indexPath.item] : products[indexPath.item]
        cell.configure(with: product)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let product = isSearching ? filteredProducts[indexPath.item] : products[indexPath.item]
        let detailVC = ProductDetailViewController(product: product)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

extension HomeViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        guard let query = searchController.searchBar.text, !query.isEmpty else {
            isSearching = false
            collectionView.reloadData()
            return
        }
        isSearching = true
        filteredProducts = products.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.category.localizedCaseInsensitiveContains(query)
        }
        collectionView.reloadData()
    }
}
