import Foundation

struct Recipe: Identifiable, Codable {
    let id: UUID
    var title: String
    var ingredients: [String]
    var steps: [String]
    var prepTime: Int
    var imageUrl: String?
    var category: RecipeCategory
    var tags: [String] = []
    var isFavorite: Bool = false
    
    init(title: String, ingredients: [String], steps: [String], prepTime: Int, imageUrl: String? = nil, category: RecipeCategory = .other) {
        self.id = UUID()
        self.title = title
        self.ingredients = ingredients
        self.steps = steps
        self.prepTime = prepTime
        self.imageUrl = imageUrl
        self.category = category
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        ingredients = try container.decode([String].self, forKey: .ingredients)
        steps = try container.decode([String].self, forKey: .steps)
        prepTime = try container.decode(Int.self, forKey: .prepTime)
        imageUrl = try container.decodeIfPresent(String.self, forKey: .imageUrl)
        category = try container.decodeIfPresent(RecipeCategory.self, forKey: .category) ?? .other
        tags = try container.decodeIfPresent([String].self, forKey: .tags) ?? []
        isFavorite = try container.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case ingredients
        case steps
        case prepTime
        case imageUrl
        case category
        case tags
        case isFavorite
    }
}

enum RecipeCategory: String, CaseIterable, Codable {
    case breakfast = "Завтрак"
    case lunch = "Обед"
    case dinner = "Ужин"
    case dessert = "Десерт"
    case snack = "Перекус"
    case soup = "Суп"
    case salad = "Салат"
    case vegan = "Веган"
    case vegetarian = "Вегетарианский"
    case other = "Другое"
}
