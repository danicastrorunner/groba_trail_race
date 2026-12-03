# 🏃 Groba Trail Race - Backlog

> Lista de tareas pendientes y mejoras del proyecto.
> Filosofía: Cero trabajo manual para el usuario. El administrador solo añade carreras.

---

# ✅ COMPLETADO (Hasta hoy)

## Autenticación y Usuarios
- [x] Modelo de Usuario (con fecha nacimiento, categoría trail y disciplinas).
- [x] Registro con validación estricta (email, nombres sin números, etc.).
- [x] Login con validación.
- [x] Subida de foto de perfil a Firebase Storage.
- [x] Pantalla de Perfil (ver datos).
- [x] Pantalla de Editar Perfil (cambiar foto, gustos, localidad, etc.).
- [x] Menú lateral con foto y nombre real del usuario.
- [x] Cambio de Roles (Súper Admin puede ascender/degradar).

## Pantalla Principal (Inicio)
- [x] "Próximas carreras del club" (solo donde hay inscritos).
- [x] "Calendario de carreras" (todas las validadas).
- [x] Semáforo (Rojo, Amarillo, Verde).
- [x] Contador real de inscritos e interesados.
- [x] Sistema de Benito (Frases y estados de ánimo).

## Gestión de Carreras (Admin)
- [x] Formulario de "Nueva Carrera" con todos los campos.
- [x] Subida de banner (imagen) de la carrera a Firebase Storage.
- [x] Generación de ID bonito (`nombre-año`).
- [x] Validación de campos (URL, localidad, provincia, país obligatorios).
- [x] Sistema de colores por provincia.
- [x] Pantalla para validar/rechazar carreras propuestas.
- [x] Los usuarios normales pueden proponer carreras (quedan en `pendiente`).
- [x] Filtros de búsqueda en la pantalla de Carreras (Chips).
- [x] Buscador de carreras por nombre/localidad.
- [x] Insignias de Competición (Logos ITRA, UTMB, etc.).

## Pantallas de Visualización
- [x] Pantalla de Carreras con banner y lista de apuntados.
- [x] Pantalla de Inscritos.
- [x] Leyenda de colores en ambas pantallas.
- [x] Pantalla de Deportistas.
- [x] Ficha pública del deportista.

## Navegación
- [x] `EsqueletoApp` unificado (menú lateral y barra inferior en todas las pantallas).
- [x] Pantallas de Noticias, Tienda y Ajustes.
- [x] Navegación completa.

## Noticias
- [x] Pantalla de noticias con paginación.
- [x] Panel de administración para crear/editar/eliminar noticias.
- [x] Aviso de noticia nueva (24h) en pantalla principal.

## Ajustes
- [x] Cambiar Contraseña.
- [x] Exportar Datos (CSV).
- [x] Contacto.
- [x] Cerrar Sesión.
- [x] Sobre la App (con feedback).
- [x] Notificaciones Push (Token guardado en Firestore).

## Internacionalización (Textos)
- [x] Centralización de todos los textos visibles en `context.l10n.dart`.
- [x] Limpieza de textos "a fuego" en todas las pantallas y widgets.
- [x] 4 archivos de idiomas completos: Español, Gallego, Portugués, Inglés.

## Modo Oscuro
- [x] Implementar el cambio de tema (claro/oscuro) en toda la app.
- [x] Adaptar colores de fondos, textos, tarjetas y botones.
- [x] Modo oscuro en todas las pantallas principales.

## Idioma
- [x] Implementar el selector de idioma (Español/Gallego/Portugués/Inglés).
- [x] Cambio en caliente sin reiniciar la app.

## Tablón de anuncios en carreras
- [x] Subcolección `carreras/{id}/mensajes`: autor, texto (máx. 280 caracteres), fecha y hora.
- [x] Pantalla en detalle de carrera: caja de texto arriba (con contador de caracteres) y lista de mensajes debajo.
- [x] Solo usuarios logueados pueden escribir.
- [x] El autor y el Súper Admin pueden borrar mensajes.
- [x] Orden: del más reciente al más antiguo.

## Cumpleaños
- [x] Banner de cumpleaños en el perfil del usuario.
- [x] Pop-up al abrir la app (solo una vez al día, con `SharedPreferences`).

## Tienda
### Estructura de datos
- [x] Colección `productos`: nombre, publico (array), tipo (array), precio, stock, tallas (array), imagenUrl, descripcion, activo.
- [x] Colección `carritos`: un doc por usuario (`carritos/{uid}`) con items.
- [x] Colección `pedidos`: usuarioId, fecha, total, estado, items, direccionEnvio, metodoPago.

### Pantallas de usuario
- [x] Pantalla de Tienda (catálogo) con tabs: Hombre | Mujer | Niños.
- [x] Filtro por tipo dentro de cada tab (camisetas, pantalones, accesorios).
- [x] Ficha de producto (nombre, foto, precio, tallas, descripción, stock).
- [x] Carrito (lista de items, sumar/restar cantidad, total).
- [x] Checkout (dirección de envío, resumen, pago por Bizum simulado).
- [x] Pantalla "Mis pedidos" (historial de compras del usuario).

### Pago por Bizum
- [x] Flujo: usuario tramita pedido → elige Bizum → ve número del club e importe → hace Bizum → pulsa "Ya he pagado" → pedido queda "Pendiente de verificación" → Súper Admin verifica y marca como "Pagado".

### Gestión de stock
- [x] El stock se reduce automáticamente al marcar el pedido como "Pagado".
- [x] El Súper Admin puede ajustar el stock manualmente (desde el formulario de producto).

### Panel de Súper Admin
- [x] Añadir/editar/eliminar productos.
- [x] Gestionar pedidos (cambiar estado, cancelar, ver historial).
- [x] Ver historial de compras de cualquier usuario (desde su ficha).
- [x] Productos unisex visibles en todas las pestañas.

---

# 🟠 PENDIENTE (Para la Beta)

## 1. Probar en móvil real
- [ ] Probar la app en un móvil físico (no solo en el emulador).
- [ ] Verificar que todas las pantallas se ven bien.
- [ ] Comprobar que el cambio de idioma y el modo oscuro funcionan correctamente.

## 2. Preparar el lanzamiento
- [ ] Cambiar el icono de la app.
- [ ] Crear una pantalla de carga (splash screen).
- [ ] Actualizar la versión en `pubspec.yaml` (por ejemplo, 1.0.0).
- [ ] Generar el APK de release y firmarlo.
- [ ] Subir a la Play Store (si el club lo decide).

## 3. Pulir detalles finales
- [ ] Traducir los textos de los botones de público y tipo en el formulario de producto (opcional, son valores internos).
- [ ] Revisar el modo oscuro en las pantallas de bienvenida, login y registro (actualmente no tienen modo oscuro, pero se puede añadir si el club lo quiere).
- [ ] Añadir notificaciones push cuando un pedido cambie de estado (opcional).

---

# 🟢 FUTURO (v2.0 o más adelante)

- [ ] **Integración UTMB (Scraper vía Apify):** Vincular el perfil de UTMB automáticamente.
- [ ] **Pasarela de pago real (Stripe/PayPal):** Si el club decide cobrar con tarjeta.
- [ ] **Mapa interactivo** con la ubicación de las carreras.
- [ ] **Contador automático de participaciones** por deportista.
- [ ] **Integraciones (Strava, Garmin).**
- [ ] **Tamaño de letra (accesibilidad).**
- [ ] **Modo Offline.**

---

# 💡 Decisiones de diseño y Filosofía

*   **Las inscripciones reales son externas:** La app NO gestiona pagos ni dorsales.
*   **Cero trabajo para el administrador:** El admin solo añade/valida carreras.
*   **Multi-club (White Label):** Configuración en `lib/config/`.
*   **IDs de carreras:** Se generan automáticamente como `nombre-año`.
*   **Estados en Firebase:** Todo en minúsculas (`validada`, `pendiente`).
*   **Arquitectura:** El `EsqueletoApp` unifica los menús.
*   **Colores por provincia:** Rojo (Pontevedra), Azul (A Coruña), Amarillo (Ourense), Verde (Lugo), Violeta (Resto España), Negro (Extranjero).
*   **Textos:** Todos los textos visibles salen de los archivos `.arb` (`lib/l10n/`).
*   **Roles:** Solo el Súper Admin gestiona la tienda (por ahora).
*   **Pago:** Bizum (manual) + verificación del Súper Admin.
*   **Stock:** Se reduce al marcar el pedido como "Pagado". El Súper Admin puede ajustarlo manualmente.
*   **Historial de compras:** Cada pedido guarda una "foto" de los productos (nombre, precio, talla) en el momento de la compra.
*   **Tablón de anuncios:** Caja de texto arriba (con contador de 280 caracteres) y lista de mensajes debajo (del más reciente al más antiguo).

---

# 📊 Estado del proyecto

- **Porcentaje completado:** ~95%.
- **Tiempo estimado para la beta:** 1-2 semanas (probar en móvil real, preparar lanzamiento, pulir detalles).