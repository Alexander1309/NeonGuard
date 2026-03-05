#ifndef FSR_SENSOR_H
#define FSR_SENSOR_H

#include <Arduino.h>
#include <Preferences.h>
#include "Config.h"

class FsrSensor
{
private:
	int pins[FSR_SENSOR_COUNT] = {FSR_1_PIN, FSR_2_PIN, FSR_3_PIN, FSR_4_PIN};
	float baselineValues[FSR_SENSOR_COUNT];
	float weightScale;

	Preferences prefs;

public:
	FsrSensor(float scale = 10.0);

	// Calibración: guardar baseline en memoria
	void calibrate(int samples = 50, int delayTime = 10);

	// Cargar baseline desde memoria
	void loadBaseline();

	// Obtener peso total del bebé (kg)
	float getWeight(int samples = 20, int delayTime = 5);

	// Devuelve nivel de movimiento global 0-1
	float getMovementLevel(int samples = 10, int delayTime = 5);

	// Devuelve un arreglo con movimiento por sensor (0-1)
	void getMovementPerSensor(float *movementArray, int samples = 10, int delayTime = 5);
};

#endif
