import 'package:flutter/material.dart';
import '../models/profile.dart';

class ProfileManagementDialog extends StatefulWidget {
  final List<Profile> profiles;
  final String activeProfileId;

  const ProfileManagementDialog({
    super.key,
    required this.profiles,
    required this.activeProfileId,
  });

  @override
  State<ProfileManagementDialog> createState() =>
      _ProfileManagementDialogState();
}

class _ProfileManagementDialogState extends State<ProfileManagementDialog> {
  late List<Profile> _profiles;

  @override
  void initState() {
    super.initState();
    _profiles = List.from(widget.profiles);
  }

  Future<void> _addProfile() async {
    final result = await showDialog<Profile>(
      context: context,
      builder: (context) => const AddEditProfileDialog(),
    );

    if (result != null) {
      setState(() {
        _profiles.add(result);
      });
    }
  }

  Future<void> _editProfile(int index) async {
    final result = await showDialog<Profile>(
      context: context,
      builder: (context) =>
          AddEditProfileDialog(existingProfile: _profiles[index]),
    );

    if (result != null) {
      setState(() {
        _profiles[index] = result;
      });
    }
  }

  Future<void> _deleteProfile(int index) async {
    final profile = _profiles[index];

    if (profile.id == 'default') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot delete the default profile'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Profile'),
        content: Text(
          'Are you sure you want to delete "${profile.name}"?\n\n'
          'All scripts in this profile will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _profiles.removeAt(index);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 500,
        height: 600,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.folder_special, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Manage Profiles',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(_profiles),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Organize your shortcuts into different profiles',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: _profiles.isEmpty
                  ? Center(
                      child: Text(
                        'No profiles yet',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _profiles.length,
                      itemBuilder: (context, index) {
                        final profile = _profiles[index];
                        final isActive = profile.id == widget.activeProfileId;
                        final isDefault = profile.id == 'default';

                        return Card(
                          elevation: isActive ? 4 : 1,
                          color: isActive ? Colors.blue[50] : null,
                          child: ListTile(
                            leading: Icon(
                              isActive ? Icons.folder_open : Icons.folder,
                              color: isActive ? Colors.blue : Colors.grey[600],
                            ),
                            title: Row(
                              children: [
                                Text(
                                  profile.name,
                                  style: TextStyle(
                                    fontWeight: isActive
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                                if (isActive) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      'ACTIVE',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                                if (isDefault) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[300],
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'DEFAULT',
                                      style: TextStyle(
                                        color: Colors.grey[700],
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            subtitle: profile.description != null
                                ? Text(profile.description!)
                                : null,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!isDefault)
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 20),
                                    onPressed: () => _editProfile(index),
                                    tooltip: 'Edit',
                                  ),
                                if (!isDefault)
                                  IconButton(
                                    icon: const Icon(Icons.delete, size: 20),
                                    onPressed: () => _deleteProfile(index),
                                    tooltip: 'Delete',
                                    color: Colors.red,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const Divider(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _addProfile,
                icon: const Icon(Icons.add),
                label: const Text('Create New Profile'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddEditProfileDialog extends StatefulWidget {
  final Profile? existingProfile;

  const AddEditProfileDialog({super.key, this.existingProfile});

  @override
  State<AddEditProfileDialog> createState() => _AddEditProfileDialogState();
}

class _AddEditProfileDialogState extends State<AddEditProfileDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingProfile?.name ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.existingProfile?.description ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile name is required')));
      return;
    }

    final profile = Profile(
      id:
          widget.existingProfile?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      createdAt: widget.existingProfile?.createdAt ?? DateTime.now(),
      lastUsed: widget.existingProfile?.lastUsed ?? DateTime.now(),
    );

    Navigator.of(context).pop(profile);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.existingProfile == null ? 'Create Profile' : 'Edit Profile',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Profile Name *',
              hintText: 'e.g., Work Projects, Personal Scripts',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Description (optional)',
              hintText: 'Brief description of this profile',
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
