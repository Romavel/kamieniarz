import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Base palette
  static const Color background = Color(0xFFF4EFE7);
  static const Color backgroundAlt = Color(0xFFE9E3D9);
  static const Color darkPanel = Color(0xFF2E2C28);
  static const Color darkPanelLight = Color(0xFF3C3934);
  static const Color darkBorder = Color(0xFF46423B);
  static const Color accent = Color(0xFFA9854E);
  static const Color accentLight = Color(0xFFB89A63);
  static const Color accentBg = Color(0xFFEFE6D3);
  static const Color textPrimary = Color(0xFF2A2926);
  static const Color textSecondary = Color(0xFF57544E);
  static const Color textMuted = Color(0xFF8B877E);
  static const Color textPlaceholder = Color(0xFFA39E93);
  static const Color border = Color(0xFFECE4D7);
  static const Color borderLight = Color(0xFFE0D9CC);
  static const Color cardBg = Color(0xFFFCFAF6);
  static const Color warmWhite = Color(0xFFFFFDF9);
  static const Color chipBg = Color(0xFFF1EBDF);
  static const Color chipBorder = Color(0xFFE6DECF);

  // Status: Zaakceptowana (accepted)
  static const Color statusAcceptedBg = Color(0xFFEAF2E8);
  static const Color statusAcceptedFg = Color(0xFF3D6B35);
  static const Color statusAcceptedDot = Color(0xFF5E9B52);

  // Status: Oczekuje (pending)
  static const Color statusPendingBg = Color(0xFFFFF8E6);
  static const Color statusPendingFg = Color(0xFF7A5C1A);
  static const Color statusPendingDot = Color(0xFFD4A020);

  // Status: Wysłana (sent)
  static const Color statusSentBg = Color(0xFFE8F0FA);
  static const Color statusSentFg = Color(0xFF2A527A);
  static const Color statusSentDot = Color(0xFF4A7EC0);

  // Status: Odrzucona (rejected)
  static const Color statusRejectedBg = Color(0xFFFAEAEA);
  static const Color statusRejectedFg = Color(0xFF7A2A2A);
  static const Color statusRejectedDot = Color(0xFFC04A4A);

  // Status: Szkic (draft)
  static const Color statusDraftBg = Color(0xFFF0EFEC);
  static const Color statusDraftFg = Color(0xFF57544E);
  static const Color statusDraftDot = Color(0xFF8B877E);

  // Category: Nagrobek
  static const Color catNagrobkBg = Color(0xFFECE8F5);
  static const Color catNagrobkFg = Color(0xFF4A3A7A);

  // Category: Parapety
  static const Color catParapetyBg = Color(0xFFE8F5F0);
  static const Color catParapetyFg = Color(0xFF2A6050);

  // Category: Blaty
  static const Color catBlatyBg = Color(0xFFF5EDE8);
  static const Color catBlatyFg = Color(0xFF7A4A2A);

  // Category: Inne
  static const Color catInneBg = Color(0xFFF0EFEC);
  static const Color catInneFg = Color(0xFF57544E);

  // Material category: Granit
  static const Color matGranitBg = Color(0xFFECECF0);
  static const Color matGranitFg = Color(0xFF3A3A5A);

  // Material category: Marmur
  static const Color matMarmurBg = Color(0xFFF5F0EA);
  static const Color matMarmurFg = Color(0xFF5A4A2A);

  // Material category: Konglomerat
  static const Color matKonglomeratBg = Color(0xFFEAF0F5);
  static const Color matKonglomeratFg = Color(0xFF2A4A5A);

  // Monument type: Pojedynczy
  static const Color typePojBg = Color(0xFFECE8F5);
  static const Color typePojFg = Color(0xFF4A3A7A);

  // Monument type: Podwójny
  static const Color typePodBg = Color(0xFFE8EDF5);
  static const Color typePodFg = Color(0xFF2A3A6A);

  // Monument type: Urnowy
  static const Color typeUrnBg = Color(0xFFF5EDE8);
  static const Color typeUrnFg = Color(0xFF7A4A2A);

  // Monument type: Dziecięcy
  static const Color typeDzieBg = Color(0xFFEAF5F0);
  static const Color typeDzieFg = Color(0xFF2A6050);

  // Toggle
  static const Color toggleOn = Color(0xFF5E7C56);
  static const Color toggleOff = Color(0xFF46423B);

  // Helper methods
  static Color statusBg(String status) {
    switch (status) {
      case 'Zaakceptowana':
        return statusAcceptedBg;
      case 'Oczekuje':
        return statusPendingBg;
      case 'Wysłana':
        return statusSentBg;
      case 'Odrzucona':
        return statusRejectedBg;
      case 'Szkic':
      default:
        return statusDraftBg;
    }
  }

  static Color statusFg(String status) {
    switch (status) {
      case 'Zaakceptowana':
        return statusAcceptedFg;
      case 'Oczekuje':
        return statusPendingFg;
      case 'Wysłana':
        return statusSentFg;
      case 'Odrzucona':
        return statusRejectedFg;
      case 'Szkic':
      default:
        return statusDraftFg;
    }
  }

  static Color statusDot(String status) {
    switch (status) {
      case 'Zaakceptowana':
        return statusAcceptedDot;
      case 'Oczekuje':
        return statusPendingDot;
      case 'Wysłana':
        return statusSentDot;
      case 'Odrzucona':
        return statusRejectedDot;
      case 'Szkic':
      default:
        return statusDraftDot;
    }
  }

  static Color catBg(String cat) {
    switch (cat) {
      case 'Nagrobek':
        return catNagrobkBg;
      case 'Parapety':
        return catParapetyBg;
      case 'Blaty':
        return catBlatyBg;
      case 'Inne':
      default:
        return catInneBg;
    }
  }

  static Color catFg(String cat) {
    switch (cat) {
      case 'Nagrobek':
        return catNagrobkFg;
      case 'Parapety':
        return catParapetyFg;
      case 'Blaty':
        return catBlatyFg;
      case 'Inne':
      default:
        return catInneFg;
    }
  }

  static Color matCatBg(String cat) {
    switch (cat) {
      case 'Granit':
        return matGranitBg;
      case 'Marmur':
        return matMarmurBg;
      case 'Konglomerat':
        return matKonglomeratBg;
      default:
        return chipBg;
    }
  }

  static Color matCatFg(String cat) {
    switch (cat) {
      case 'Granit':
        return matGranitFg;
      case 'Marmur':
        return matMarmurFg;
      case 'Konglomerat':
        return matKonglomeratFg;
      default:
        return textSecondary;
    }
  }

  static Color monTypeBg(String type) {
    switch (type) {
      case 'Pojedynczy':
        return typePojBg;
      case 'Podwójny':
        return typePodBg;
      case 'Urnowy':
        return typeUrnBg;
      case 'Dziecięcy':
        return typeDzieBg;
      default:
        return chipBg;
    }
  }

  static Color monTypeFg(String type) {
    switch (type) {
      case 'Pojedynczy':
        return typePojFg;
      case 'Podwójny':
        return typePodFg;
      case 'Urnowy':
        return typeUrnFg;
      case 'Dziecięcy':
        return typeDzieFg;
      default:
        return textSecondary;
    }
  }
}
