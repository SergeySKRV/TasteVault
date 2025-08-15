import Foundation
import Combine

class RecipeViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    @Published var filteredRecipes: [Recipe] = []
    @Published var searchQuery = ""
    @Published var selectedCategory: RecipeCategory? = nil
    @Published var selectedTags: [String] = []
    
    init() {
        loadSampleRecipes()
        filterRecipes()
    }
    
    func addRecipe(_ recipe: Recipe) {
        recipes.append(recipe)
        saveRecipes()
        filterRecipes()
    }
    
    func updateRecipe(_ updatedRecipe: Recipe, at index: Int) {
        if index < recipes.count {
            recipes[index] = updatedRecipe
            saveRecipes()
            filterRecipes()
        }
    }
    
    func deleteRecipe(at indexSet: IndexSet) {
        recipes.remove(atOffsets: indexSet)
        saveRecipes()
        filterRecipes()
    }
    
    func toggleFavorite(for recipeId: UUID) {
        if let index = recipes.firstIndex(where: { $0.id == recipeId }) {
            recipes[index].isFavorite.toggle()
            saveRecipes()
            filterRecipes()
        }
    }
    
    func addTag(to recipeId: UUID, tag: String) {
        if let index = recipes.firstIndex(where: { $0.id == recipeId }) {
            if !recipes[index].tags.contains(tag) {
                recipes[index].tags.append(tag)
                saveRecipes()
                filterRecipes()
            }
        }
    }
    
    func removeTag(from recipeId: UUID, tag: String) {
        if let index = recipes.firstIndex(where: { $0.id == recipeId }) {
            recipes[index].tags.removeAll { $0 == tag }
            saveRecipes()
            filterRecipes()
        }
    }
    
    func filterRecipes() {
        var result = recipes
        
        if !searchQuery.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchQuery) ||
                $0.ingredients.contains { $0.localizedCaseInsensitiveContains(searchQuery) }
            }
        }
        
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }
        
        if !selectedTags.isEmpty {
            result = result.filter { recipe in
                selectedTags.allSatisfy { tag in
                    recipe.tags.contains(tag)
                }
            }
        }
        
        filteredRecipes = result
    }
    
    func clearFilters() {
        searchQuery = ""
        selectedCategory = nil
        selectedTags = []
        filterRecipes()
    }
    
    func getUniqueTags() -> [String] {
        var allTags: Set<String> = []
        for recipe in recipes {
            allTags.formUnion(recipe.tags)
        }
        return Array(allTags).sorted()
    }
    
    func createShoppingList(from recipe: Recipe) -> [String] {
        return recipe.ingredients
    }
    
    private func saveRecipes() {
        if let encoded = try? JSONEncoder().encode(recipes) {
            UserDefaults.standard.set(encoded, forKey: "SavedRecipes")
        }
    }
    
    private func loadSampleRecipes() {
        if let data = UserDefaults.standard.data(forKey: "SavedRecipes"),
           let decoded = try? JSONDecoder().decode([Recipe].self, from: data) {
            recipes = decoded
        } else {
            recipes = [
                Recipe(
                    title: "Паста Карбонара",
                    ingredients: ["Макароны", "Яйца", "Бекон", "Сыр пармезан", "Чеснок"],
                    steps: ["Варим макароны", "Обжариваем бекон", "Смешиваем яйца и сыр", "Смешиваем все вместе"],
                    prepTime: 25,
                    imageUrl: "https://example.com/pasta.jpg",
                    category: .dinner
                ),
                Recipe(
                    title: "Омлет",
                    ingredients: ["Яйца", "Молоко", "Соль", "Перец", "Масло"],
                    steps: ["Разбиваем яйца", "Добавляем молоко", "Жарим на сковороде", "Подаем"],
                    prepTime: 10,
                    imageUrl: "https://example.com/omelette.jpg",
                    category: .breakfast
                ),
                Recipe(
                    title: "Салат Цезарь",
                    ingredients: ["Листья салата", "Курица", "Пармезан", "Соус цезарь", "Хлеб"],
                    steps: ["Подготовить ингредиенты", "Приготовить соус", "Смешать все компоненты", "Подать"],
                    prepTime: 15,
                    category: .salad
                )
            ]
        }
    }
}
