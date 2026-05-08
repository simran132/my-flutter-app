import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _canteenController = TextEditingController();
  final TextEditingController _itemImageController = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String _email = '';
  String _role = 'customer';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _canteenController.dispose();
    _itemImageController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final metadata = user.userMetadata ?? {};
    var role = metadata['role'] as String? ?? 'customer';
    var canteen = metadata['canteen'] as String?;
    var itemImage = metadata['itemImage'] as String?;

    try {
      final profile = await supabase
          .from('profiles')
          .select('role,canteen,itemImage')
          .eq('id', user.id)
          .single();
      role = (profile['role'] as String?) ?? role;
      canteen = (profile['canteen'] as String?) ?? canteen;
      itemImage = (profile['itemImage'] as String?) ?? itemImage;
    } catch (_) {
      // Use auth metadata if profile row is missing.
    }

    setState(() {
      _email = user.email ?? '';
      _role = role;
      _canteenController.text = canteen ?? '';
      _itemImageController.text = itemImage ?? '';
      _loading = false;
    });
  }

  Future<void> _saveProfile() async {
    if (_saving) return;
    setState(() => _saving = true);

    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception('User not authenticated.');

      if (_role == 'vendor') {
        final canteen = _canteenController.text.trim();
        final itemImage = _itemImageController.text.trim();
        if (canteen.isEmpty) {
          throw Exception('Canteen name cannot be empty.');
        }

        await supabase.auth.updateUser(UserAttributes(data: {
          'canteen': canteen,
          'itemImage': itemImage,
        }));
        await supabase
            .from('profiles')
            .update({'canteen': canteen, 'itemImage': itemImage})
            .eq('id', user.id);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save profile: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    initialValue: _email,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: _role.capitalize(),
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Role',
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_role == 'vendor')
                    Column(
                      children: [
                        TextFormField(
                          controller: _canteenController,
                          decoration: const InputDecoration(
                            labelText: 'Canteen Name',
                            hintText: 'Enter your canteen name',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _itemImageController,
                          decoration: const InputDecoration(
                            labelText: 'Item Image URL',
                            hintText: 'Enter URL for item image',
                          ),
                        ),
                      ],
                    )
                  else
                    const Text(
                      'No editable fields available for this role.',
                      style: TextStyle(fontSize: 16),
                    ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _saving ? null : _saveProfile,
                    child: _saving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Save Changes'),
                  ),
                ],
              ),
            ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
