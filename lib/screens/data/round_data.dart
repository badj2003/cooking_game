class RoundRequirement {
  final int round;
  final int npcServed;
  final double totalEarned;
  final int unsatisfiedNpcCount;

  RoundRequirement({
    required this.round,
    required this.npcServed,
    required this.totalEarned,
    required this.unsatisfiedNpcCount,
  });

  factory RoundRequirement.fromMap(Map<String, dynamic> map) {
    return RoundRequirement(
      round: map['round'],
      npcServed: map['npcServed'],
      totalEarned: (map['totalEarned'] as num).toDouble(),
      unsatisfiedNpcCount: map['unsatisfiedNpcCount'],
    );
  }
}