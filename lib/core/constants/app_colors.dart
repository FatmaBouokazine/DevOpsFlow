import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand / Primary
  static const Color primary = Color(0xFF6366F1); // Indigo / Electric
  static const Color primaryDark = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color accent = Color(0xFF38BDF8); // Electric Sky

  // Dark Theme Palette (DevOps inspired: GitHub / GitLab / Vercel)
  static const Color darkBackground = Color(0xFF0D1117);
  static const Color darkSurface = Color(0xFF161B22);
  static const Color darkCard = Color(0xFF21262D);
  static const Color darkBorder = Color(0xFF30363D);
  static const Color darkTextPrimary = Color(0xFFF0F6FC);
  static const Color darkTextSecondary = Color(0xFF8B949E);
  static const Color darkTextMuted = Color(0xFF6E7681);

  // Light Theme Palette
  static const Color lightBackground = Color(0xFFF6F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFD0D7DE);
  static const Color lightTextPrimary = Color(0xFF1F2328);
  static const Color lightTextSecondary = Color(0xFF656D76);
  static const Color lightTextMuted = Color(0xFF8C959F);

  // DevOps Status Colors
  static const Color success = Color(0xFF238636); // Green for successful
  static const Color successLight = Color(0xFF2EA043);
  static const Color successBg = Color(0x1F2EA043);

  static const Color failed = Color(0xFFDA3633); // Red for failed
  static const Color failedLight = Color(0xFFF85149);
  static const Color failedBg = Color(0x1FF85149);

  static const Color running = Color(0xFFD29922); // Orange/Amber for running
  static const Color runningLight = Color(0xFFF59E0B);
  static const Color runningBg = Color(0x1FF59E0B);

  static const Color pending = Color(0xFF38BDF8); // Blue/Sky for pending
  static const Color pendingBg = Color(0x1F38BDF8);

  static const Color cancelled = Color(0xFF6E7681); // Muted grey
  static const Color cancelledBg = Color(0x1F6E7681);

  // Deployments (Purple)
  static const Color deployment = Color(0xFF8957E5); // Purple for deployments
  static const Color deploymentLight = Color(0xFFBC8CFF);
  static const Color deploymentBg = Color(0x1F8957E5);

  // Charts & Accents
  static const Color chartIndigo = Color(0xFF6366F1);
  static const Color chartGreen = Color(0xFF2EA043);
  static const Color chartOrange = Color(0xFFF59E0B);
  static const Color chartPurple = Color(0xFFA371F7);
}
