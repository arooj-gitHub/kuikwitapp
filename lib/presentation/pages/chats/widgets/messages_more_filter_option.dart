import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/utils/helper_functions.dart';
import '../../../providers/canned_responses_provider.dart';

class FilterMessageByMoreOptions extends StatefulWidget {
  final Function(String)? onCannedResponseSelected;
  final Function(bool)? onPrivateToggleChanged;
  final Function(String, dynamic)? onMediaSelected; // type, file

  const FilterMessageByMoreOptions({
    super.key,
    this.onCannedResponseSelected,
    this.onPrivateToggleChanged,
    this.onMediaSelected,
  });

  @override
  State<FilterMessageByMoreOptions> createState() => _FilterMessageByMoreOptionsState();
}

class _FilterMessageByMoreOptionsState extends State<FilterMessageByMoreOptions> {
  bool _isPrivate = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'More',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF272525),
              ),
            ),
          ),
          const Divider(height: 1),
          // Media option
          _buildOptionTile(
            icon: Icons.attach_file, // Paperclip icon
            title: 'Media',
            subtitle: 'Share photos and videos',
            onTap: () => _showMediaPicker(context),
          ),
          const Divider(height: 1),
          // Canned Response option
          _buildOptionTile(
            icon: Icons.message_outlined,
            title: 'Canned Response',
            subtitle: 'Add a text shortcut to quickly insert this reply',
            onTap: () => _showCannedResponsesDialog(context),
          ),
          const Divider(height: 1),
          // Private option
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                    Icon(
                      Icons.lock_outline,
                      size: 24,
                      color: Color(0xFF272525),
                    ),
                    SizedBox(width: 16),
                    Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Private',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF272525),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Only agents can see your messages',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF838383),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Switch(
                  value: _isPrivate,
                  onChanged: (value) {
                    setState(() {
                      _isPrivate = value;
                    });
                    widget.onPrivateToggleChanged?.call(value);
                  },
                  activeThumbColor: const Color(0xFF4D1277),
                ),
              ],
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(
              icon,
              size: 24,
              color: const Color(0xFF272525),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF272525),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF838383),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMediaPicker(BuildContext context) {
    Navigator.pop(context); // Close the More dialog first

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// drag handle
                Container(
                  width: 40,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                /// title
                const Text(
                  "Upload Content",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 6),
                /// subtitle
                Text(
                  "Select the type of media to upload",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),

                const SizedBox(height: 24),

                /// media buttons row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                   /* _buildCircleMediaOption(
                      context,
                      icon: Icons.audiotrack,
                      label: "Audio",
                      bgColor: const Color(0xFFE3F2FD),
                      iconColor: Colors.blue,
                      onTap: () => _pickMedia(context, 'audio'),
                    ),*/
                    _buildCircleMediaOption(
                      context,
                      icon: Icons.videocam,
                      label: "Video",
                      bgColor: const Color(0xFFFFEBEE),
                      iconColor: Colors.red,
                      onTap: () => _pickMedia(context, 'video'),
                    ),
                    _buildCircleMediaOption(
                      context,
                      icon: Icons.camera_alt,
                      label: "Camera",
                      bgColor: const Color(0xFFE0F2F1),
                      iconColor: Colors.teal,
                      onTap: () => _pickMedia(context, 'camera'),
                    ),
                    _buildCircleMediaOption(
                      context,
                      icon: Icons.photo_library,
                      label: "Gallery",
                      bgColor: const Color(0xFFFFF8E1),
                      iconColor: Colors.orange,
                      onTap: () => _pickMedia(context, 'image'),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                /// cancel button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: Colors.grey.shade100,
                      foregroundColor: Colors.black87,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      "Cancel",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  /// NEW circular media button (replaces ListTile UI)
  Widget _buildCircleMediaOption(
      BuildContext context, {
        required IconData icon,
        required String label,
        required Color bgColor,
        required Color iconColor,
        required VoidCallback onTap,
      }) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }


  Future<void> _pickMedia(BuildContext context, String type) async {
    try {
      final ImagePicker picker = ImagePicker();
      XFile? file;

      if (type == 'image') {
        file = await picker.pickImage(source: ImageSource.gallery);
      } else if (type == 'video') {
        file = await picker.pickVideo(source: ImageSource.gallery);
      } else if (type == 'audio') {
        // For audio files, we can use the file picker or record audio
        // For now, let's show a dialog to choose between picking a file or recording
        if (mounted) {
          _showAudioOptions(context);
        }
        return;
      } else if (type == 'camera') {
        file = await picker.pickImage(source: ImageSource.camera);
      }
      print("file is empty or not");
      print(file?.path);

      if (file != null) {

        widget.onMediaSelected?.call(type, file);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking media: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAudioOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.audiotrack, size: 28, color: Color(0xFF4D1277)),
                title: const Text(
                  'Pick Audio File',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF272525),
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement file picker for audio
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Audio file picker - to be implemented with file_picker package'),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.mic, size: 28, color: Color(0xFF4D1277)),
                title: const Text(
                  'Record Audio',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF272525),
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement audio recording
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Audio recording - to be implemented with record package'),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCannedResponsesDialog(BuildContext context) async {
    Navigator.pop(context); // Close the More dialog first
    
    // Load user data
    final userData = await HelperFunctions.getUserData();
    if (userData == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User data not found')),
        );
      }
      return;
    }

    final mainSuperAdminId = userData['mainSuperAdminId']?.toString() ?? userData['id']?.toString();
    final agentId = userData['id']?.toString();

    if (mainSuperAdminId == null || agentId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User ID not found')),
        );
      }
      return;
    }

    // Load canned responses
    final provider = context.read<CannedResponsesProvider>();
    await provider.loadCannedResponses(
      mainSuperAdminId: mainSuperAdminId,
      agentId: agentId,
      type: 'all',
      search: null,
    );

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            constraints: const BoxConstraints(maxHeight: 500),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Canned Responses',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF272525),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // List
                Flexible(
                  child: Consumer<CannedResponsesProvider>(
                    builder: (context, provider, child) {
                      if (provider.isLoading) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      if (provider.error != null) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              provider.error!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        );
                      }

                      if (provider.responses.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text('No canned responses found'),
                          ),
                        );
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: provider.responses.length,
                        itemBuilder: (context, index) {
                          final response = provider.responses[index];
                          return ListTile(
                            title: Text(
                              response.short,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF272525),
                              ),
                            ),
                            subtitle: Text(
                              response.long,
              style: const TextStyle(
                  fontSize: 12,
                                color: Color(0xFF838383),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () {
                              widget.onCannedResponseSelected?.call(response.long);
                              Navigator.pop(context);
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }



}

