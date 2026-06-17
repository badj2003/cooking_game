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
    'salt': InventoryItem(quantity: 10, price: 5),
    'sugar': InventoryItem(quantity: 10, price: 5),
    'oil': InventoryItem(quantity: 10, price: 8),
    'garlic': InventoryItem(quantity: 10, price: 6),
    'chili': InventoryItem(quantity: 10, price: 6),
    'belacan': InventoryItem(quantity: 5, price: 12),
    'rice': InventoryItem(quantity: 20, price: 3),
    'teh_c_special': InventoryItem(quantity: 5, price: 12),
    'kuih': InventoryItem(quantity: 20, price: 3),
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
    final item = _items[id];
    if (item == null || item.quantity < amount) return false;

    item.quantity -= amount;

    notifyListeners();
    return true;
  }

  Map<String, InventoryItem> get items => _items;
}