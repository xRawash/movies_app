import 'package:equatable/equatable.dart';

class SubtitleEntity extends Equatable {
  final String name;
  final String releaseName;
  final String language;
  final String downloadUrl;
  final String format;
  final bool hearingImpaired;

  const SubtitleEntity({
    required this.name,
    required this.releaseName,
    required this.language,
    required this.downloadUrl,
    required this.format,
    required this.hearingImpaired,
  });

  String get displayLabel =>
      releaseName.isNotEmpty ? releaseName : name;

  @override
  List<Object?> get props => [
        name,
        releaseName,
        language,
        downloadUrl,
        format,
        hearingImpaired,
      ];
}
