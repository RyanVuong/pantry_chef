class Ingredient {
  final String id;
  final String name;
  final String category;
  final DateTime addedAt;

  const Ingredient({
    required this.id,
    required this.name,
    required this.category,
    required this.addedAt,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        addedAt: DateTime.parse(json['addedAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'addedAt': addedAt.toIso8601String(),
      };

  Ingredient copyWith({
    String? id,
    String? name,
    String? category,
    DateTime? addedAt,
  }) {
    return Ingredient(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Ingredient &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
