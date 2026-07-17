
import 'package:flame/camera.dart';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:untitled/screens/game/components/background.dart';
import 'package:untitled/screens/game/components/belacan.dart';
import 'package:untitled/screens/game/components/chili_component.dart';
import 'package:untitled/screens/game/components/cutting_board.dart';
import 'package:untitled/screens/game/components/garlic_component.dart';
import 'package:untitled/screens/game/components/midin.dart';
import 'package:untitled/screens/game/components/oil.dart';
import 'package:untitled/screens/game/components/pan_component.dart';
import 'package:untitled/screens/game/components/pan_tooltip.dart';
import 'package:untitled/screens/game/components/plate_component.dart';
import 'package:untitled/screens/game/components/rice.dart';
import 'package:untitled/screens/game/components/salt.dart';
import 'package:untitled/screens/game/components/sugar.dart';
import '../data/round_data.dart';
import 'components/game_stats_monitor.dart';
import 'components/kuih.dart';
import 'components/npc_manager.dart';
import 'components/plate_tooltip.dart';
import 'components/table_component.dart';
import 'components/teh_c_special.dart';
import 'inventory_button_component.dart';
import 'inventory_manager.dart';
import 'menu_button_component.dart';

enum IngredientType {
  chiliChip,
  oil,
  garlicChip,
  belacan,
  midin,
  sugar,
  salt,
  rice,
  cooked_midin
}

enum PlacementState {
  none,
  placingChili,
  placingOil,
  placingGarlic,
  placingBelacan,
  placingMidin,
  placingSugar,
  placingSalt,
  placeRice,
  placeCookedMidin
}

enum NpcItem { product1, drink, snack }

// here to set the products' price
extension NpcItemExtension on NpcItem {
  double get price {
    switch (this) {
      case NpcItem.product1:
        return 100.00;
      case NpcItem.drink:
        return 20.00;
      case NpcItem.snack:
        return 20.00;
    }
  }
}

class CookingGame extends FlameGame {
  final String username;

  static const double designWidth = 1080;
  static const double designHeight = 1920;
  static final Vector2 designSize = Vector2(designWidth, designHeight);

  late NpcManager npcManager;
  late GameStats stats;
  late GameStatsMonitor statsMonitor;
  late InventoryManager inventory;

  PanTooltipComponent? _activeTooltip;
  PlateTooltipComponent? _activeTooltip1;
  PanComponent? _tooltipPan;
  PanComponent? selectedPan;
  PlateComponent? _tooltipPlate;

  PlacementState placementState = PlacementState.none;
  Object? activeIngredient;

  bool showPan2 = false;
  bool showPan3 = false;
  bool showPan4 = false;
  bool showPan5 = false;

  final panPositions = [
    Vector2(60 + 390, 110),
    Vector2(150 + 390, 110),
    Vector2(240 + 390, 110),
    Vector2(60 + 430, 175),
    Vector2(150 + 430, 175),
    Vector2(240 + 430, 175),
  ];

  int panAmount = 0;

  final platePositions = [
    Vector2(60 + 100, 135),
    Vector2(150 + 100, 135),
    Vector2(240 + 100, 135),
    Vector2(60 + 60, 200),
    Vector2(150 + 60, 200),
    Vector2(240 + 60, 200),
  ];

  bool get isPanTooltipActive => _activeTooltip != null;

  int currentRound = 1;
  bool isRoundFailed = false;
  bool isRoundCompleted = false;

  List<RoundRequirement> roundRequirements = [];

  int savedUserRound = 1;

  CookingGame({required this.username})
      : super(
      world: World(),
      camera: CameraComponent()
  );

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    listenToRoundChanges();

    camera.viewfinder.zoom = 0.85;
    camera.viewfinder.anchor = Anchor.topLeft;

    stats = GameStats(this);

    inventory = InventoryManager(stats: stats);

    await loadRoundRequirements();
    await loadUserProgress(); // LOAD USER PROGRESS FIRST

    print("savedUserRound: $savedUserRound");

    currentRound = savedUserRound;

    print("11 currentRound: $currentRound");

    updatePanAvailability();

    if (roundRequirements.isNotEmpty) {
      stats.setRoundRequirement(
        roundRequirements[currentRound - 1],
        currentRound,
      );
    }

    statsMonitor = GameStatsMonitor(stats: stats);

    // HUD stays fixed on screen
    camera.viewport.add(statsMonitor);

    await buildWorld();

    Future.delayed(
      const Duration(milliseconds: 500),
          () {
        checkFirstRoundTutorial();
      },
    );
  }

  void openInventory() {
    overlays.add('InventoryMenu');
  }

  void closeInventory() {
    overlays.remove('InventoryMenu');
  }

  Future<void> restartGame() async {
    pauseEngine();

    // Remove overlays
    overlays.remove('PauseMenu');
    overlays.remove('RoundFailed');
    overlays.remove('RoundCompleted');
    overlays.remove('InventoryMenu');

    // Close any active tooltip
    closeActiveTooltip();

    // Remove world components
    world.removeAll(world.children.toList());

    // Stop NPC manager if it exists
    if (npcManager.isMounted) {

      npcManager.reset();

      npcManager.removeFromParent();

    }

    // Reset round state
    currentRound = 1;
    isRoundCompleted = false;
    isRoundFailed = false;

    // Reset statistics
    stats.npcServed = 0;
    stats.totalEarned = 0;
    stats.totalItemsServed = 0;
    stats.unsatisfiedNpcCount = 0;

    // Reset inventory
    inventory.reset();

    // Reset placement state
    placementState = PlacementState.none;
    activeIngredient = null;

    _tooltipPan = null;
    _tooltipPlate = null;
    _activeTooltip = null;
    _activeTooltip1 = null;
    selectedPan = null;

    showPan2 = false;
    showPan3 = false;
    showPan4 = false;
    showPan5 = false;

    // Reset camera
    camera.viewfinder.position = Vector2.zero();
    camera.viewfinder.zoom = 0.85;

    // Build everything again
    await buildWorld();

    await loadUserProgress();
    updatePanAvailability();
    await loadRoundRequirements();

    resumeEngine();

    await checkFirstRoundTutorial();
  }

  Future<void> buildWorld() async {
    world.removeAll(world.children.toList());

    await images.loadAll([
      'chili/chili_chip.png',
      'sprites/oil.png',
      'garlic/garlic_chip.png',
      'sprites/belacan.png',
      'sprites/raw_midin.png',
      'sprites/sugar.png',
      'sprites/salt.png',
      'sprites/rice.png',
      'sprites/product1.png',
      'cooking/pan5.png'
    ]);

    // World objects go into the world so camera zoom / movement affects them
    world.add(TableComponent(designSize.clone()));
    world.add(BackgroundComponent(designSize.clone()));
    world.add(MidinComponent(Vector2(730, 100)));
    world.add(BelacanComponent(Vector2(760, 180)));
    world.add(TehCSpecialComponent(Vector2(40, 160)));
    world.add(KuihComponent(Vector2(390, 190)));
    world.add(RiceComponent(Vector2(10, 90)));
    world.add(CuttingBoard(designSize.clone(), Vector2(490, 295)));
    world.add(CuttingBoard(designSize.clone(), Vector2(620, 290)));
    world.add(OilComponent(Vector2(280, 275)));
    world.add(SugarComponent(Vector2(365, 280)));
    world.add(SaltComponent(Vector2(335, 314)));
    world.add(ChiliComponent(Vector2(140, 280), Vector2(520, 270), Vector2(520, 295)));
    world.add(GarlicComponent(Vector2(210, 290), Vector2(640, 270), Vector2(660, 285)));

    for (var i = 0; i < panAmount; i++) {
      world.add(
          PanComponent(
            index: i,
            initialPosition: panPositions[i],
          )
      );
    }

    for (var i = 0; i < platePositions.length; i++) {
      world.add(PlateComponent(index: i, initialPosition: platePositions[i]));
    }

    npcManager = NpcManager(this);
    add(npcManager);

    world.add(
      InventoryButtonComponent(
        position: Vector2(745, 35),
      ),
    );

    world.add(
      MenuButtonComponent(
        position: Vector2(780, 10),
      ),
    );

    npcManager.startSequence();
  }

  void updatePanAvailability() {
    if (currentRound >= 1 && currentRound <= 2) {
      panAmount = 2;
    }
    else if (currentRound >= 3 && currentRound <= 4) {
      panAmount = 4;
    }
    else if (currentRound >= 5) {
      panAmount = 6;
    }

    print(
        "Round $currentRound Pan Status: "
            "Pan2=$showPan2 "

    );
  }

  Future<void> checkFirstRoundTutorial() async{
    if (currentRound == 1) {
      // avoid showing repeatedly
      if (!overlays.isActive('Tutorial')) {
        pauseEngine();
        overlays.add('Tutorial');
      }

    }
  }

  Future<void> loadUserProgress() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .where('username', isEqualTo: username)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      final doc = snapshot.docs.first;
      print("have data");

      savedUserRound = doc.data()['currentRound'] ?? 1;
    } else {
      savedUserRound = 1;
    }

    print("User starting round: ${savedUserRound + 1}");

    currentRound = savedUserRound;
  }

  Future<void> loadRoundRequirements() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('roundRequirements')
        .orderBy('round')
        .get();

    roundRequirements = snapshot.docs
        .map((doc) => RoundRequirement.fromMap(doc.data()))
        .toList();

    print("Loaded rounds: ${roundRequirements.length}");
  }

  Future<void> updateUserRoundIfHigher(int newRound) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .where('username', isEqualTo: username)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return;

    final docRef = snapshot.docs.first.reference;

    await FirebaseFirestore.instance.runTransaction((tx) async {
      final doc = await tx.get(docRef);

      final current = doc.data()?['currentRound'] ?? 1;

      if (newRound > current) {
        tx.update(docRef, {
          "currentRound": newRound,
        });
      }
    });

    print("🔥 Updated round via username lookup");
  }

  void listenToRoundChanges() {
    FirebaseFirestore.instance
        .collection('roundRequirements')
        .orderBy('round')
        .snapshots()
        .listen((snapshot) {
      roundRequirements = snapshot.docs
          .map((doc) => RoundRequirement.fromMap(doc.data()))
          .toList();
    });
  }

  void showPanTooltip(PanComponent pan) {
    print('Pan #${pan.index} status:');
    print('  ChiliChip: ${pan.hasChiliChip}');
    print('  Oil:       ${pan.hasOil}');
    print('  Garlic:    ${pan.hasGarlicChip}');

    _tooltipPan = pan;
    _activeTooltip?.removeFromParent();

    _activeTooltip = PanTooltipComponent(pan: pan);
    world.add(_activeTooltip!);
  }

  void showPlateTooltip(PlateComponent plate) {
    print('Plate #${plate.index} status:');

    _tooltipPlate = plate;
    _activeTooltip1?.removeFromParent();

    _activeTooltip1 = PlateTooltipComponent(plate: plate);
    world.add(_activeTooltip1!);
  }

  void closeActiveTooltip() {
    _activeTooltip?.removeFromParent();
    _activeTooltip = null;

    _activeTooltip1?.removeFromParent();
    _activeTooltip1 = null;

    if (_tooltipPan != null) {
      _tooltipPan!.refreshPanSprite();
      _tooltipPan = null;
    }

    if (_tooltipPlate != null) {
      _tooltipPlate!.refreshPlateSprite();
      _tooltipPlate = null;
    }
  }

  void placeIngredientOnPan() {
    final pan = _tooltipPan;

    if (pan == null) {
      print('❌ No pan selected - cannot place ingredient');
      return;
    }

    print('Placing ingredient on pan #${pan.index}');

    switch (placementState) {
      case PlacementState.placingChili:
        if (!pan.hasChiliChip) {
          pan.hasChiliChip = true;
        }
        break;

      case PlacementState.placingOil:
        if (!pan.hasOil) {
          pan.hasOil = true;
        }
        break;

      case PlacementState.placingGarlic:
        if (!pan.hasGarlicChip) {
          pan.hasGarlicChip = true;
        }
        break;

      case PlacementState.placingBelacan:
        if (!pan.hasBelacan) {
          pan.hasBelacan = true;
        }
        break;

      case PlacementState.placingMidin:
        if (!pan.hasMidin) {
          pan.hasMidin = true;
        }
        break;

      case PlacementState.placingSugar:
        if (!pan.hasSugar) {
          pan.hasSugar = true;
        }
        break;

      case PlacementState.placingSalt:
        if (!pan.hasSalt) {
          pan.hasSalt = true;
        }
        break;

      default:
        return;
    }

    // cleanup (safe now)
    placementState = PlacementState.none;
    activeIngredient = null;

    pan.refreshPanSprite();

    _activeTooltip?.removeFromParent();
    _activeTooltip = null;

    _tooltipPan = null;
  }

  void placeIngredientOnPlate() {
    final plate = _tooltipPlate;

    if (plate == null) {
      print('❌ No plate selected - cannot place ingredient');
      return;
    }

    print('Placing ingredient on plate #${plate.index}');

    switch (placementState) {
      case PlacementState.placeCookedMidin:
        if (!plate.hasCookedMidin) {
          plate.hasCookedMidin = true;
        }
        break;

      case PlacementState.placeRice:
        if (!plate.hasRice) {
          plate.hasRice = true;
        }
        break;

      default:
        return;
    }

    // cleanup (safe now)
    placementState = PlacementState.none;
    activeIngredient = null;

    plate.refreshPlateSprite();

    _activeTooltip1?.removeFromParent();
    _activeTooltip1 = null;

    _tooltipPlate = null;
  }

  Future<void> checkRoundCondition() async {
    print("checking");
    if (isRoundFailed || isRoundCompleted) {
      return;
    }

    final requirement = roundRequirements.firstWhere(
          (e) => e.round == currentRound,
      orElse: () => roundRequirements.last,
    );

    // FAIL condition
    if (stats.unsatisfiedNpcCount > requirement.unsatisfiedNpcCount) {

      isRoundFailed = true;

      pauseEngine();

      print('ROUND FAILED');

      overlays.add('RoundFailed');

      return;
    }

    // COMPLETE condition
    if (stats.npcServed >= requirement.npcServed &&
        stats.totalEarned >= requirement.totalEarned) {

      //wait the value of npcServed and totalEarned in Gamestats to update
      await Future.delayed(const Duration(seconds: 2));

      isRoundCompleted = true;

      pauseEngine();

      print('ROUND COMPLETED');

      overlays.add('RoundCompleted');

      currentRound += 1;

      updatePanAvailability();

      print("RoundCompleted currentRound: $currentRound");

      // 🔥 SAVE PROGRESS TO FIRESTORE
      updateUserRoundIfHigher(currentRound);

      if (currentRound <= roundRequirements.length) {
        stats.setRoundRequirement(
          roundRequirements[currentRound - 1],
          currentRound,
        );
      }
    }
  }
}

class GameStats {
  final CookingGame gameRef;
  GameStats(this.gameRef);

  int npcServed = 0;
  double totalEarned = 0;
  int totalItemsServed = 0;
  int unsatisfiedNpcCount = 0;
  int currentRound = 1;

  RoundRequirement? currentRequirement;

  void setRoundRequirement(
      RoundRequirement requirement,
      int round,
      ) {
    currentRequirement = requirement;
    currentRound = round;
  }

  void completeOrder({required double orderValue, required int itemCount,}) {
    npcServed += 1;
    totalEarned += orderValue;
    totalItemsServed += itemCount;
    gameRef.checkRoundCondition();
  }

  void addFailedNpc() {
    unsatisfiedNpcCount += 1;
    gameRef.checkRoundCondition();
  }

  String get displayText {
    final e = currentRequirement;

    if (e == null) {
      return '''
        Round: $currentRound
        Served: $npcServed
        Money: RM ${totalEarned.toStringAsFixed(2)}
        Failed: $unsatisfiedNpcCount
      ''';
    }

    return '''
      Round: ${currentRound}
      Served: $npcServed / ${e.npcServed}
      Money: RM ${totalEarned.toStringAsFixed(2)} / RM ${e.totalEarned.toStringAsFixed(2)}
      Failed: $unsatisfiedNpcCount / ${e.unsatisfiedNpcCount}
    ''';
  }
}