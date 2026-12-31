/// Subject categories shown on Home and Notebook filter chips.
enum ScanCategory {
  machines('Machines'),
  electronics('Electronics'),
  plants('Plants'),
  science('Science');

  const ScanCategory(this.label);
  final String label;

  /// Parses an exact stored category label, falling back to [ScanCategory.science].
  static ScanCategory fromLabel(String? raw) {
    final normalized = raw?.trim().toLowerCase() ?? '';
    return switch (normalized) {
      'machines' || 'machine' || 'mechanical' || 'tools' || 'tool' =>
        ScanCategory.machines,
      'electronics' ||
      'electronic' ||
      'electrical' ||
      'circuits' ||
      'circuit' ||
      'robotics' =>
        ScanCategory.electronics,
      'plants' || 'plant' || 'botany' || 'biology' => ScanCategory.plants,
      _ => ScanCategory.science,
    };
  }
}
