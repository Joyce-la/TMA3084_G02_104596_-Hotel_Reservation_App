import 'package:material_ui/material_ui.dart';

import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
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
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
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
  void _submit() {
    final formIsValid = _formKey.currentState!.validate();

    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);

    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });

    if (!formIsValid ||
        dateError != null ||
        policyError != null) {
      return;
    }

    final guest = _nameController.text.trim();

    final checkInText =
        MaterialLocalizations.of(context)
            .formatShortDate(_checkIn!);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Booking saved for $guest'),
      ),
    );

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
        ),
      ),
    );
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
      ),

      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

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
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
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
                  padding: const EdgeInsets.only(
                    top: 6,
                    left: 12,
                  ),
                  child: Text(
                    _dateError!,
                    style: errorStyle,
                  ),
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
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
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
                title: const Text(
                  'I accept the hotel policy',
                ),
                value: _accepted,
                controlAffinity:
                    ListTileControlAffinity.leading,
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
                  child: Text(
                    _policyError!,
                    style: errorStyle,
                  ),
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
    );
  }
}
