import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe
    @State private var showingEditSheet = false
    @EnvironmentObject var viewModel: RecipeViewModel
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(recipe.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    HStack {
                        Image(systemName: "clock")
                        Text("\(recipe.prepTime) мин")
                        
                        Spacer()
                        
                        Image(systemName: "person")
                        Text("1 порция")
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
    }
}

struct RecipeDetailView_Previews: PreviewProvider {
    static var previews: some View {
        RecipeDetailView(recipe: Recipe(
            title: "Паста Карбонара",
            ingredients: ["Макароны", "Яйца", "Бекон", "Сыр пармезан", "Чеснок"],
            steps: ["Варим макароны", "Обжариваем бекон", "Смешиваем яйца и сыр", "Смешиваем все вместе"],
            prepTime: 25
        ))
    }
}
