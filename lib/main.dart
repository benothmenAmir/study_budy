import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:study_budy_exam/app.dart';
import 'package:study_budy_exam/core/di/injection.dart';
import 'package:study_budy_exam/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initDependencies();
  runApp(const StudyBuddyApp());
}
