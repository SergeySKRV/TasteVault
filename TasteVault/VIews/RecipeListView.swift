import SwiftUI

struct RecipeListView: View {
    @StateObject private var viewModel = RecipeViewModel()
    @State private var showingAddRecipe = false
    
    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.recipes) { recipe in
                    NavigationLink(destination: RecipeDetailView(recipe: recipe).environmentObject(viewModel)) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(recipe.title)
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            Text("Время приготовления: \(recipe.prepTime) мин")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            HStack {
                                ForEach(recipe.ingredients.prefix(3), id: \.self) { ingredient in
                                    Text(ingredient)
                                        .font(.caption)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.blue.opacity(0.1))
                                        .cornerRadius(4)
                                }
                                if recipe.ingredients.count > 3 {
                                    Text("...")
                                        .font(.caption)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .onDelete(perform: viewModel.deleteRecipe)
            }
            .navigationTitle("Мои рецепты")
            .navigationBarItems(
                trailing: Button(action: {
                    showingAddRecipe = true
                }) {
                    Image(systemName: "plus")
                }
            )
            .sheet(isPresented: $showingAddRecipe) {
                AddRecipeView(
                    onSave: { recipe in
                        viewModel.addRecipe(recipe)
                    }
                )
            }
        }
    }
}

struct RecipeListView_Previews: PreviewProvider {
    static var previews: some View {
        RecipeListView()
    }
}

