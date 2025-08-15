import SwiftUI

struct FilterView: View {
    @ObservedObject var viewModel: RecipeViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Фильтры")) {
                    TextField("Поиск", text: $viewModel.searchQuery)
                        .onSubmit {
                            viewModel.filterRecipes()
                        }
                        .onChange(of: viewModel.searchQuery) {
                            viewModel.filterRecipes()
                        }
                    
                    Picker("Категория", selection: $viewModel.selectedCategory) {
                        Text("Все").tag(RecipeCategory?.none)
                        ForEach(RecipeCategory.allCases, id: \.self) { category in
                            Text(category.rawValue).tag(Optional(category))
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    .onChange(of: viewModel.selectedCategory) {
                        viewModel.filterRecipes()
                    }
                }
                
                Section(header: Text("Теги")) {
                    ForEach(viewModel.getUniqueTags(), id: \.self) { tag in
                        HStack {
                            Text(tag)
                            Spacer()
                            Button(viewModel.selectedTags.contains(tag) ? "Убрать" : "Добавить") {
                                if viewModel.selectedTags.contains(tag) {
                                    viewModel.selectedTags.removeAll { $0 == tag }
                                } else {
                                    viewModel.selectedTags.append(tag)
                                }
                                viewModel.filterRecipes()
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
                
                Section {
                    Button("Очистить фильтры") {
                        viewModel.clearFilters()
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Фильтры")
            .navigationBarItems(
                trailing: Button("Готово") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }
}
