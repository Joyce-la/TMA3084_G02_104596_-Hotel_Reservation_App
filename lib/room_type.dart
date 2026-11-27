import 'package:material_ui/material_ui.dart';

enum RoomPreference { single, doubleRoom, family }

class RoomType {
  RoomType({
    required this.preference,
    required this.name,
    required this.icon,
    required this.description,
    required this.imagePaths,
    this.isExpanded = false,
  });

  final RoomPreference preference;
  final String name;
  final IconData icon;
  final String description;
  final List<String> imagePaths;
  bool isExpanded;
}

List<RoomType> buildRooms(RoomPreference preferred) {
  return [
    RoomType(
      preference: RoomPreference.single,
      name: 'Single Room',
      icon: Icons.single_bed,
      description: 'One guest, one single bed.',
      imagePaths: const [
        'assets/images/single_room_1.jpg',
        'assets/images/single_room_2.jpg',
      ],
      isExpanded: preferred == RoomPreference.single,
    ),
    RoomType(
      preference: RoomPreference.doubleRoom,
      name: 'Double Room',
      icon: Icons.king_bed,
      description: 'Two guests, one double bed. RM 180 per night.',
      imagePaths: const [
        'assets/images/double_room_1.jpg',
        'assets/images/double_room_2.jpg',
      ],
      isExpanded: preferred == RoomPreference.doubleRoom,
    ),
    RoomType(
      preference: RoomPreference.family,
      name: 'Family Room',
      icon: Icons.family_restroom,
      description: 'Four guests, two beds, living area. RM 260 per night.',
      imagePaths: const [
        'assets/images/family_room_1.jpg',
        'assets/images/family_room_2.jpg',
      ],
      isExpanded: preferred == RoomPreference.family,
    ),
  ];
}
