#include "FsrSensor.h"

FsrSensor::FsrSensor(float scale)
{
	weightScale = scale;
	for (int i = 0; i < FSR_SENSOR_COUNT; i++)
	{
		pinMode(pins[i], INPUT);
		baselineValues[i] = FSR_DEFAULT_OFFSET;
	}
}

void FsrSensor::calibrate(int samples, int delayTime)
{
	prefs.begin(FSR_PREF_NAMESPACE, false);
	for (int i = 0; i < FSR_SENSOR_COUNT; i++)
	{
		float sum = 0;
		for (int s = 0; s < samples; s++)
		{
			sum += analogRead(pins[i]);
			delay(delayTime);
		}
		baselineValues[i] = sum / samples;

		// 🔑 clave como char* para Preferences
		char key[20];
		sprintf(key, "%s%d", FSR_BASELINE_KEY_PREFIX, i);
		prefs.putFloat(key, baselineValues[i]);
	}
	prefs.end();
}

void FsrSensor::loadBaseline()
{
	prefs.begin(FSR_PREF_NAMESPACE, true);
	for (int i = 0; i < FSR_SENSOR_COUNT; i++)
	{
		char key[20];
		sprintf(key, "%s%d", FSR_BASELINE_KEY_PREFIX, i);
		baselineValues[i] = prefs.getFloat(key, FSR_DEFAULT_OFFSET);
	}
	prefs.end();
}

float FsrSensor::getWeight(int samples, int delayTime)
{
	float totalWeight = 0;
	for (int i = 0; i < FSR_SENSOR_COUNT; i++)
	{
		float sum = 0;
		for (int s = 0; s < samples; s++)
		{
			sum += analogRead(pins[i]);
			delay(delayTime);
		}
		float avgReading = sum / samples;
		float netReading = avgReading - baselineValues[i];
		if (netReading < 0)
			netReading = 0;
		totalWeight += (netReading / FSR_MAX_ANALOG) * weightScale;
	}
	return totalWeight;
}

float FsrSensor::getMovementLevel(int samples, int delayTime)
{
	float totalMovement = 0;
	for (int i = 0; i < FSR_SENSOR_COUNT; i++)
	{
		float sum = 0;
		for (int s = 0; s < samples; s++)
		{
			sum += analogRead(pins[i]);
			delay(delayTime);
		}
		float avgReading = sum / samples;
		float netReading = avgReading - baselineValues[i];
		if (netReading < 0)
			netReading = 0;
		totalMovement += netReading / FSR_MAX_ANALOG;
	}
	return totalMovement / FSR_SENSOR_COUNT; // promedio entre sensores
}

void FsrSensor::getMovementPerSensor(float *movementArray, int samples, int delayTime)
{
	for (int i = 0; i < FSR_SENSOR_COUNT; i++)
	{
		float sum = 0;
		for (int s = 0; s < samples; s++)
		{
			sum += analogRead(pins[i]);
			delay(delayTime);
		}
		float avgReading = sum / samples;
		float netReading = avgReading - baselineValues[i];
		if (netReading < 0)
			netReading = 0;
		movementArray[i] = netReading / FSR_MAX_ANALOG; // valor normalizado 0-1
	}
}
