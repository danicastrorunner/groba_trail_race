import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../config/colores.dart';
import '../../models/mensaje.dart';
import '../../models/deportista.dart';
import '../../services/mensaje_service.dart';
import '../../services/deportista_service.dart';
import '../../utils/extensions.dart';

class TablonAnuncios extends StatefulWidget {
  final String carreraId;

  const TablonAnuncios({super.key, required this.carreraId});

  @override
  State<TablonAnuncios> createState() => _TablonAnunciosState();
}

class _TablonAnunciosState extends State<TablonAnuncios> {
  final MensajeService _mensajeService = MensajeService();
  final DeportistaService _deportistaService = DeportistaService();
  final TextEditingController _mensajeController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  bool _enviando = false;
  Deportista? _deportistaActual;
  bool _esAdmin = false;

  @override
  void initState() {
    super.initState();
    _cargarDeportistaActual();
  }

  Future<void> _cargarDeportistaActual() async {
    final user = FirebaseAuth.instance.currentUser;
    print("DEBUG TABLON: deportista actual: ${user?.uid}");
    if (user != null) {
      final deportista = await _deportistaService.obtenerPorId(user.uid);
      print("DEBUG TABLON: Deportista encontrado: ${deportista != null}");
      if (deportista != null && mounted) {
        setState(() {
          _deportistaActual = deportista;
          _esAdmin = _deportistaService.tienePermisosAdmin(deportista);
        });
        print(
            "DEBUG TABLON: Deportista cargado: ${deportista.nombreCompleto}, esAdmin: $_esAdmin");
      }
    }
  }

  Future<void> _enviarMensaje() async {
    print("DEBUG TABLON: Intentando enviar mensaje...");
    if (_mensajeController.text.trim().isEmpty || _deportistaActual == null) {
      print("DEBUG TABLON: Mensaje vacío o deportista nulo");
      return;
    }

    setState(() => _enviando = true);

    final mensaje = Mensaje(
      id: '',
      autorId: _deportistaActual!.id,
      autorNombre: _deportistaActual!.nombreCompleto,
      texto: _mensajeController.text.trim(),
      fecha: DateTime.now(),
    );

    print("DEBUG TABLON: Enviando mensaje: ${mensaje.toFirestore()}");

    await _mensajeService.enviarMensaje(widget.carreraId, mensaje);

    print("DEBUG TABLON: Mensaje enviado");

    if (mounted) {
      _mensajeController.clear();
      _focusNode.unfocus();
      setState(() => _enviando = false);
    }
  }

  Future<void> _borrarMensaje(String mensajeId) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.eliminarMensaje),
        content: Text(context.l10n.confirmarBorrarMensaje),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.cancelar)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.eliminar,
                style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await _mensajeService.borrarMensaje(widget.carreraId, mensajeId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTexto = isDark ? Colors.white : Colores.fondo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.comentariosCarrera,
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: colorTexto),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            children: [
              TextField(
                controller: _mensajeController,
                focusNode: _focusNode,
                maxLines: 3,
                maxLength: 280,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: context.l10n.escribeMensaje,
                  hintStyle: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.5)),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(15),
                  counterStyle: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.5)),
                ),
                onChanged: (value) {
                  setState(() {});
                },
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 10, bottom: 10),
                  child: ElevatedButton.icon(
                    onPressed: _enviando ? null : _enviarMensaje,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colores.principal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: _enviando
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.send, size: 18),
                    label: Text(context.l10n.publicar),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        StreamBuilder<List<Mensaje>>(
          stream: _mensajeService.obtenerMensajes(widget.carreraId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                  child: CircularProgressIndicator(color: colorTexto));
            }

            if (snapshot.hasError) {
              return Container(
                padding: const EdgeInsets.all(20),
                color: Colors.red.withValues(alpha: 0.2),
                child: Column(
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 40),
                    const SizedBox(height: 10),
                    Text(
                      context.l10n.errorCargarComentarios,
                      style: TextStyle(
                          color: colorTexto, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "${snapshot.error}",
                      style: TextStyle(
                          color: colorTexto.withValues(alpha: 0.7), fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    context.l10n.noHayComentarios,
                    style: TextStyle(color: colorTexto.withValues(alpha: 0.7)),
                  ),
                ),
              );
            }

            final mensajes = snapshot.data!;

            return SizedBox(
              height: 400,
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: mensajes.length,
                itemBuilder: (context, index) {
                  final mensaje = mensajes[index];
                  final esAutor = _deportistaActual?.id == mensaje.autorId;
                  final puedeBorrar = esAutor || _esAdmin;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                mensaje.autorNombre.isEmpty
                                    ? context.l10n.autorAnonimo
                                    : mensaje.autorNombre,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ),
                            Text(
                              "${mensaje.fecha.day}/${mensaje.fecha.month}/${mensaje.fecha.year} ${mensaje.fecha.hour}:${mensaje.fecha.minute.toString().padLeft(2, '0')}",
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            if (puedeBorrar)
                              IconButton(
                                onPressed: () => _borrarMensaje(mensaje.id),
                                icon: const Icon(Icons.delete,
                                    color: Colors.red, size: 18),
                                tooltip: context.l10n.eliminar,
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          mensaje.texto,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}