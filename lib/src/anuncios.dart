import 'package:flutter/material.dart';
import 'progreso.dart';

int get anunciosVistosHoy => progreso.anunciosHoy;
int get limiteAnunciosHoy => Progreso.adMaximaDiaria;
int get premioAnuncio => Progreso.adPremio;
bool get puedeVerAnuncio => progreso.puedeVerAnuncio;

Future<bool> verAnuncioRecompensado(BuildContext context) async {
  final ganadas = await progreso.reclamarAnuncio();
  if (ganadas > 0) {
    return true;
  }
  return false;
}
