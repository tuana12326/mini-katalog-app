import Foundation

class ProductService {
    static let shared = ProductService()
    private init() {}

    private let baseURL = "https://dummyjson.com/products"

    func fetchProducts(completion: @escaping (Result<[Product], Error>) -> Void) {
        guard let url = URL(string: baseURL) else { return }

        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            guard let data = data else { return }

            do {
                let decoded = try JSONDecoder().decode(ProductsResponse.self, from: data)
                DispatchQueue.main.async { completion(.success(decoded.products)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }.resume()
    }

    func searchProducts(query: String, completion: @escaping (Result<[Product], Error>) -> Void) {
        let urlString = "\(baseURL)/search?q=\(query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query)"
        guard let url = URL(string: urlString) else { return }

        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            guard let data = data else { return }
            do {
                let decoded = try JSONDecoder().decode(ProductsResponse.self, from: data)
                DispatchQueue.main.async { completion(.success(decoded.products)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }.resume()
    }
}

private struct ProductsResponse: Codable {
    let products: [Product]
}
