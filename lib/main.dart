
// I, FatmaALZahraa Mohamed Abdou (22P0195), did this exam alone, without help from other students, 
// and used AI only as allowed in section 8.1 and declared in my AI chat history. 
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'app.dart';
import 'services/firebase_auth_service.dart';
import 'services/http_doctor_api.dart';
import 'data/sqflite_appointment_store.dart';

void main() async {
  // Ensure that Flutter bindings are initialized before calling any asynchronous code.
  WidgetsFlutterBinding.ensureInitialized();
// Initialize Firebase with the default options for the current platform.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
// Run the MediBookApp with the specified services for authentication, API access, and appointment storage.
  runApp(
    MediBookApp(
      auth: FirebaseAuthService(),
      api: HttpDoctorApi(),
      store: SqfliteAppointmentStore(),
    ),
  );
}
