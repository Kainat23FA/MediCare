// my second changes

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../models/doctor.dart';
import '../providers/theme_provider.dart';
import 'doctor_detail_screen.dart';
import 'my_appointments_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Text typed in the search box
  String _searchQuery = '';

  // Currently selected specialty filter ("All" = no filter)
  String _selectedSpecialty = 'All';

  // List of specialty options for the dropdown
  final List<String> _specialties = [
    'All',
    'Cardiologist',
    'Neurologist',
    'Dermatologist',
    'Pediatrician',
    'Orthopedic',
    'General Physician',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MediCare App'),
      ),
      // Theme toggle floating button
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.read<ThemeProvider>().toggleTheme();
        },
        child: Icon(
          context.watch<ThemeProvider>().isDarkMode
              ? Icons.light_mode
              : Icons.dark_mode,
        ),
      ),
      body: Column(
        children: [
          // Welcome Message Container
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.local_hospital,
                      size: 70,
                      color: Colors.blue,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Welcome to MediCare',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Find the right doctor and book your appointment easily.',
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 14),

                // Prominent "My Appointments" button
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyAppointmentsScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: const Text('View My Appointments'),
                ),
              ],
            ),
          ),

          // ---- Search bar ----
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search doctor by name',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),

          // ---- Specialty dropdown ----
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text('Specialty: '),
                const SizedBox(width:8),
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedSpecialty,
                    items: _specialties.map((specialty) {
                      return DropdownMenuItem(
                        value: specialty,
                        child: Text(specialty),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedSpecialty = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // ---- Doctor list ----
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('doctors').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No doctors found'));
                }

                // Convert Firestore documents into Doctor objects
                var doctors = snapshot.data!.docs.map((doc) {
                  return Doctor.fromMap(
                    doc.id,
                    doc.data() as Map<String, dynamic>,
                  );
                }).toList();

                // Apply specialty filter
                if (_selectedSpecialty != 'All') {
                  doctors = doctors
                      .where((doctor) => doctor.specialty == _selectedSpecialty)
                      .toList();
                }

                // Apply search filter (by name)
                if (_searchQuery.isNotEmpty) {
                  doctors = doctors
                      .where((doctor) =>
                          doctor.name.toLowerCase().contains(_searchQuery))
                      .toList();
                }

                if (doctors.isEmpty) {
                  return const Center(child: Text('No doctors match your search'));
                }

                return ListView.builder(
                  itemCount: doctors.length,
                  itemBuilder: (context, index) {
                    final doctor = doctors[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading: Hero(
                          tag: doctor.id,
                          child: ClipOval(
                            child: Image.network(
                              doctor.imageUrl,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return const SizedBox(
                                  width: 56,
                                  height: 56,
                                  child: Center(
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 56,
                                  height: 56,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.person, color: Colors.grey),
                                );
                              },
                            ),
                          ),
                        ),
                        title: Text(doctor.name),
                        subtitle: Text(doctor.specialty),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DoctorDetailScreen(doctor: doctor),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}