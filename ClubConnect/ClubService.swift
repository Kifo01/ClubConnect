import Foundation

struct ClubDTO: Codable {
    let name: String
    let category: String
    let iconName: String
}

enum ClubService {
    static let sourceURL = "https://raw.githubusercontent.com/Kifo01/ClubConnect/main/ClubConnect/clubs.json"

    static func bundledClubs() throws -> [ClubDTO] {
        guard let url = Bundle.main.url(forResource: "clubs", withExtension: "json") else {
            throw URLError(.fileDoesNotExist)
        }
        return try JSONDecoder().decode([ClubDTO].self, from: Data(contentsOf: url))
    }

    static func fetchClubs(completion: @escaping (Result<[ClubDTO], Error>) -> Void) {
        guard let url = URL(string: sourceURL) else {
            completion(.failure(URLError(.badURL)))
            return
        }
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Club fetch failed: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode), let data = data else {
                print("Club fetch returned an unsuccessful HTTP response")
                completion(.failure(URLError(.badServerResponse)))
                return
            }
            do {
                let clubs = try JSONDecoder().decode([ClubDTO].self, from: data)
                completion(.success(clubs))
            } catch {
                print("Club JSON could not be decoded: \(error.localizedDescription)")
                completion(.failure(error))
            }
        }
        task.resume()
    }
}
