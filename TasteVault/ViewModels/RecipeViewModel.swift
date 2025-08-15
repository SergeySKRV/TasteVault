import Foundation
import Combine

class RecipeViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    
    init() {
        loadSampleRecipes()
    }
    
    func addRecipe(_ recipe: Recipe) {
        recipes.append(recipe)
        saveRecipes()
    }
    
    func updateRecipe(_ updatedRecipe: Recipe, at index: Int) {
        if index < recipes.count {
            recipes[index] = updatedRecipe
            saveRecipes()
        }
    }
    
    func deleteRecipe(at indexSet: IndexSet) {
        recipes.remove(atOffsets: indexSet)
        saveRecipes()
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
                    imageUrl: "https://example.com/pasta.jpg"
                ),
                Recipe(
                    title: "Омлет",
                    ingredients: ["Яйца", "Молоко", "Соль", "Перец", "Масло"],
                    steps: ["Разбиваем яйца", "Добавляем молоко", "Жарим на сковороде", "Подаем"],
                    prepTime: 10,
                    imageUrl: "https://example.com/omelette.jpg"
                )
            ]
        }
    }
}
