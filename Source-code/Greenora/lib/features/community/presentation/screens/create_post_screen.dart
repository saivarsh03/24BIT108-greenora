import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/features/community/providers/community_provider.dart';
import 'package:greenora/models/community_post.dart';
import 'package:greenora/services/local/photo_picker_service.dart';
import 'package:material_ui/material_ui.dart';

/// Screen for creating a new community post with validation, device-selected
/// gardening photo preview, publish, and cancel actions.
class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  CommunityPostCategory _selectedCategory = CommunityPostCategory.tips;
  PickedPhoto? _selectedPhoto;
  bool _isPickingPhoto = false;
  bool _isPublishing = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  bool get _hasUnsavedChanges =>
      _titleController.text.trim().isNotEmpty ||
      _descriptionController.text.trim().isNotEmpty ||
      _selectedPhoto != null;

  Future<void> _pickPhoto({required bool fromCamera}) async {
    setState(() => _isPickingPhoto = true);
    try {
      final picker = ref.read(photoPickerServiceProvider);
      final photo = fromCamera
          ? await picker.pickFromCamera()
          : await picker.pickFromGallery();

      if (!mounted) return;
      if (photo != null) {
        setState(() => _selectedPhoto = photo);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              fromCamera
                  ? 'Unable to open camera on this device.'
                  : 'Unable to pick photo from gallery.',
            ),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isPickingPhoto = false);
      }
    }
  }

  Future<void> _handleCancel() async {
    if (!_hasUnsavedChanges) {
      context.pop();
      return;
    }

    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard post?'),
        content: const Text(
          'Your draft title, description, and selected photo will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep Editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    if (shouldDiscard == true && mounted) {
      context.pop();
    }
  }

  void _handlePublish() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isPublishing = true);
    ref.read(communityProvider.notifier).addPost(
          title: _titleController.text,
          body: _descriptionController.text,
          category: _selectedCategory,
          imageBytes: _selectedPhoto?.bytes,
          imageSemanticLabel: _selectedPhoto?.name,
        );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Post published to Community!')),
      );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _handleCancel,
          tooltip: 'Cancel post',
          icon: const Icon(Icons.close_rounded),
        ),
        title: const Text('Create Post'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: FilledButton(
              onPressed: _isPublishing ? null : _handlePublish,
              style: FilledButton.styleFrom(
                minimumSize: const Size(84, 38),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xs,
                ),
              ),
              child: const Text('Publish'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: AppSpacing.screenPadding,
                children: [
                  Text(
                    'Share a gardening update, harvest photo, or helpful tip.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Category selector
                  Text('Category', style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final category in CommunityPostCategory.values)
                        ChoiceChip(
                          label: Text(category.label),
                          selected: _selectedCategory == category,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Title field
                  TextFormField(
                    controller: _titleController,
                    maxLength: 80,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Post Title',
                      hintText: 'e.g. Pruning lavender before spring',
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) {
                        return 'Please enter a title for your post.';
                      }
                      if (trimmed.length < 3) {
                        return 'Title must be at least 3 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Description field
                  TextFormField(
                    controller: _descriptionController,
                    minLines: 4,
                    maxLines: 8,
                    maxLength: 500,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText:
                          'Tell fellow growers what you planted, learned, or noticed...',
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) {
                        return 'Please add a short description.';
                      }
                      if (trimmed.length < 10) {
                        return 'Description must be at least 10 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Photo picker & preview
                  Text('Gardening Photo (optional)',
                      style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  if (_selectedPhoto != null)
                    Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              AspectRatio(
                                aspectRatio: 16 / 9,
                                child: Image.memory(
                                  _selectedPhoto!.bytes,
                                  fit: BoxFit.cover,
                                  semanticLabel: 'Selected gardening photo preview',
                                  errorBuilder: (context, error, stackTrace) =>
                                      ColoredBox(
                                    color: semantic.peachTint,
                                    child: Icon(
                                      Icons.image_outlined,
                                      size: AppIconSize.xl,
                                      color: semantic.terracottaAccent,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: AppSpacing.sm,
                                right: AppSpacing.sm,
                                child: IconButton(
                                  onPressed: () =>
                                      setState(() => _selectedPhoto = null),
                                  tooltip: 'Remove photo',
                                  style: IconButton.styleFrom(
                                    backgroundColor: colors
                                        .surfaceContainerLowest
                                        .withValues(alpha: 0.92),
                                    minimumSize: const Size(38, 38),
                                  ),
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    size: AppIconSize.sm,
                                    color: colors.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: AppSpacing.compactCardPadding,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.photo_outlined,
                                  size: AppIconSize.sm,
                                  color: semantic.terracottaAccent,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    _selectedPhoto!.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurface,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _isPickingPhoto
                                      ? null
                                      : () => _pickPhoto(fromCamera: false),
                                  child: const Text('Replace'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Card(
                      color: colors.surfaceContainerLow,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xxl),
                        child: Column(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: semantic.peachTint,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.add_photo_alternate_outlined,
                                size: AppIconSize.lg,
                                color: semantic.terracottaAccent,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Add a gardening photo from your device',
                              style: theme.textTheme.titleSmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Vegetables, blooms, seedlings, or compost progress.',
                              style: theme.textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Wrap(
                              spacing: AppSpacing.md,
                              runSpacing: AppSpacing.sm,
                              alignment: WrapAlignment.center,
                              children: [
                                FilledButton.tonalIcon(
                                  onPressed: _isPickingPhoto
                                      ? null
                                      : () => _pickPhoto(fromCamera: false),
                                  icon: const Icon(
                                    Icons.photo_library_outlined,
                                    size: AppIconSize.sm,
                                  ),
                                  label: const Text('Choose from Gallery'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: _isPickingPhoto
                                      ? null
                                      : () => _pickPhoto(fromCamera: true),
                                  icon: const Icon(
                                    Icons.camera_alt_outlined,
                                    size: AppIconSize.sm,
                                  ),
                                  label: const Text('Take Photo'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Bottom Publish & Cancel actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _handleCancel,
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _isPublishing ? null : _handlePublish,
                          icon: const Icon(
                            Icons.send_rounded,
                            size: AppIconSize.sm,
                          ),
                          label: const Text('Publish Post'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
