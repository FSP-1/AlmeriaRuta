# AlmeriaRuta V2 — mapa local

Esta rama mantiene la aplicación centrada en el mapa y no consulta la API del
backend para obtener paradas, líneas o recorridos de autobús. Los datos se
cargan desde los recursos incluidos en la aplicación:

- `assets/data/Paradas.csv`: identificadores, nombres y coordenadas de paradas.
- `assets/data/todas_las_lineas.json`: líneas, nombres de rutas y orden de sus
  paradas.

Para cambiar esos datos hay que actualizar los archivos del directorio
`assets/data/` y volver a generar la aplicación. La app no permite importar
archivos desde la interfaz.

## Funcionalidades del mapa

- GPS y selección de paradas cercanas.
- Filtros para ver todas las paradas, favoritas o las asociadas a una línea.
- Favoritos de paradas y líneas guardados en el dispositivo.
- Lugares turísticos locales con filtros por categoría.
- Recorridos de autobús construidos con el orden local de las paradas.
- OSRM para calcular los tramos a pie y conectar recorridos.

El mapa base y OSRM son servicios externos y requieren conexión a Internet.
No se necesita iniciar el backend de AlmeriaRuta para cargar los datos del
mapa.

## Privacidad y datos

- No se crean cuentas ni se envían datos de cuenta a un backend de AlmeriaRuta.
- Los favoritos se guardan localmente en el dispositivo.
- La ubicación del dispositivo se usa para centrar el mapa y calcular rutas.
  Al solicitar una ruta, las coordenadas del origen y destino se envían por
  HTTPS a OSRM; la precisión depende del permiso de ubicación concedido.
- OpenStreetMap recibe las solicitudes HTTPS de las teselas visibles y puede
  recibir datos técnicos como la dirección IP y las zonas del mapa solicitadas.
- La app no necesita permisos de ubicación en segundo plano ni notificaciones.

La declaración de Seguridad de los datos de Google Play y la política de
privacidad deben reflejar estos servicios externos y el uso de ubicación.

## Arquitectura

La app usa MVVM con `Provider` y `ChangeNotifier`.

- `lib/features/map/`: mapa, filtros, ubicación y cálculo de rutas.
- `lib/features/lines/`: presentación local de líneas y recorridos.
- `lib/shared/`: modelos y widgets compartidos.
- `assets/data/`: datos locales empaquetados.

## Ejecutar y probar

Desde este directorio:

```bash
flutter pub get
flutter run
flutter test
```

No es necesario arrancar `backend/almeria_busmaps_api.py` para usar el mapa.
