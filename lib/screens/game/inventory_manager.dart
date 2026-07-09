import 'package:flutter/foundation.dart';
import 'package:untitled/screens/game/cooking_game.dart';

class InventoryItem {
  int quantity;
  double price;

  InventoryItem({
    required this.quantity,
    required this.price,
  });
}

class InventoryManager extends ChangeNotifier {
  final GameStats stats;

  InventoryManager({
    required this.stats,
  });

  late double money = stats.totalEarned;

  final Map<String, InventoryItem> _items = {
    'salt': InventoryItem(quantity: 0, price: 5),
    'sugar': InventoryItem(quantity: 0, price: 5),
    'oil': InventoryItem(quantity: 0, price: 8),
    'garlic': InventoryItem(quantity: 0, price: 6),
    'chili': InventoryItem(quantity: 0, price: 6),
    'midin': InventoryItem(quantity: 0, price: 8),
    'belacan': InventoryItem(quantity: 0, price: 12),
    'rice': InventoryItem(quantity: 0, price: 3),
    'teh_c_special': InventoryItem(quantity: 0, price: 12),
    'kuih': InventoryItem(quantity: 0, price: 3),
  };

  int getQuantity(String id) => _items[id]?.quantity ?? 0;

  bool buy(String id, int amount) {
    final item = _items[id];
    if (item == null) return false;

    final double cost = item.price * amount;

    stats.totalEarned -= cost;

    item.quantity += amount;

    notifyListeners();
    return true;
  }

  bool consume(String id, {int amount = 1}) {
    print("consumeeee");

    final item = _items[id];
    if (item == null || item.quantity < amount) return false;

    item.quantity -= amount;

    notifyListeners();
    return true;
  }

  void reset() {
    items['salt']!.quantity = 0;
    items['sugar']!.quantity = 0;
    items['oil']!.quantity = 0;
    items['garlic']!.quantity = 0;
    items['chili']!.quantity = 0;
    items['belacan']!.quantity = 0;
    items['rice']!.quantity = 0;
    items['teh_c_special']!.quantity = 0;
    items['kuih']!.quantity = 0;

    notifyListeners();
  }

  Map<String, InventoryItem> get items => _items;
}