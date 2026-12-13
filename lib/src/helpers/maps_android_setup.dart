import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';

/// Configura o Google Maps no Android antes do primeiro mapa ser criado.
///
/// Em alguns aparelhos (ex.: Galaxy M53) o mapa ficava cinza e não carregava.
/// Duas mudanças deixam a renderização mais compatível:
/// - Hybrid Composition (`useAndroidViewSurface`): o mapa é desenhado como uma
///   view nativa de verdade, em vez de virar uma textura do Flutter, modo que
///   falha em algumas GPUs.
/// - Renderer "latest" do Maps SDK, pedido explicitamente.
Future<void> setupGoogleMapsAndroid() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

  final mapsImplementation = GoogleMapsFlutterPlatform.instance;
  if (mapsImplementation is! GoogleMapsFlutterAndroid) return;

  mapsImplementation.useAndroidViewSurface = true;
  try {
    final renderer = await mapsImplementation
        .initializeWithRenderer(AndroidMapRenderer.latest);
    log('Google Maps renderer: $renderer');
  } catch (e) {
    // Só pode ser chamado uma vez por processo (ex.: hot restart).
    log('Google Maps renderer já inicializado: $e');
  }
}
