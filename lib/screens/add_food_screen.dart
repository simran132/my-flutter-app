import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddFoodScreen extends StatefulWidget {
  const AddFoodScreen({super.key});

  @override
  State<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _name = TextEditingController();
  final TextEditingController _price = TextEditingController();
  final TextEditingController _image = TextEditingController();

  bool loading = false;
  String? canteen;

  @override
  void initState() {
    super.initState();
    loadCanteen();
  }

  Future<void> loadCanteen() async {
    final user = Supabase.instance.client.auth.currentUser;

    final profile = await Supabase.instance.client
        .from('profiles')
        .select()
        .eq('id', user!.id)
        .single();

    setState(() {
      canteen = profile['canteen'];
    });
  }

  Future<void> addFood() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      await Supabase.instance.client.from('foods').insert({
        'name': _name.text.trim(),
        'price': double.parse(_price.text.trim()),
        'image': _image.text.trim(),
        'canteen': canteen,
        'available': true,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Food Added")),
      );

      Navigator.pop(context, true); // go back
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error adding food")),
      );
    }

    if (!mounted) return;
    setState(() => loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _image.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Food")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: canteen == null
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: Column(
                  children: [
                    Text("Canteen: $canteen"),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _name,
                      decoration:
                          const InputDecoration(labelText: "Food Name"),
                      validator: (v) =>
                          v == null || v.isEmpty ? "Enter name" : null,
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _price,
                      decoration:
                          const InputDecoration(labelText: "Price"),
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          v == null || v.isEmpty ? "Enter price" : null,
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _image,
                      decoration:
                          const InputDecoration(labelText: "Image URL"),
                    ),

                    const SizedBox(height: 20),

                    ElevatedButton(
                      onPressed: loading ? null : addFood,
                      child: loading
                          ? const CircularProgressIndicator()
                          : const Text("Add Food"),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
