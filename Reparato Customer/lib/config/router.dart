import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/customer/customer_home_screen.dart';
import '../screens/customer/professional_list_screen.dart';
import '../screens/customer/professional_profile_screen.dart';
import '../screens/customer/booking_confirmation_screen.dart';
import '../screens/shared/profile_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/auth/welcome_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/service_model.dart';
import '../models/user_model.dart';
import '../models/booking_model.dart';
import '../screens/shared/chat_screen.dart';

final AppRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final loggedIn = FirebaseAuth.instance.currentUser != null;
    final isAuthPath =
        state.matchedLocation == '/onboarding' ||
        state.matchedLocation == '/welcome' ||
        state.matchedLocation == '/login' ||
        state.matchedLocation == '/signup';

    if (!loggedIn && !isAuthPath) {
      return '/welcome';
    }

    // If logged in and on auth path, go to home
    if (loggedIn && isAuthPath) {
      return '/';
    }

    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (context, state) => const CustomerHomeScreen()),
    GoRoute(
      path: '/professionals',
      builder: (context, state) {
        final extra = state.extra;
        if (extra is ServiceCategory) {
          return ProfessionalListScreen(category: extra);
        }
        return const Scaffold(
          body: Center(child: Text('Category data missing')),
        );
      },
    ),
    GoRoute(
      path: '/professional-profile',
      builder: (context, state) {
        final extra = state.extra;
        if (extra is AppUser) {
          return ProfessionalProfileScreen(professional: extra);
        }
        return const Scaffold(
          body: Center(child: Text('Professional data missing')),
        );
      },
    ),
    GoRoute(
      path: '/booking-confirmation',
      builder: (context, state) {
        final extra = state.extra;
        if (extra is AppUser) {
          return BookingConfirmationScreen(professional: extra);
        }
        return const Scaffold(
          body: Center(child: Text('Professional data missing')),
        );
      },
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/welcome',
      builder: (context, state) => const WelcomeScreen(),
    ),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (context, state) => const SignUpScreen()),
    GoRoute(
      path: '/chat',
      builder: (context, state) {
        final extra = state.extra;
        if (extra is Booking) {
          return ChatScreen(booking: extra);
        }
        return const Scaffold(
          body: Center(child: Text('Datos del chat no encontrados')),
        );
      },
    ),
  ],
);
