import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/doctor.dart';
import '../models/appointment.dart';
import '../providers/appointment_provider.dart';

class BookingScreen extends StatefulWidget {
  final Doctor doctor;

  const BookingScreen({super.key, required this.doctor});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _selectedDate;
  bool _isChecking = false;

  DateTime _findFirstAvailableDate() {
    DateTime date = DateTime.now();
   
    for (int i = 0; i < 30; i++) {
      final dayName = DateFormat('EEEE').format(date);
      final matches = widget.doctor.availableDays.any(
        (day) => day.trim().toLowerCase() == dayName.toLowerCase(),
      );
      if (matches) return date;
      date = date.add(const Duration(days: 1));
    }
   
    return DateTime.now();
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _findFirstAvailableDate(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      selectableDayPredicate: (date) {
        final dayName = DateFormat('EEEE').format(date); // e.g. "Monday"
        return widget.doctor.availableDays.any(
          (day) => day.trim().toLowerCase() == dayName.toLowerCase(),
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  Future<void> _submitBooking() async {
    // Check form is valid and date is picked
    if (!_formKey.currentState!.validate() || _selectedDate == null) {
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a date')),
        );
      }
      return;
    }

    setState(() => _isChecking = true);

    final provider = context.read<AppointmentProvider>();
    final dateString = DateFormat('yyyy-MM-dd').format(_selectedDate!);
    final dayName = DateFormat('EEEE').format(_selectedDate!);

    // Check how many slots are already booked on this date
    final bookedCount = await provider.getBookedSlotsCount(
      widget.doctor.id,
      dateString,
    );

    setState(() => _isChecking = false);

    // If slots are full, show message and stop
    if (bookedCount >= widget.doctor.maxSlotsPerDay) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sorry, this date is fully booked. Please choose another date.')),
        );
      }
      return;
    }

    // Slots available -> create the appointment
    final appointment = Appointment(
      id: '', // Firestore will generate this
      doctorId: widget.doctor.id,
      doctorName: widget.doctor.name,
      patientName: _nameController.text.trim(),
      patientPhone: _phoneController.text.trim(),
      date: dateString,
      day: dayName,
    );

    await provider.bookAppointment(appointment);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment booked successfully!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Book with ${widget.doctor.name}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Your Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                ),
                // validator: (value) {
                //   if (value == null || value.trim().isEmpty) {
                //     return 'Please enter your phone number';
                //   }
                //   return null;
                // },
//
validator: (value) {
  if (value == null || value.trim().isEmpty) {
    return 'Please enter your phone number';
  }
  if (value.trim().length != 11) {
    return 'Phone number must be exactly 11 digits';
  }
  if (!RegExp(r'^[0-9]+$').hasMatch(value.trim())) {
    return 'Phone number must contain numbers only';
  }
  return null;
},


                
              ),
              const SizedBox(height: 16),

              // Date picker row
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _selectedDate == null
                          ? 'No date selected'
                          : 'Date: ${DateFormat('yyyy-MM-dd, EEEE').format(_selectedDate!)}',
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _pickDate,
                    child: const Text('Pick Date'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Text(
                'Doctor available on: ${widget.doctor.availableDays.join(', ')}',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isChecking ? null : _submitBooking,
                  child: _isChecking
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text('Confirm Booking', style: TextStyle(fontSize: 16)),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}