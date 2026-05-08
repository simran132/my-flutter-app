import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditFoodScreen extends StatefulWidget {
  final Map item;

  const EditFoodScreen({super.key, required this.item});

  @override
  State<EditFoodScreen> createState() => _EditFoodScreenState();
}

class _EditFoodScreenState extends State<EditFoodScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _name;
  late TextEditingController _price;
  late TextEditingController _image;

  bool loading = false;

  @override
  void initState() {
    super.initState();

    _name = TextEditingController(text: widget.item['name']);
    _price = TextEditingController(
        text: widget.item['price'].toString());
    _image = TextEditingController(text: widget.item['image']);
  }

  Future<void> updateFood() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      await Supabase.instance.client
          .from('foods')
          .update({
            'name': _name.text.trim(),
            'price': double.parse(_price.text.trim()),
            'image': _image.text.trim(),
          })
          .eq('id', widget.item['id']);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Updated successfully")),
      );

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Update failed")),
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
      appBar: AppBar(title: const Text("Edit Food")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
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
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: _image,
                decoration:
                    const InputDecoration(labelText: "Image URL"),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: loading ? null : updateFood,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text("Update"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
