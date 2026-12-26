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
