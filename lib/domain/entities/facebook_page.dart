import 'package:equatable/equatable.dart';

class FacebookPage extends Equatable {
  final String id;
  final String name;
  final String? accessToken;
  final bool isSelected;
  final String? picture;

  const FacebookPage({
    required this.id,
    required this.name,
    this.accessToken,
    this.isSelected = false,
    this.picture,
  });

  @override
  List<Object?> get props => [id, name, accessToken, isSelected, picture];
}
