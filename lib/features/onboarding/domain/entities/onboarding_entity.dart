import 'package:equatable/equatable.dart';

class OnboardingEntity extends Equatable {
  final String imagePath;
  final String label;
  final String description;

  const OnboardingEntity({
    required this.imagePath,
    required this.label,
    required this.description,
  });

  @override
  List<Object?> get props => [imagePath, label, description];
}
