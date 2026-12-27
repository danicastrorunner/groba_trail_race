import 'package:flutter/material.dart';

import '../../config/colores.dart';
import '../../utils/extensions.dart';

class FormularioModalidad extends StatelessWidget {
  final TextEditingController nombreController;
  final int? kilometrosSeleccionados;
  final int? desnivelSeleccionado;
  final List<int> listaKilometros;
  final List<int> listaDesniveles;
  final ValueChanged<int?> onKilometrosChanged;
  final ValueChanged<int?> onDesnivelChanged;
  final VoidCallback onGuardar;

  const FormularioModalidad({
    super.key,
    required this.nombreController,
    required this.kilometrosSeleccionados,
    required this.desnivelSeleccionado,
    required this.listaKilometros,
    required this.listaDesniveles,
    required this.onKilometrosChanged,
    required this.onDesnivelChanged,
    required this.onGuardar,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;

    return Column(
      children: [
        TextFormField(
          controller: nombreController,
          style: TextStyle(color: colorTexto),
          decoration: InputDecoration(
            labelText: context.l10n.nombreModalidadOpcional,
            labelStyle: TextStyle(color: colorTexto.withValues(alpha: 0.8)),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colorTexto.withValues(alpha: 0.5)),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colorTexto, width: 2),
            ),
            errorStyle: const TextStyle(
                color: Color(0xFFB71C1C),
                fontSize: 13,
                fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 15),

        DropdownButtonFormField<int>(
          value: kilometrosSeleccionados,
          style: TextStyle(color: colorTexto),
          decoration: InputDecoration(
            labelText: context.l10n.kilometros,
            labelStyle: TextStyle(color: colorTexto.withValues(alpha: 0.8)),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colorTexto.withValues(alpha: 0.5)),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colorTexto, width: 2),
            ),
            errorStyle: const TextStyle(
                color: Color(0xFFB71C1C),
                fontSize: 13,
                fontWeight: FontWeight.bold),
          ),
          dropdownColor: Theme.of(context).colorScheme.surface,
          items: listaKilometros.map((km) {
            return DropdownMenuItem<int>(
              value: km,
              child: Text(
                '$km km',
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface),
              ),
            );
          }).toList(),
          onChanged: onKilometrosChanged,
          validator: (value) =>
              value == null ? context.l10n.obligatorio : null,
        ),
        const SizedBox(height: 15),

        DropdownButtonFormField<int>(
          value: desnivelSeleccionado,
          style: TextStyle(color: colorTexto),
          decoration: InputDecoration(
            labelText: context.l10n.desnivelPositivo,
            labelStyle: TextStyle(color: colorTexto.withValues(alpha: 0.8)),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colorTexto.withValues(alpha: 0.5)),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colorTexto, width: 2),
            ),
            errorStyle: const TextStyle(
                color: Color(0xFFB71C1C),
                fontSize: 13,
                fontWeight: FontWeight.bold),
          ),
          dropdownColor: Theme.of(context).colorScheme.surface,
          items: listaDesniveles.map((desnivel) {
            return DropdownMenuItem<int>(
              value: desnivel,
              child: Text(
                '$desnivel m+',
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface),
              ),
            );
          }).toList(),
          onChanged: onDesnivelChanged,
          validator: (value) =>
              value == null ? context.l10n.obligatorio : null,
        ),
        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? Colors.white : Colores.fondo,
              foregroundColor: isDark ? Colors.black : Colores.principal,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: onGuardar,
            child: Text(
              context.l10n.guardarModalidad,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}