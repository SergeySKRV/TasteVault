import SwiftUI

struct AddRecipeView: View {
    @Environment(\.presentationMode) var presentationMode
    let onSave: (Recipe) -> Void
    let onUpdate: (Recipe, Int) -> Void
    let isEditing: Bool
    let existingRecipe: Recipe?
    let editIndex: Int?
    
    @State private var title = ""
    @State private var ingredients = ""
    @State private var steps = ""
    @State private var prepTime = ""
    @State private var imageUrl = ""
    @State private var selectedCategory = RecipeCategory.other
    @State private var newTag = ""
    @State private var tags: [String] = []
    
    init(onSave: @escaping (Recipe) -> Void,
         onUpdate: @escaping (Recipe, Int) -> Void = { _, _ in },
         isEditing: Bool = false,
         existingRecipe: Recipe? = nil,
         editIndex: Int? = nil) {
        self.onSave = onSave
        self.onUpdate = onUpdate
        self.isEditing = isEditing
        self.existingRecipe = existingRecipe
        self.editIndex = editIndex
        
        if let recipe = existingRecipe {
            self._title = State(initialValue: recipe.title)
            self._ingredients = State(initialValue: recipe.ingredients.joined(separator: "\n"))
            self._steps = State(initialValue: recipe.steps.joined(separator: "\n"))
            self._prepTime = State(initialValue: "\(recipe.prepTime)")
            self._imageUrl = State(initialValue: recipe.imageUrl ?? "")
            self._selectedCategory = State(initialValue: recipe.category)
            self._tags = State(initialValue: recipe.tags)
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Основная информация")) {
                    TextField("Название рецепта", text: $title)
                    
                    TextField("Время приготовления (мин)", text: $prepTime)
                        .keyboardType(.numberPad)
                    
                    Picker("Категория", selection: $selectedCategory) {
                        ForEach(RecipeCategory.allCases, id: \.self) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    
                    TextField("URL изображения (опционально)", text: $imageUrl)
                        .keyboardType(.URL)
                }
                
                Section(header: Text("Ингредиенты")) {
                    TextEditor(text: $ingredients)
                        .frame(height: 100)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                }
                
                Section(header: Text("Шаги приготовления")) {
                    TextEditor(text: $steps)
                        .frame(height: 150)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                }
                
                Section(header: Text("Теги")) {
                    HStack {
                        TextField("Добавить тег", text: $newTag)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        Button("Добавить") {
                            addTag()
                        }
                        .disabled(newTag.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    
                    if !tags.isEmpty {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(tags, id: \.self) { tag in
                                HStack {
                                    Text(tag)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color.blue.opacity(0.1))
                                        .cornerRadius(12)
                                    Spacer()
                                    Button("✕") {
                                        removeTag(tag)
                                    }
                                    .buttonStyle(.borderless)
                                    .foregroundColor(.red)
                                    .font(.system(size: 14, weight: .bold))
                                }
                                .padding(.horizontal, 4)
                            }
                        }
                        .padding(.top, 4)
                    }
                }
            }
            .navigationTitle(isEditing ? "Редактировать рецепт" : "Новый рецепт")
            .navigationBarItems(
                leading: Button("Отмена") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Сохранить") {
                    saveRecipe()
                }
                .disabled(title.isEmpty || ingredients.isEmpty || steps.isEmpty)
            )
        }
    }
    
    private func addTag() {
        let trimmedTag = newTag.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedTag.isEmpty && !tags.contains(trimmedTag) {
            tags.append(trimmedTag)
            newTag = ""
        }
    }
    
    private func removeTag(_ tag: String) {
        tags.removeAll { $0 == tag }
    }
    
    private func saveRecipe() {
        let ingredientsArray = ingredients.components(separatedBy: "\n").filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        let stepsArray = steps.components(separatedBy: "\n").filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        
        let prepTimeValue = Int(prepTime) ?? 0
        let imageUrlValue = imageUrl.isEmpty ? nil : imageUrl
        
        let newRecipe = Recipe(
            title: title,
            ingredients: ingredientsArray,
            steps: stepsArray,
            prepTime: prepTimeValue,
            imageUrl: imageUrlValue,
            category: selectedCategory
        )
        
        var recipeWithTags = newRecipe
        recipeWithTags.tags = tags
        
        if isEditing, let index = editIndex {
            onUpdate(recipeWithTags, index)
        } else {
            onSave(recipeWithTags)
        }
        presentationMode.wrappedValue.dismiss()
    }
}

struct AddRecipeView_Previews: PreviewProvider {
    static var previews: some View {
        AddRecipeView { _ in }
    }
}
