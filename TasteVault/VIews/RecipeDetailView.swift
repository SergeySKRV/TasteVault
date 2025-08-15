import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe
    @State private var showingEditSheet = false
    @State private var showingShoppingList = false
    @EnvironmentObject var viewModel: RecipeViewModel
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(recipe.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        Spacer()
                        Button(action: {
                            viewModel.toggleFavorite(for: recipe.id)
                        }) {
                            Image(systemName: recipe.isFavorite ? "star.fill" : "star")
                                .foregroundColor(recipe.isFavorite ? .yellow : .gray)
                        }
                    }
                    
                    HStack {
                        Image(systemName: "clock")
                        Text("\(recipe.prepTime) мин")
                        
                        Spacer()
                        
                        Image(systemName: "person")
                        Text("1 порция")
                        
                        Spacer()
                        
                        Text(recipe.category.rawValue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(4)
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                
                // Отображение изображения если оно есть
                if let imageUrl = recipe.imageUrl, !imageUrl.isEmpty {
                    AsyncImage(url: URL(string: imageUrl)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } placeholder: {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .overlay(
                                Image(systemName: "photo")
                                    .foregroundColor(.gray)
                                    .font(.title2)
                            )
                    }
                    .frame(height: 200)
                    .cornerRadius(8)
                }
                
                if !recipe.tags.isEmpty {
                    HStack {
                        Text("Теги:")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Spacer()
                    }
                    .padding(.bottom, 4)
                    
                    LazyHStack(spacing: 8) {
                        ForEach(recipe.tags, id: \.self) { tag in
                            Text("#\(tag)")
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.green.opacity(0.1))
                                .cornerRadius(4)
                        }
                    }
                    .padding(.bottom, 8)
                }
                
                Divider()
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Ингредиенты")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    ForEach(recipe.ingredients, id: \.self) { ingredient in
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text(ingredient)
                                .foregroundColor(.primary)
                        }
                    }
                }
                
                Divider()
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Шаги приготовления")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top) {
                            Text("\(index + 1)")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(width: 24, height: 24)
                                .background(Color.blue)
                                .clipShape(Circle())
                            
                            Text(step)
                                .foregroundColor(.primary)
                        }
                        .padding(.vertical, 2)
                    }
                }
                
                Button("Создать список покупок") {
                    showingShoppingList = true
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
                .padding(.horizontal)
                
                Spacer()
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Редактировать") {
                    showingEditSheet = true
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            AddRecipeView(
                onSave: { _ in },
                onUpdate: { updatedRecipe, index in
                    viewModel.updateRecipe(updatedRecipe, at: index)
                },
                isEditing: true,
                existingRecipe: recipe,
                editIndex: viewModel.recipes.firstIndex(where: { $0.id == recipe.id })
            )
        }
        .sheet(isPresented: $showingShoppingList) {
            ShoppingListView(ingredients: recipe.ingredients, recipeTitle: recipe.title)
        }
    }
}

struct ShoppingListView: View {
    let ingredients: [String]
    let recipeTitle: String
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            VStack {
                List {
                    ForEach(ingredients, id: \.self) { ingredient in
                        HStack {
                            Image(systemName: "checkmark.circle")
                                .foregroundColor(.green)
                            Text(ingredient)
                                .foregroundColor(.primary)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .listStyle(PlainListStyle())
                
                Button("Скопировать в буфер обмена") {
                    copyToClipboard()
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                .padding(.horizontal)
                .padding(.top, 8)
            }
            .navigationTitle("Список покупок: \(recipeTitle)")
            .navigationBarItems(
                trailing: Button("Закрыть") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }
    
    private func copyToClipboard() {
        let clipboardText = ingredients.joined(separator: "\n")
        UIPasteboard.general.string = clipboardText
    }
}

struct RecipeDetailView_Previews: PreviewProvider {
    static var previews: some View {
        RecipeDetailView(recipe: Recipe(
            title: "Паста Карбонара",
            ingredients: ["Макароны", "Яйца", "Бекон", "Сыр пармезан", "Чеснок"],
            steps: ["Варим макароны", "Обжариваем бекон", "Смешиваем яйца и сыр", "Смешиваем все вместе"],
            prepTime: 25,
            category: .dinner
        ))
    }
}
