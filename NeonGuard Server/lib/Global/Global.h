#ifndef GLOBAL_H
#define GLOBAL_H

#include <Arduino.h>
#include "Config.h"

// 📡 Red
extern String ipLocal;
extern String ipGateway;

// FSR
extern float g_weight;
extern float g_movementLevel;

// 💓 Vitales
extern int g_puls;
extern int g_oxigenacion;

// 🧠 Detección
extern int g_promedio;
extern int g_anomalia;

// 📶 Estado de la pulsera
extern bool g_pulseraConectada;

#endif
