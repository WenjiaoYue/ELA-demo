// lib/models/user_profile.dart

class UserProfile {
  final int? id;
  final int age;
  final String education;
  final String goal; // 学习目标
  final String learningRoute; // 学习路线内容
  final String proficiencyLevel; // 当前推测的水平（如 A2, B1 等）

  UserProfile({
    this.id,
    required this.age,
    required this.education,
    required this.goal,
    this.learningRoute = '',
    this.proficiencyLevel = 'Beginner',
  });

  // Convert a Dog into a Map. The keys must correspond to the names of the
  // columns in the database.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'age': age,
      'education': education,
      'goal': goal,
      'learningRoute': learningRoute,
      'proficiencyLevel': proficiencyLevel,
    };
  }

  // Implement toString to make it easier to see information about each user when using the print command.
  @override
  String toString() {
    return 'UserProfile(id: $id, age: $age, education: $education, goal: $goal, level: $proficiencyLevel)';
  }
}