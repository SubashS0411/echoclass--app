/// A single identifiable component of a scanned object.
class ObjectPart {
  const ObjectPart({
    required this.name,
    required this.description,
  });

  final String name;
  final String description;

  factory ObjectPart.fromJson(Object? raw) {
    if (raw is! Map<Object?, Object?>) {
      throw const FormatException('Expected object entry for part.');
    }
    final name = raw['name'];
    final description = raw['description'];
    if (name is! String || name.trim().isEmpty) {
      throw const FormatException('Part name must be a non-empty string.');
    }
    if (description is! String || description.trim().isEmpty) {
      throw const FormatException(
        'Part description must be a non-empty string.',
      );
    }
    return ObjectPart(
      name: name.trim(),
      description: description.trim(),
    );
  }
}
