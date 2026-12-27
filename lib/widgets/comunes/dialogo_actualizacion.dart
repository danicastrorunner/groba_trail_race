import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/colores.dart';
import '../../utils/extensions.dart';

class DialogoActualizacion extends StatelessWidget {
  final String versionActual;
  final String nuevaVersion;
  final String urlDescarga;
  final String notas;
  final bool obligatoria;

  const DialogoActualizacion({
    super.key,
    required this.versionActual,
    required this.nuevaVersion,
    required this.urlDescarga,
    this.notas = '',
    this.obligatoria = false,
  });

  Future _descargarApk(BuildContext context) async {
    final limpia = urlDescarga.trim();
    final uri = Uri.tryParse(limpia);

    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.enlaceDescargaNoValido)),
      );
      return;
    }

    final lanzado =
        await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!lanzado && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.noSePudoAbrirEnlaceDescarga)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !obligatoria,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Icon(Icons.system_update, color: Colores.principal),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.l10n.nuevaVersionDisponible,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 19),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.actualizacionListaDescargar(
                nuevaVersion,
                versionActual,
              ),
              style: const TextStyle(fontSize: 14),
            ),
            if (notas.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  notas.trim(),
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (!obligatoria)
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.masTarde),
            ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colores.principal,
              foregroundColor: Colors.white,
            ),
            onPressed: () => _descargarApk(context),
            icon: const Icon(Icons.download),
            label: Text(context.l10n.descargarApk),
          ),
        ],
      ),
    );
  }
}