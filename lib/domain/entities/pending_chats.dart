abstract class PendingChats {
  final int facebook;
  final int whatsapp;
  final int instagram;
  final bool success;
  final String? error;

  const PendingChats({
    required this.facebook,
    required this.whatsapp,
    required this.instagram,
    required this.success,
    this.error,
  });
}

