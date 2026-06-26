import 'package:flutter/material.dart';
import 'package:untitled/screens/game/cooking_game.dart';

class InventoryShop extends StatelessWidget {
  final CookingGame game;

  const InventoryShop({super.key, required this.game});

  Widget buildItem(String id, String name) {
    final item = game.inventory.items[id]!;

    return Card(
      child: ListTile(
        title: Text(name),
        subtitle: Text(
          "Qty: ${item.quantity} | Price: ${item.price}",
        ),
        trailing: ElevatedButton(
          onPressed: () {
            game.inventory.buy(id, 5);
          },
          child: const Text("Buy +5"),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: game.inventory,
      builder: (context, _) {
        return Material(
          color: Colors.black54,
          child: Center(
            child: Container(
              width: 600,
              height: 500,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Text(
                    "Shop",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "Money: ${game.inventory.stats.totalEarned.toStringAsFixed(2)}",
                    style: const TextStyle(fontSize: 16),
                  ),

                  const SizedBox(height: 10),

                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 3.5,

                      children: [
                        buildItem('salt', 'Salt'),
                        buildItem('sugar', 'Sugar'),
                        buildItem('oil', 'Oil'),
                        buildItem('garlic', 'Garlic'),
                        buildItem('chili', 'Chili'),
                        buildItem('midin', 'Midin'),
                        buildItem('belacan', 'Belacan'),
                        buildItem('rice', 'Rice'),
                        buildItem('teh_c_special', 'Teh C Special'),
                        buildItem('kuih', 'Kuih'),
                      ],
                    ),
                  ),

                  ElevatedButton(
                    onPressed: () =>
                        game.overlays.remove('InventoryMenu'),
                    child: const Text("Close"),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}