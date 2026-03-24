import '../../domain/entities/facebook_page.dart';

class FacebookPageModel extends FacebookPage {
  const FacebookPageModel({
    required super.id,
    required super.name,
    super.accessToken,
    super.isSelected,
    super.picture,
  });

  FacebookPageModel copyWith({
    String? id,
    String? name,
    String? accessToken,
    bool? isSelected,
    String? picture,
  }) {
    return FacebookPageModel(
      id: id ?? this.id,
      name: name ?? this.name,
      accessToken: accessToken ?? this.accessToken,
      isSelected: isSelected ?? this.isSelected,
      picture: picture ?? this.picture,
    );
  }

  factory FacebookPageModel.fromJson(Map<String, dynamic> json) {
    // Handle picture field - can be a String URL or a nested Map structure
    String? pictureUrl;
    final pictureData = json['picture'];
    if (pictureData is String) {
      pictureUrl = pictureData;
    } else if (pictureData is Map) {
      pictureUrl = pictureData['data']?['url']?.toString();
    }
    
    return FacebookPageModel(
      id: json['id']?.toString() ?? json['pageId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      accessToken: json['access_token']?.toString() ?? json['accesstoken']?.toString(),
      isSelected: json['isSelected'] == true || json['isSelected'] == 1,
      picture: pictureUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'access_token': accessToken,
      'isSelected': isSelected,
      'picture': picture,
    };
  }

  factory FacebookPageModel.fromFacebookGraphApi(Map<String, dynamic> json) {
    // Handle picture field - can be a String URL or a nested Map structure
    String? pictureUrl;
    final pictureData = json['picture'];
    if (pictureData is String) {
      pictureUrl = pictureData;
    } else if (pictureData is Map) {
      pictureUrl = pictureData['data']?['url']?.toString();
    }
    
    return FacebookPageModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      accessToken: json['access_token']?.toString(),
      picture: pictureUrl,
      isSelected: false, // Will be set based on local storage
    );
  }
}
