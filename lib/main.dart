import 'package:flutter/material.dart';

import 'theme/app_theme.dart';

import 'screens/signin_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/create_trip_screen.dart';
import 'screens/trip_details_screen.dart';
import 'screens/itinerary_screen.dart';
import 'screens/checklist_screen.dart';
import 'screens/packing_list_screen.dart';
import 'screens/profile_screen.dart';

void main() {
  runApp(const TropicaGuide());
}

class TropicaGuide extends StatelessWidget {
  const TropicaGuide({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TropicaGuide',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,

      initialRoute: '/',

      routes: {
        '/': (context) => const SignInScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/createTrip': (context) => const CreateTripScreen(),
        '/itinerary': (context) => const ItineraryScreen(),
        '/checklist': (context) => const ChecklistScreen(),
        '/packing': (context) => const PackingListScreen(),
        '/profile': (context) => const ProfileScreen(),
      },

      onGenerateRoute: (settings) {
        if (settings.name == '/tripDetails') {
          final tripTitle = settings.arguments as String? ?? 'My Trip';

          return MaterialPageRoute(
            builder: (context) => TripDetailsScreen(tripTitle: tripTitle),
          );
        }

        return null;
      },
    );
  }
}
