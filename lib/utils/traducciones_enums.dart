import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../enums/categoria_trail.dart';

extension CategoriaTrailLocalization on CategoriaTrail {
  String nombreTraducido(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (this) {
      case CategoriaTrail.kilometroVertical:
        return l10n.filtroKilometroVertical;
      case CategoriaTrail.trailCorto:
        return l10n.filtroTrailCorto;
      case CategoriaTrail.trailMedio:
        return l10n.filtroTrailMedio;
      case CategoriaTrail.maratonMontana:
        return l10n.filtroMaratonMontana;
      case CategoriaTrail.trailLargo:
        return l10n.filtroTrailLargo;
      case CategoriaTrail.ultraMedium:
        return l10n.filtroUltraMedium;
      case CategoriaTrail.ultraLong:
        return l10n.filtroUltraLong;
      case CategoriaTrail.ultraXL:
        return l10n.filtroUltraXL;
    }
  }
}