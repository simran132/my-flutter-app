import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers/cart_provider.dart';
import '../services/ai_assistant.dart';
import '../services/supabase_service.dart';
import '../services/gemini_service.dart';
import '../models/food_item.dart';
import '../services/app_data.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final TextEditingController _controller = TextEditingController();

  List foods = [];

  String response = "";
  bool loading = true;

  late stt.SpeechToText speech;
  bool isListening = false;

  List<String> canteens = [];

  @override
  void initState() {
    super.initState();
    loadFoods();
    speech = stt.SpeechToText();
  }

  @override
  void dispose() {
    _controller.dispose();
    speech.stop();
    super.dispose();
  }

  // ================= LOAD ALL FOODS =================
  Future<void> loadFoods() async {
    setState(() => loading = true);

    final appData = context.read<AppData>();
    final vendorCanteens = appData.vendors.map((v) => v.canteen).toSet().toList();

    List allFoods = [];
    for (var c in vendorCanteens) {
      final data = await SupabaseService.getFoods(c);
      allFoods.addAll(data);
    }

    setState(() {
      foods = allFoods;
      canteens = vendorCanteens;
      loading = false;
    });
  }

  List<FoodItem> get menu {
    return foods
        .map((f) => FoodItem.fromJson(Map<String, dynamic>.from(f)))
        .toList();
  }

  // ================= BUILD AI PROMPT =================
  String buildPrompt(String query) {
    final menuText = foods.map((f) =>
        "${f['name']} - ₹${f['price']} - ${f['category']} (${f['canteen']})"
    ).join("\n");

    final now = DateTime.now();
    final hour = now.hour;
    String timeSuggestion = '';
    if (hour >= 6 && hour < 12) {
      timeSuggestion = 'Breakfast time: Suggest light food like dosa, coffee, lassi.';
    } else if (hour >= 12 && hour < 15) {
      timeSuggestion = 'Lunch time: Suggest main course like chole, burger.';
    } else if (hour >= 15 && hour < 18) {
      timeSuggestion = 'Afternoon: Suggest snacks like cappuccino, burger.';
    } else {
      timeSuggestion = 'Evening: Suggest snacks or dinner like burger, coffee.';
    }

    return """
You are a smart food ordering assistant with GPS tracking and smart recommendations.

User Query:
$query

Current time suggestion: $timeSuggestion

Full menu from all canteens:
$menuText

Rules:
- Suggest relevant food based on time
- GPS tracking: Recommend nearest canteen if location-based
- Smart recommendations: Based on user preferences or past orders
- If user wants to order → include "items_to_add"
- Include canteen name if needed
- Understand Hindi + English

Return ONLY JSON:
{
  "reply": "friendly message with time-based and smart suggestions",
  "items_to_add": ["exact item names"],
  "action": "none | add | place_order | clear_cart | show_cart | track_order"
}
""";
  }

  // ================= ASK AI =================
  void askAI() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;

    setState(() => response = "🤖 Thinking...");

    try {
      final rawResult = await GeminiService.chat(buildPrompt(query));
      final result = _parseAgentResult(rawResult, query);
      await _processAgentResult(result);
    } catch (_) {
      final fallback = AiAssistant.interpret(query, menu);
      await _processAgentResult(fallback);
    }
  }

  Map<String, dynamic> _parseAgentResult(Map<String, dynamic> rawResult, String query) {
    if (!rawResult.containsKey('reply')) {
      return AiAssistant.interpret(query, menu);
    }

    final reply = rawResult['reply']?.toString() ?? '';
    final items = <String>[];
    if (rawResult['items_to_add'] is List) {
      items.addAll(List<String>.from(rawResult['items_to_add']));
    }
    final action = rawResult['action']?.toString() ?? 'none';

    if (action == 'none' || action.isEmpty) {
      return AiAssistant.interpret(query, menu);
    }

    return {
      'reply': reply,
      'items_to_add': items,
      'action': action,
    };
  }

  Future<void> _processAgentResult(Map<String, dynamic> result) async {
    final cartProvider = context.read<CartProvider>();
    final action = result['action']?.toString() ?? 'none';
    final items = List<String>.from(result['items_to_add'] ?? []);
    var reply = result['reply']?.toString() ?? '';

    if (items.isNotEmpty) {
      addToCart(items);
    }

    if (action == 'clear_cart') {
      cartProvider.clear();
      reply = '🧹 Your cart has been cleared.';
    } else if (action == 'show_cart') {
      if (cartProvider.items.isEmpty) {
        reply = '🛒 Your cart is empty.';
      } else {
        reply = '🛒 Cart contains: ${cartProvider.items.map((e) => e.name).join(', ')}';
      }
    } else if (action == 'place_order') {
      if (cartProvider.items.isEmpty) {
        reply = 'Your cart is empty. Add items before checkout.';
      } else if (cartProvider.vendorId == null || cartProvider.vendorName == null) {
        reply = 'Please add items from a vendor before placing an order.';
      } else {
        await cartProvider.placeOrder(
          userId: Supabase.instance.client.auth.currentUser?.email ?? 'guest',
          vendorId: cartProvider.vendorId!,
          vendorName: cartProvider.vendorName!,
        );
        reply = '✅ Order placed successfully!';
      }
    }

    setState(() {
      response = reply;
    });
  }

  // ================= ADD ITEMS TO CART =================
  void addToCart(List items) {
    final cartProvider = context.read<CartProvider>();
    for (var name in items) {
      try {
        final match = menu.firstWhere(
          (item) => item.name.toLowerCase() == name.toLowerCase(),
        );
        final vendor = match.category.isNotEmpty ? match.category : 'Unknown Canteen';
        cartProvider.addItem(
          match,
          vendorId: vendor,
          vendorName: vendor,
        );
      } catch (_) {
        // ignore if menu item is not found
      }
    }
  }

  // ================= VOICE HANDLER =================
  void handleVoice(String spokenText) {
    _controller.text = spokenText;
    setState(() => response = "🎙️ You said: $spokenText\n🤖 Processing..."
    );
    askAI();
  }

  void startListening() async {
    bool available = await speech.initialize();

    if (available) {
      setState(() => isListening = true);

      speech.listen(
        onResult: (result) {
          if (result.finalResult) {
            handleVoice(result.recognizedWords);
            stopListening();
          }
        },
      );
    } else {
      setState(() => isListening = false);
    }
  }

  void stopListening() {
    speech.stop();
    setState(() => isListening = false);
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("AI Assistant 🤖")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Consumer<AppData>(
              builder: (context, appData, child) => Text(
                "GPS Tracking: Lat: ${appData.userLocation.latitude.toStringAsFixed(4)}, Lon: ${appData.userLocation.longitude.toStringAsFixed(4)}",
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
              ),
            ),
            const SizedBox(height: 10),
            Text("Canteens: ${canteens.join(', ')}",
                style: const TextStyle(fontWeight: FontWeight.bold)),

            const SizedBox(height: 10),

            const Text(
              "Try voice commands like: order burger, recommend healthy food, or find cheap meals.",
              style: TextStyle(color: Colors.black54),
            ),

            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: "Ask or speak...",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: askAI,
                    child: const Text("Ask AI"),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: Icon(
                    isListening ? Icons.mic : Icons.mic_none,
                    color: Colors.red,
                    size: 30,
                  ),
                  onPressed: isListening ? stopListening : startListening,
                )
              ],
            ),

            const SizedBox(height: 20),

            Expanded(
              child: SingleChildScrollView(
                child: Text(response),
              ),
            ),

            const Divider(),

            Text("🛒 Cart (${cart.count})",
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (cart.items.isEmpty)
              const Text("No items added yet.")
            else
              ...cart.items.map((e) => Text("${e.name} - ₹${e.price.toStringAsFixed(0)}")),
          ],
        ),
      ),
    );
  }
}
