import SwiftUI

struct RecipeListView: View {
    @StateObject private var viewModel = RecipeViewModel()
    @State private var showingAddRecipe = false
    @State private var showingFilters = false
    
    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.filteredRecipes) { recipe in
                    NavigationLink(destination: RecipeDetailView(recipe: recipe).environmentObject(viewModel)) {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(recipe.title)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                Spacer()
                                if recipe.isFavorite {
                                    Image(systemName: "star.fill")
                                        .foregroundColor(.yellow)
                                }
                            }
                            
                            Text("Категория: \(recipe.category.rawValue)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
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
                            
                            if !recipe.tags.isEmpty {
                                HStack {
                                    ForEach(recipe.tags.prefix(2), id: \.self) { tag in
                                        Text("#\(tag)")
                                            .font(.caption2)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.green.opacity(0.1))
                                            .cornerRadius(4)
                                    }
                                    if recipe.tags.count > 2 {
                                        Text("...")
                                            .font(.caption2)
                                    }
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
                leading: Button(action: {
                    showingFilters = true
                }) {
                    Image(systemName: "line.horizontal.3.decrease.circle")
                },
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
            .sheet(isPresented: $showingFilters) {
                FilterView(viewModel: viewModel)
            }
        }
    }
}

struct RecipeListView_Previews: PreviewProvider {
    static var previews: some View {
        RecipeListView()
    }
}
