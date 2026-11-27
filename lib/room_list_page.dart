import 'package:material_ui/material_ui.dart';

import 'room_type.dart';

class RoomListPage extends StatefulWidget {
  const RoomListPage({
    super.key,
    required this.preferred,
    required this.guests,
    required this.checkIn,
    this.guestName = '',
  });

  final RoomPreference preferred;
  final int guests;
  final String checkIn;
  final String guestName;

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  late final List<RoomType> _rooms;

  @override
  void initState() {
    super.initState();
    _rooms = buildRooms(widget.preferred);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Room')),

      body: Column(
        children: [
          if (widget.guestName.isNotEmpty)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: .75, end: 1),
              duration: const Duration(milliseconds: 550),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) => Transform.scale(
                scale: scale,
                child: Opacity(opacity: scale.clamp(0, 1), child: child),
              ),
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2F3E9),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      color: Color(0xFF176B67),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Booking confirmed for ${widget.guestName}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF173D3A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Card(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE2F3E9),
                child: Icon(Icons.calendar_month, color: Color(0xFF176B67)),
              ),
              title: Text(
                'Check-in ${widget.checkIn}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text('${widget.guests} guests'),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: ExpansionPanelList(
                elevation: 0,
                expandedHeaderPadding: EdgeInsets.zero,
                materialGapSize: 10,
                expansionCallback: (int index, bool isExpanded) {
                  setState(() {
                    _rooms[index].isExpanded = !_rooms[index].isExpanded;
                  });
                },

                children: _rooms.map<ExpansionPanel>((RoomType room) {
                  return ExpansionPanel(
                    isExpanded: room.isExpanded,
                    canTapOnHeader: true,

                    headerBuilder: (BuildContext context, bool isExpanded) {
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: room.isExpanded
                              ? const Color(0xFF176B67)
                              : const Color(0xFFE8EFEB),
                          child: Icon(
                            room.icon,
                            color: room.isExpanded
                                ? Colors.white
                                : const Color(0xFF176B67),
                          ),
                        ),
                        title: Text(
                          room.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        trailing: room.preference == widget.preferred
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE2F3E9),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'PREFERRED',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF176B67),
                                  ),
                                ),
                              )
                            : null,
                      );
                    },

                    body: room.isExpanded
                        ? Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(72, 0, 20, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  room.description,
                                  style: const TextStyle(height: 1.45),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: room.imagePaths.map((imagePath) {
                                    return Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          right:
                                              imagePath == room.imagePaths.first
                                              ? 8
                                              : 0,
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          child: Image.asset(
                                            imagePath,
                                            height: 116,
                                            fit: BoxFit.cover,
                                            cacheWidth: 600,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
