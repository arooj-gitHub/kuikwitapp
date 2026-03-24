  import '../../domain/entities/instagram_page.dart';

  class InstagramPageModel extends InstagramPage {
    const InstagramPageModel({
      required super.id,
      required super.name,
      super.accessToken,
      super.isConnected,
      super.picture,
    });

    factory InstagramPageModel.fromJson(Map<String, dynamic> json) {
      // Handle picture field - can be a String URL or a nested Map structure
      String? pictureUrl;
      final pictureData = json['picture'];
      if (pictureData is String) {
        pictureUrl = pictureData;
      } else if (pictureData is Map) {
        pictureUrl = pictureData['data']?['url']?.toString();
      }

      return InstagramPageModel(
        id: json['id']?.toString() ?? json['accountId']?.toString() ?? '',
        name: json['name']?.toString() ?? json['username']?.toString() ?? '',
        accessToken: json['access_token']?.toString() ?? json['accesstoken']?.toString(),
        isConnected: json['is_connected'] == true || json['is_connected'] == 1 || json['isSelected'] == true || json['isSelected'] == 1,
        picture: pictureUrl,
      );
    }

    Map<String, dynamic> toJson() {
      return {
        'id': id,
        'name': name,
        'access_token': accessToken,
        'is_connected': isConnected,
        'picture': picture,
      };
    }

    factory InstagramPageModel.fromInstagramGraphApi(Map<String, dynamic> json) {
      // Handle picture field - can be a String URL or a nested Map structure
      String? pictureUrl;
      final pictureData = json['profile_picture_url'];
      if (pictureData is String) {
        pictureUrl = pictureData;
      } else if (pictureData is Map) {
        pictureUrl = pictureData['data']?['url']?.toString();
      }

      return InstagramPageModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? json['username']?.toString() ?? '',
        accessToken: json['access_token']?.toString(),
        isConnected: false, // Will be set based on local storage
      );
    }
  }
