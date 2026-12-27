import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../config/colores.dart';
import '../../utils/extensions.dart';

typedef ConstructorItemDia<T> = Widget Function(BuildContext context, T item);

class CalendarioEventos<T> extends StatefulWidget {
  final List<T> elementos;
  final DateTime Function(T item) obtenerFecha;
  final Color Function(T item)? obtenerColorMarcador;
  final String locale;

  final IconData? Function(T item)? obtenerIconoMarcador;
  final Color? Function(T item)? obtenerColorIcono;

  final void Function(BuildContext context, List<T> eventos)? onDiaPulsado;

  final ConstructorItemDia<T>? constructorItem;
  final Widget? widgetVacioDia;

  const CalendarioEventos({
    super.key,
    required this.elementos,
    required this.obtenerFecha,
    this.obtenerColorMarcador,
    this.obtenerIconoMarcador,
    this.obtenerColorIcono,
    this.onDiaPulsado,
    this.constructorItem,
    this.widgetVacioDia,
    this.locale = 'es_ES',
  });

  @override
  State<CalendarioEventos<T>> createState() => _CalendarioEventosState<T>();
}

class _CalendarioEventosState<T> extends State<CalendarioEventos<T>> {
  late DateTime _diaEnfocado;
  DateTime? _diaSeleccionado;

  bool get _soloCalendario => widget.onDiaPulsado != null;

  @override
  void initState() {
    super.initState();
    _diaEnfocado = _normalizarDia(DateTime.now());
    _diaSeleccionado = _diaEnfocado;
  }

  DateTime _normalizarDia(DateTime fecha) {
    return DateTime(fecha.year, fecha.month, fecha.day);
  }

  Map<DateTime, List<T>> _agruparPorDia() {
    final mapa = <DateTime, List<T>>{};
    for (final item in widget.elementos) {
      final dia = _normalizarDia(widget.obtenerFecha(item));
      mapa.putIfAbsent(dia, () => <T>[]).add(item);
    }
    return mapa;
  }

  List<T> _eventosDelDia(Map<DateTime, List<T>> mapa, DateTime? dia) {
    if (dia == null) return <T>[];
    return mapa[_normalizarDia(dia)] ?? <T>[];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mapaEventos = _agruparPorDia();
    final eventosSeleccionados = _eventosDelDia(mapaEventos, _diaSeleccionado);
    final listaVacia = <T>[];

    final colorSuperficie = Theme.of(context).colorScheme.surface;
    final colorTexto = Theme.of(context).colorScheme.onSurface;
    final colorAcento = isDark ? Colors.pinkAccent : Colores.principal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: colorSuperficie,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: TableCalendar<T>(
              locale: widget.locale,
              startingDayOfWeek: StartingDayOfWeek.monday,
              firstDay: DateTime(2020, 1, 1),
              lastDay: DateTime(2035, 12, 31),
              focusedDay: _diaEnfocado,
              selectedDayPredicate: (day) => isSameDay(_diaSeleccionado, day),
              eventLoader: (day) =>
                  mapaEventos[_normalizarDia(day)] ?? listaVacia,
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: TextStyle(
                  color: colorTexto,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                leftChevronIcon: Icon(Icons.chevron_left, color: colorAcento),
                rightChevronIcon: Icon(Icons.chevron_right, color: colorAcento),
              ),
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(
                  color: colorTexto.withValues(alpha: 0.75),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                weekendStyle: TextStyle(
                  color: Colores.secundario,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              calendarStyle: CalendarStyle(
                outsideDaysVisible: false,
                defaultTextStyle: TextStyle(color: colorTexto),
                weekendTextStyle: TextStyle(color: Colores.secundario),
                todayDecoration: BoxDecoration(
                  color: Colores.terciario.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
                todayTextStyle: TextStyle(
                  color: colorTexto,
                  fontWeight: FontWeight.bold,
                ),
                selectedDecoration: BoxDecoration(
                  color: colorAcento,
                  shape: BoxShape.circle,
                ),
                selectedTextStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                markerDecoration: const BoxDecoration(),
              ),
              calendarBuilders: CalendarBuilders<T>(
                markerBuilder: (context, day, events) {
                  if (events.isEmpty) return null;

                  final esSeleccionado = isSameDay(_diaSeleccionado, day);
                  final esHoy = isSameDay(DateTime.now(), day);
                  if (esSeleccionado || esHoy) return null;

                  final colorAnillo = widget.obtenerColorMarcador != null
                      ? widget.obtenerColorMarcador!(events.first)
                      : Colores.secundario;

                  final icono = widget.obtenerIconoMarcador?.call(events.first);
                  final colorIcono =
                      widget.obtenerColorIcono?.call(events.first) ??
                          colorAnillo;

                  return Positioned.fill(
                    child: IgnorePointer(
                      child: Stack(
                        children: [
                          Container(
                            margin: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colorAnillo,
                                width: 2,
                              ),
                            ),
                          ),
                          if (icono != null)
                            Positioned(
                              top: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(1),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: colorIcono, width: 1),
                                ),
                                child:
                                    Icon(icono, size: 10, color: colorIcono),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _diaSeleccionado = _normalizarDia(selectedDay);
                  _diaEnfocado = _normalizarDia(focusedDay);
                });

                if (widget.onDiaPulsado != null) {
                  final diaNormalizado = _normalizarDia(selectedDay);
                  final eventos = mapaEventos[diaNormalizado] ?? <T>[];
                  if (eventos.isNotEmpty) {
                    widget.onDiaPulsado!(context, eventos);
                  }
                }
              },
              onPageChanged: (focusedDay) {
                setState(() {
                  _diaEnfocado = _normalizarDia(focusedDay);
                });
              },
            ),
          ),
        ),
        if (!_soloCalendario) ...[
          const SizedBox(height: 14),
          if (_diaSeleccionado != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '${_diaSeleccionado!.day}/${_diaSeleccionado!.month}/${_diaSeleccionado!.year}',
                style: TextStyle(
                  color: colorTexto,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          if (eventosSeleccionados.isEmpty)
            widget.widgetVacioDia ??
                Card(
                  color: colorSuperficie,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: Text(
                        context.l10n.noHayEventosEsteDia,
                        style: TextStyle(
                          color: colorTexto.withValues(alpha: 0.75),
                        ),
                      ),
                    ),
                  ),
                )
          else if (widget.constructorItem != null)
            ...eventosSeleccionados.map(
              (item) => widget.constructorItem!(context, item),
            ),
        ],
      ],
    );
  }
}