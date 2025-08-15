import Foundation

struct Recipe: Identifiable, Codable {
    let id: UUID
    var title: String
    var ingredients: [String]
    var steps: [String]
    var prepTime: Int
    var imageUrl: String?
    
    init(title: String, ingredients: [String], steps: [String], prepTime: Int, imageUrl: String? = nil) {
        self.id = UUID()
        self.title = title
        self.ingredients = ingredients
        self.steps = steps
        self.prepTime = prepTime
        self.imageUrl = imageUrl
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        ingredients = try container.decode([String].self, forKey: .ingredients)
        steps = try container.decode([String].self, forKey: .steps)
        prepTime = try container.decode(Int.self, forKey: .prepTime)
        imageUrl = try container.decodeIfPresent(String.self, forKey: .imageUrl)
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case ingredients
        case steps
        case prepTime
        case imageUrl
    }
}
