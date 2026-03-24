import 'package:equatable/equatable.dart';

class InstagramPage extends Equatable {
  final String id;
  final String name;
  final String? accessToken;
  final bool isConnected;
  final String? picture;


  const InstagramPage({
    required this.id,
    required this.name,
    this.accessToken,
    this.isConnected = false,
    this.picture,

  });

  @override
  List<Object?> get props => [id, name, accessToken, isConnected, picture];
}
