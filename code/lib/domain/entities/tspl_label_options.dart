import 'package:kiotpro_pos/domain/entities/printer_config.dart';

/// User-editable options for printing a label on a TSPL printer
/// (e.g. Xprinter XP-420B). Captured by the editable preview screen and
/// passed to the repository / [TsplReceiptBuilder].
class TsplLabelOptions {
  const TsplLabelOptions({
    this.widthInch = 4,
    this.heightInch = 6,
    this.direction = LabelDirection.normal,
    this.density = 2,
    this.cropTight = false,
  });

  /// Label width in inches.
  final double widthInch;

  /// Label height in inches.
  final double heightInch;

  /// Print orientation / mirror.
  final LabelDirection direction;

  /// TSPL print darkness (`DENSITY`), 0 (lightest) – 15 (darkest).
  final int density;

  /// When `true`, the printed area is trimmed to the content height instead
  /// of filling the full label height.
  final bool cropTight;

  double get aspectRatio => heightInch <= 0 ? 1 : widthInch / heightInch;

  double get widthMm => widthInch * 25.4;

  double get heightMm => heightInch * 25.4;

  TsplLabelOptions copyWith({
    double? widthInch,
    double? heightInch,
    LabelDirection? direction,
    int? density,
    bool? cropTight,
  }) {
    return TsplLabelOptions(
      widthInch: widthInch ?? this.widthInch,
      heightInch: heightInch ?? this.heightInch,
      direction: direction ?? this.direction,
      density: density ?? this.density,
      cropTight: cropTight ?? this.cropTight,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TsplLabelOptions &&
      other.widthInch == widthInch &&
      other.heightInch == heightInch &&
      other.direction == direction &&
      other.density == density &&
      other.cropTight == cropTight;

  @override
  int get hashCode =>
      Object.hash(widthInch, heightInch, direction, density, cropTight);
}

/// Common label media presets shown as quick-select chips in the preview.
class LabelPaperPreset {
  const LabelPaperPreset(this.label, this.widthInch, this.heightInch);

  final String label;
  final double widthInch;
  final double heightInch;

  static const List<LabelPaperPreset> presets = [
    LabelPaperPreset('A5', 148 / 25.4, 210 / 25.4),
    LabelPaperPreset('A6', 105 / 25.4, 148 / 25.4),
    LabelPaperPreset('A7', 74 / 25.4, 105 / 25.4),
  ];
}
