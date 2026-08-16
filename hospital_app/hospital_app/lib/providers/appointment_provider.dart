import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/appointment.dart';

class AppointmentProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Loading state for showing spinners
  bool isLoading = false;

  // Check how many appointments already exist for this doctor on this date
  Future<int> getBookedSlotsCount(String doctorId, String date) async {
    final result = await _db
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .where('date', isEqualTo: date)
        .get();

    return result.docs.length;
  }

  // Book an appointment (only call this after checking slots are available)
  Future<void> bookAppointment(Appointment appointment) async {
    isLoading = true;
    

    await _db.collection('appointments').add(appointment.toMap());

    isLoading = false;
    
  }

  // Get all appointments for a specific patient (by phone number)
  Future<List<Appointment>> getAppointmentsByPhone(String phone) async {
    final result = await _db
        .collection('appointments')
        .where('patientPhone', isEqualTo: phone)
        .get();

    return result.docs.map((doc) {
      return Appointment.fromMap(doc.id, doc.data());
    }).toList();
  }
}