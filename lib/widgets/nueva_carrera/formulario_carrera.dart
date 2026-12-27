import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../config/colores.dart';
import '../../utils/extensions.dart';

class FormularioCarrera extends StatelessWidget {
  final TextEditingController nombreController;
  final TextEditingController localidadController;
  final TextEditingController provinciaController;
  final TextEditingController organizadorController;
  final TextEditingController webController;
  final TextEditingController descripcionController;
  final DateTime? fecha;
  final VoidCallback onSeleccionarFecha;
  final bool itra;
  final bool utmb;
  final bool campeonatoGalicia;
  final bool campeonatoEspana;
  final bool campeonatoGaliciaMontana;
  final bool campeonatoEspanaMontana;

  final ValueChanged<bool> onItraChanged;
  final ValueChanged<bool> onUtmbChanged;
  final ValueChanged<bool> onCampeonatoGaliciaChanged;
  final ValueChanged<bool> onCampeonatoEspanaChanged;
  final ValueChanged<bool> onCampeonatoGaliciaMontanaChanged;
  final ValueChanged<bool> onCampeonatoEspanaMontanaChanged;

  final String? paisSeleccionado;
  final List<String> paises;
  final ValueChanged<String?> onPaisChanged;
  final List<String> provincias;
  final ValueChanged<String?> onProvinciaChanged;

  const FormularioCarrera({
    super.key,
    required this.nombreController,
    required this.localidadController,
    required this.provinciaController,
    required this.organizadorController,
    required this.webController,
    required this.descripcionController,
    required this.fecha,
    required this.onSeleccionarFecha,
    required this.itra,
    required this.utmb,
    required this.campeonatoGalicia,
    required this.campeonatoEspana,
    required this.campeonatoGaliciaMontana,
    required this.campeonatoEspanaMontana,
    required this.onItraChanged,
    required this.onUtmbChanged,
    required this.onCampeonatoGaliciaChanged,
    required this.onCampeonatoEspanaChanged,
    required this.onCampeonatoGaliciaMontanaChanged,
    required this.onCampeonatoEspanaMontanaChanged,
    required this.paisSeleccionado,
    required this.paises,
    required this.onPaisChanged,
    required this.provincias,
    required this.onProvinciaChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;

    final locale = Localizations.localeOf(context).toString();

    final String? valorPaisSeguro =
        (paisSeleccionado != null &&
                paises.contains(paisSeleccionado) &&
                paisSeleccionado != '---')
            ? paisSeleccionado
            : null;

    final String? valorProvinciaSeguro =
        (provinciaController.text.isNotEmpty &&
                provincias.contains(provinciaController.text) &&
                provinciaController.text != '---')
            ? provinciaController.text
            : null;

    return Column(
      children: [
        // --- NOMBRE ---
        TextFormField(
          controller: nombreController,
          style: TextStyle(color: colorTexto),
          decoration: InputDecoration(
            labelText: context.l10n.nombreCarrera,
            labelStyle: TextStyle(color: colorTexto.withValues(alpha: 0.8)),
            enabledBorder: UnderlineInputBorder(
              borderSide:
                  BorderSide(color: colorTexto.withValues(alpha: 0.5)),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colorTexto, width: 2),
            ),
            errorStyle: const TextStyle(
                color: Color(0xFFB71C1C),
                fontSize: 13,
                fontWeight: FontWeight.bold),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return context.l10n.obligatorio;
            }
            return null;
          },
        ),
        const SizedBox(height: 15),

        // --- FECHA ---
        InkWell(
          onTap: onSeleccionarFecha,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: context.l10n.fechaCarrera,
              labelStyle:
                  TextStyle(color: colorTexto.withValues(alpha: 0.8)),
              enabledBorder: UnderlineInputBorder(
                borderSide:
                    BorderSide(color: colorTexto.withValues(alpha: 0.5)),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: colorTexto, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: Text(
              fecha == null
                  ? context.l10n.seleccionarFechaCarrera
                  : DateFormat('dd MMM yyyy', locale).format(fecha!),
              style: TextStyle(
                color: fecha == null
                    ? colorTexto.withValues(alpha: 0.5)
                    : colorTexto,
              ),
            ),
          ),
        ),
        const SizedBox(height: 15),

        // --- LOCALIDAD ---
        TextFormField(
          controller: localidadController,
          style: TextStyle(color: colorTexto),
          decoration: InputDecoration(
            labelText: context.l10n.localidadCarrera,
            labelStyle: TextStyle(color: colorTexto.withValues(alpha: 0.8)),
            enabledBorder: UnderlineInputBorder(
              borderSide:
                  BorderSide(color: colorTexto.withValues(alpha: 0.5)),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colorTexto, width: 2),
            ),
            errorStyle: const TextStyle(
                color: Color(0xFFB71C1C),
                fontSize: 13,
                fontWeight: FontWeight.bold),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return context.l10n.obligatorio;
            }
            if (!RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚüÜñÑçÇ\s'-]+$")
                .hasMatch(value)) {
              return context.l10n.soloLetras;
            }
            return null;
          },
        ),
        const SizedBox(height: 15),

        // --- PAÍS ---
        DropdownButtonFormField<String>(
          value: valorPaisSeguro,
          style: TextStyle(color: colorTexto),
          decoration: InputDecoration(
            labelText: context.l10n.pais,
            labelStyle: TextStyle(color: colorTexto.withValues(alpha: 0.8)),
            enabledBorder: UnderlineInputBorder(
              borderSide:
                  BorderSide(color: colorTexto.withValues(alpha: 0.5)),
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
          items: paises.map((pais) {
            if (pais == '---') {
              return const DropdownMenuItem<String>(
                enabled: false,
                child: Divider(color: Colors.grey),
              );
            }
            return DropdownMenuItem<String>(
              value: pais,
              child: Text(
                pais,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface),
              ),
            );
          }).toList(),
          onChanged: onPaisChanged,
          validator: (value) =>
              value == null ? context.l10n.seleccionarPais : null,
        ),
        const SizedBox(height: 15),

        // --- PROVINCIA ---
        IgnorePointer(
          ignoring: paisSeleccionado != 'España',
          child: DropdownButtonFormField<String>(
            value: valorProvinciaSeguro,
            style: TextStyle(color: colorTexto),
            decoration: InputDecoration(
              labelText: context.l10n.provincia,
              labelStyle:
                  TextStyle(color: colorTexto.withValues(alpha: 0.8)),
              enabledBorder: UnderlineInputBorder(
                borderSide:
                    BorderSide(color: colorTexto.withValues(alpha: 0.5)),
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
            items: provincias.map((provincia) {
              if (provincia == '---') {
                return const DropdownMenuItem<String>(
                  enabled: false,
                  child: Divider(color: Colors.grey),
                );
              }
              return DropdownMenuItem<String>(
                value: provincia,
                child: Text(
                  provincia,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface),
                ),
              );
            }).toList(),
            onChanged:
                paisSeleccionado == 'España' ? onProvinciaChanged : null,
            validator: (value) {
              if (paisSeleccionado == 'España' && value == null) {
                return context.l10n.seleccionarProvincia;
              }
              return null;
            },
          ),
        ),
        const SizedBox(height: 15),

        // --- ORGANIZADOR ---
        TextFormField(
          controller: organizadorController,
          style: TextStyle(color: colorTexto),
          decoration: InputDecoration(
            labelText: context.l10n.organizador,
            labelStyle: TextStyle(color: colorTexto.withValues(alpha: 0.8)),
            enabledBorder: UnderlineInputBorder(
              borderSide:
                  BorderSide(color: colorTexto.withValues(alpha: 0.5)),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colorTexto, width: 2),
            ),
            errorStyle: const TextStyle(
                color: Color(0xFFB71C1C),
                fontSize: 13,
                fontWeight: FontWeight.bold),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return context.l10n.obligatorio;
            }
            return null;
          },
        ),
        const SizedBox(height: 15),

        // --- WEB OFICIAL ---
        TextFormField(
          controller: webController,
          style: TextStyle(color: colorTexto),
          decoration: InputDecoration(
            labelText: context.l10n.webOficial,
            labelStyle: TextStyle(color: colorTexto.withValues(alpha: 0.8)),
            enabledBorder: UnderlineInputBorder(
              borderSide:
                  BorderSide(color: colorTexto.withValues(alpha: 0.5)),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colorTexto, width: 2),
            ),
            errorStyle: const TextStyle(
                color: Color(0xFFB71C1C),
                fontSize: 13,
                fontWeight: FontWeight.bold),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return context.l10n.obligatorio;
            }
            if (!RegExp(r'^https?:\/\/.+\..+').hasMatch(value)) {
              return context.l10n.formatoUrlNoValido;
            }
            return null;
          },
        ),
        const SizedBox(height: 15),

        // --- DESCRIPCIÓN ---
        TextFormField(
          controller: descripcionController,
          maxLines: 4,
          style: TextStyle(color: colorTexto),
          decoration: InputDecoration(
            labelText: context.l10n.descripcion,
            labelStyle: TextStyle(color: colorTexto.withValues(alpha: 0.8)),
            enabledBorder: OutlineInputBorder(
              borderSide:
                  BorderSide(color: colorTexto.withValues(alpha: 0.5)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: colorTexto, width: 2),
            ),
            border: OutlineInputBorder(
              borderSide: BorderSide(color: colorTexto),
            ),
            errorStyle: const TextStyle(
                color: Color(0xFFB71C1C),
                fontSize: 13,
                fontWeight: FontWeight.bold),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return context.l10n.obligatorio;
            }
            return null;
          },
        ),
        const SizedBox(height: 20),

        // --- COMPETICIONES ---
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            context.l10n.competiciones,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorTexto),
          ),
        ),
        const SizedBox(height: 10),

        SwitchListTile(
          title: Text(context.l10n.itra,
              style: TextStyle(color: colorTexto)),
          value: itra,
          onChanged: onItraChanged,
          activeColor: isDark ? Colors.white : Colores.principal,
          activeTrackColor: isDark ? Colors.white24 : null,
        ),
        SwitchListTile(
          title: Text(context.l10n.utmb,
              style: TextStyle(color: colorTexto)),
          value: utmb,
          onChanged: onUtmbChanged,
          activeColor: isDark ? Colors.white : Colores.principal,
          activeTrackColor: isDark ? Colors.white24 : null,
        ),

        // --- CAMPEONATOS DE TRAIL RUNNING ---
        SwitchListTile(
          title: Text(context.l10n.campeonatoGaliciaTrail,
              style: TextStyle(color: colorTexto)),
          value: campeonatoGalicia,
          onChanged: onCampeonatoGaliciaChanged,
          activeColor: isDark ? Colors.white : Colores.principal,
          activeTrackColor: isDark ? Colors.white24 : null,
        ),
        SwitchListTile(
          title: Text(context.l10n.campeonatoEspanaTrail,
              style: TextStyle(color: colorTexto)),
          value: campeonatoEspana,
          onChanged: onCampeonatoEspanaChanged,
          activeColor: isDark ? Colors.white : Colores.principal,
          activeTrackColor: isDark ? Colors.white24 : null,
        ),

        // --- CAMPEONATOS DE MONTAÑA ---
        SwitchListTile(
          title: Text(context.l10n.campeonatoGaliciaMontana,
              style: TextStyle(color: colorTexto)),
          value: campeonatoGaliciaMontana,
          onChanged: onCampeonatoGaliciaMontanaChanged,
          activeColor: isDark ? Colors.white : Colores.principal,
          activeTrackColor: isDark ? Colors.white24 : null,
        ),
        SwitchListTile(
          title: Text(context.l10n.campeonatoEspanaMontana,
              style: TextStyle(color: colorTexto)),
          value: campeonatoEspanaMontana,
          onChanged: onCampeonatoEspanaMontanaChanged,
          activeColor: isDark ? Colors.white : Colores.principal,
          activeTrackColor: isDark ? Colors.white24 : null,
        ),
        const SizedBox(height: 30),
      ],
    );
  }
}