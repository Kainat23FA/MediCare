import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/appointment.dart';
import '../providers/appointment_provider.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  final _phoneController = TextEditingController();

  List<Appointment>? _appointments; // null = not searched yet
  bool _isLoading = false;

  Future<void> _searchAppointments() async {
    final phone = _phoneController.text.trim();

    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your phone number')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final provider = context.read<AppointmentProvider>();
    final results = await provider.getAppointmentsByPhone(phone);

    setState(() {
      _appointments = results;
      _isLoading = false;
    });
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Appointments'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search form
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Enter your phone number',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _searchAppointments,
                  child: const Text('Search'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Results area
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_appointments == null)
              const Expanded(
                child: Center(child: Text('Enter your phone number to see your appointments')),
              )
            else if (_appointments!.isEmpty)
              const Expanded(
                child: Center(child: Text('No appointments found')),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _appointments!.length,
                  itemBuilder: (context, index) {
                    final appt = _appointments![index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(Icons.medical_services),
                        title: Text(appt.doctorName),
                        subtitle: Text('Patient: ${appt.patientName}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(appt.date),
                            Text(appt.day, style: const TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
