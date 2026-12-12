/// Marks a model whose `copyWith` comes from `tool/generate_models.dart`.
const GenerateCopyWith generateCopyWith = GenerateCopyWith();

class GenerateCopyWith {
  const GenerateCopyWith();
}

/// A nullable field `copyWith` can reset to null through a `clear<Field>`
/// flag; [flag] renames it, and fields naming the same flag clear together.
class Clearable {
  const Clearable([this.flag]);

  final String? flag;
}
