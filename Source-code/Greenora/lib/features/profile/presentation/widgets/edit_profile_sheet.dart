import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/models/user_profile.dart';
import 'package:greenora/services/local/photo_picker_service.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet for editing profile details and selecting a photo.
class EditProfileSheet extends ConsumerStatefulWidget {
  const EditProfileSheet({
    required this.initialProfile,
    super.key,
  });

  final UserProfile initialProfile;

  @override
  ConsumerState<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late final TextEditingController _locationController;
  late final TextEditingController _styleController;

  Uint8List? _avatarBytes;
  bool _clearAvatar = false;
  bool _isPicking = false;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.initialProfile.displayName);
    _bioController = TextEditingController(text: widget.initialProfile.bio);
    _locationController =
        TextEditingController(text: widget.initialProfile.location);
    _styleController =
        TextEditingController(text: widget.initialProfile.gardenStyle);
    _avatarBytes = widget.initialProfile.avatarBytes;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    _styleController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto({required bool fromCamera}) async {
    setState(() => _isPicking = true);
    try {
      final picker = ref.read(photoPickerServiceProvider);
      final photo = fromCamera
          ? await picker.pickFromCamera()
          : await picker.pickFromGallery();
      if (!mounted) return;
      if (photo != null) {
        setState(() {
          _avatarBytes = photo.bytes;
          _clearAvatar = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Unable to pick profile photo.')),
        );
    } finally {
      if (mounted) {
        setState(() => _isPicking = false);
      }
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _EditProfileResult(
        displayName: _nameController.text,
        bio: _bioController.text,
        location: _locationController.text,
        gardenStyle: _styleController.text,
        avatarBytes: _avatarBytes,
        clearAvatar: _clearAvatar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: AppSpacing.sheetPadding,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit Profile', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: colors.primaryContainer,
                      backgroundImage: _avatarBytes != null
                          ? MemoryImage(_avatarBytes!)
                          : null,
                      child: _avatarBytes == null
                          ? Text(
                              widget.initialProfile.initials,
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: colors.onPrimaryContainer,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      alignment: WrapAlignment.center,
                      children: [
                        TextButton.icon(
                          onPressed: _isPicking
                              ? null
                              : () => _pickPhoto(fromCamera: false),
                          icon: const Icon(
                            Icons.photo_library_outlined,
                            size: AppIconSize.xs,
                          ),
                          label: const Text('Gallery'),
                        ),
                        TextButton.icon(
                          onPressed: _isPicking
                              ? null
                              : () => _pickPhoto(fromCamera: true),
                          icon: const Icon(
                            Icons.camera_alt_outlined,
                            size: AppIconSize.xs,
                          ),
                          label: const Text('Camera'),
                        ),
                        if (_avatarBytes != null)
                          TextButton.icon(
                            onPressed: () => setState(() {
                              _avatarBytes = null;
                              _clearAvatar = true;
                            }),
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: AppIconSize.xs,
                              color: colors.error,
                            ),
                            label: Text(
                              'Remove',
                              style: TextStyle(color: colors.error),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Display Name',
                  hintText: 'Your name in Greenora',
                ),
                validator: (value) {
                  if ((value?.trim() ?? '').isEmpty) {
                    return 'Please enter your name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _bioController,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Bio',
                  hintText: 'Share what you love growing...',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _locationController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  hintText: 'City or neighborhood',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _styleController,
                decoration: InputDecoration(
                  labelText: 'Garden Style',
                  hintText: 'e.g. Organic Herbs & Terrace',
                  prefixIcon: Icon(
                    Icons.eco_outlined,
                    color: semantic.terracottaAccent,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton(
                      onPressed: _save,
                      child: const Text('Save Changes'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditProfileResult {
  const _EditProfileResult({
    required this.displayName,
    required this.bio,
    required this.location,
    required this.gardenStyle,
    this.avatarBytes,
    this.clearAvatar = false,
  });

  final String displayName;
  final String bio;
  final String location;
  final String gardenStyle;
  final Uint8List? avatarBytes;
  final bool clearAvatar;
}

/// Helper to launch [EditProfileSheet] and return updated profile details.
Future<void> showEditProfileSheet({
  required BuildContext context,
  required UserProfile profile,
  required void Function({
    required String displayName,
    required String bio,
    required String location,
    required String gardenStyle,
    Uint8List? avatarBytes,
    bool clearAvatar,
  }) onSave,
}) async {
  final result = await showModalBottomSheet<_EditProfileResult>(
    context: context,
    isScrollControlled: true,
    builder: (_) => EditProfileSheet(initialProfile: profile),
  );

  if (result != null) {
    onSave(
      displayName: result.displayName,
      bio: result.bio,
      location: result.location,
      gardenStyle: result.gardenStyle,
      avatarBytes: result.avatarBytes,
      clearAvatar: result.clearAvatar,
    );
  }
}
