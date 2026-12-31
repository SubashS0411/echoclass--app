/// Subject categories shown on Home and Notebook filter chips.
enum ScanCategory {
  machines('Machines'),
  electronics('Electronics'),
  plants('Plants'),
  science('Science');

  const ScanCategory(this.label);
  final String label;
}
