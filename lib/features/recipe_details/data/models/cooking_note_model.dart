class CookingNoteModel {
  final String id;
  final String recipeId;
  final String content;
  final DateTime updatedAt;

  const CookingNoteModel({
    required this.id,
    required this.recipeId,
    required this.content,
    required this.updatedAt,
  });

  factory CookingNoteModel.fromJson(Map<String, dynamic> json) {
    return CookingNoteModel(
      id: json['id'] as String? ?? '',
      recipeId: json['recipe_id'] as String? ?? '',
      content: json['content'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
