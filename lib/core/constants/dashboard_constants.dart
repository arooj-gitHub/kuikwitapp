import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_strings.dart';

class DashboardConstants {
  // Time Frame Values
  static const String timeFrameToday = 'today';
  static const String timeFrameYesterday = 'yesterday';
  static const String timeFrameWeek = 'week';
  static const String timeFrameMonth = 'month';
  
  // Default Time Frames
  static const String defaultTotalChatsTimeFrame = 'today';
  static const String defaultSalesTimeFrame = 'today';
  static const String defaultActiveChatsTimeFrame = 'today';
  static const String defaultClosedChatsTimeFrame = 'today';
  static const String defaultChatVolumeTimeFrame = 'week';
  
  // Metric Types
  static const String metricTypeTotal = 'total';
  static const String metricTypeSales = 'sales';
  static const String metricTypeActive = 'active';
  static const String metricTypeClosed = 'closed';
  
  // Trend Data (Placeholder - should be replaced with actual API data)
  static Map<String, Map<String, dynamic>> getTrendData() {
    return {
      AppStrings.totalChats: {
        'icon': Icons.arrow_upward,
        'color': AppColors.primaryGreen,
        'text': '12%',
      },
      AppStrings.salesCount: {
        'icon': Icons.arrow_upward,
        'color': AppColors.primaryGreen,
        'text': '4.5%',
      },
      AppStrings.activeChats: {
        'icon': Icons.arrow_forward,
        'color': AppColors.darkGrayColor,
        'text': AppStrings.stable,
      },
      AppStrings.closedChats: {
        'icon': Icons.arrow_upward,
        'color': AppColors.primaryGreen,
        'text': '8%',
      },
    };
  }
  
  // Default Trend (when no specific trend is found)
  static Map<String, dynamic> getDefaultTrend() {
    return {
      'icon': Icons.arrow_forward,
      'color': AppColors.darkGrayColor,
      'text': AppStrings.stable,
    };
  }
  
  // Platform Icons
  static Map<String, IconData> getPlatformIcons() {
    return {
      'facebook': Icons.facebook,
      'whatsapp': Icons.chat_bubble,
      'instagram': Icons.camera_alt,
    };
  }
  
  // Platform Colors
  static Map<String, Color> getPlatformColors() {
    return {
      'facebook': AppColors.facebookBlue,
      'whatsapp': AppColors.whatsappGreen,
      'instagram': AppColors.instagramPink,
    };
  }
  
  // Platform Labels
  static Map<String, String> getPlatformLabels() {
    return {
      'facebook': AppStrings.fb,
      'whatsapp': AppStrings.wa,
      'instagram': AppStrings.ig,
    };
  }
  
  // Chart Configuration
  static const double chartHeight = 200.0;
  static const double chartDotRadius = 4.0;
  static const double chartLineWidth = 2.0;
  static const double chartAreaOpacity = 0.1;
  
  // Spacing Constants
  static const double spacingSmall = 2.0;
  static const double spacingMedium = 8.0;
  static const double spacingLarge = 8.0;
  static const double spacingXLarge = 12.0;
  static const double spacingXXLarge = 12.0;
  static const double spacingXXXLarge = 20.0;
  
  // Border Radius
  static const double borderRadiusSmall = 6.0;
  static const double borderRadiusMedium = 8.0;
  static const double borderRadiusLarge = 12.0;
  static const double borderRadiusXLarge = 16.0;
  
  // Border Width
  static const double borderWidth = 1.0;
  
  // Avatar Size
  static const double avatarRadius = 20.0;
  
  // Font Sizes
  static const double fontSizeSmall = 10.0;
  static const double fontSizeMedium = 13.0;
  static const double fontSizeLarge = 18.0;
  static const double fontSizeXLarge = 24.0;
  static const double fontSizeXXLarge = 28.0;
  
  // Font Weights
  static const FontWeight fontWeightNormal = FontWeight.w400;
  static const FontWeight fontWeightMedium = FontWeight.w500;
  static const FontWeight fontWeightSemiBold = FontWeight.w600;
  static const FontWeight fontWeightBold = FontWeight.bold;
  
  // Default Platform Percentages (when no data)
  static const int defaultFacebookPercent = 25;
  static const int defaultWhatsappPercent = 65;
  static const int defaultInstagramPercent = 10;
  
  // Weekday Labels
  static const List<String> weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  
  // Week Labels
  static const List<String> weekLabels = ['W1', 'W2', 'W3', 'W4'];
  
  // Dropdown Items
  static const List<Map<String, String>> timeFrameDropdownItems = [
    {'value': 'today', 'label': 'Today'},
    {'value': 'yesterday', 'label': 'Yesterday'},
    {'value': 'week', 'label': 'Last Week'},
  ];
}

