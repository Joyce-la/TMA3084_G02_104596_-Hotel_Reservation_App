import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'services/reservation_repository.dart';
import 'services/reservation_service.dart';
import 'gemini/gemini_assistant_page.dart';
import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';
import 'map/hotel_map_page.dart';

class BookingFormPage extends StatefulWidget {
  final ReservationRepository? reservationRepository;

  const BookingFormPage({
    super.key,
    this.reservationRepository,
  });

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<Offset> _entranceOffset;
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;

  double _guests = 2;
  RoomPreference _room = RoomPreference.doubleRoom;

  bool _breakfast = false;
  bool _accepted = false;

  String? _dateError;
  String? _policyError;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _entranceOffset =
        Tween<Offset>(begin: const Offset(0, .06), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: Curves.easeOutCubic,
          ),
        );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  // Select check-in date
  Future<void> _pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (!mounted || picked == null) return;

    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

  // Validate and submit booking
  Future<void> _submit() async {
    final formIsValid = _formKey.currentState!.validate();

    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);

    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });

    if (!formIsValid || dateError != null || policyError != null) {
      return;
    }

    final guest = _nameController.text.trim();

    final checkInText = MaterialLocalizations.of(context)
        .formatShortDate(_checkIn!);

    try {
      final roomTypeText = switch (_room) {
        RoomPreference.single => 'Single',
        RoomPreference.doubleRoom => 'Double',
        RoomPreference.family => 'Family',
      };

      final reservationId =
          await (widget.reservationRepository ?? ReservationService())
            .createReservation(
          guestName: guest,
          phoneNumber: _phoneController.text.trim(),
          checkIn: _checkIn!,
          guests: _guests.round(),
          roomType: roomTypeText,
          breakfast: _breakfast,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reservation saved successfully!'),
        ),
      );

      debugPrint('Reservation ID: $reservationId');
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save reservation: $e'),
        ),
      );

      return;
    }

    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
          guestName: guest,
        ),
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Are you sure you want to log out?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to logout. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final errorStyle = TextStyle(
      color: Theme.of(context).colorScheme.error,
      fontSize: 12,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Room'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const GeminiAssistantPage(),
                ),
              );
            },
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'Gemini AI Assistant',
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
          IconButton(
            tooltip: 'Hotel Location Map',
            icon: const Icon(Icons.map_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HotelMapPage(),
                ),
              );
            },
          ),
        ],
      ),

      body: FadeTransition(
        opacity: _entranceController,
        child: SlideTransition(
          position: _entranceOffset,
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.only(bottom: 22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF176B67), Color(0xFF278A7D)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.waves, color: Colors.white, size: 28),
                        SizedBox(height: 12),
                        Text(
                          'Your stay, thoughtfully planned',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'A few details and your getaway is set.',
                          style: TextStyle(color: Color(0xFFD7F0E9)),
                        ),
                      ],
                    ),
                  ),

                  // Guest name
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Guest name',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: validateName,
                  ),

                  const SizedBox(height: 16),

                  // Phone number
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone number',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone),
                    ),
                    validator: validatePhone,
                  ),

                  const SizedBox(height: 20),

                  // Check-in date
                  const Text(
                    'Check-in date',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 8),

                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      _checkIn == null
                          ? 'Choose check-in date'
                          : MaterialLocalizations.of(context)
                                .formatShortDate(_checkIn!),
                    ),
                  ),

                  if (_dateError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, left: 12),
                      child: Text(_dateError!, style: errorStyle),
                    ),

                  const SizedBox(height: 20),

                  // Number of guests
                  Text(
                    'Guests: ${_guests.round()}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  Slider(
                    value: _guests,
                    min: 1,
                    max: 6,
                    divisions: 5,
                    label: _guests.round().toString(),
                    onChanged: (value) {
                      setState(() {
                        _guests = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  // Room preference
                  const Text(
                    'Room type',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 10),

                  SegmentedButton<RoomPreference>(
                    segments: const [
                      ButtonSegment(
                        value: RoomPreference.single,
                        label: Text('Single'),
                        icon: Icon(Icons.single_bed),
                      ),
                      ButtonSegment(
                        value: RoomPreference.doubleRoom,
                        label: Text('Double'),
                        icon: Icon(Icons.king_bed),
                      ),
                      ButtonSegment(
                        value: RoomPreference.family,
                        label: Text('Family'),
                        icon: Icon(Icons.family_restroom),
                      ),
                    ],

                    selected: <RoomPreference>{_room},

                    onSelectionChanged: (selection) {
                      setState(() {
                        _room = selection.first;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  // Breakfast option
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Include breakfast'),
                    secondary: const Icon(Icons.free_breakfast),
                    value: _breakfast,
                    onChanged: (value) {
                      setState(() {
                        _breakfast = value;
                      });
                    },
                  ),

                  const Divider(),

                  // Hotel policy
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('I accept the hotel policy'),
                    value: _accepted,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (value) {
                      setState(() {
                        _accepted = value ?? false;
                        _policyError = null;
                      });
                    },
                  ),

                  if (_policyError != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Text(_policyError!, style: errorStyle),
                    ),

                  const SizedBox(height: 20),

                  // Reserve button
                  FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Reserve'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
