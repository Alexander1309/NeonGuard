#include "ChameleonLedController.h"

ChameleonLedController::ChameleonLedController()
{
	pinMode(pin, OUTPUT);
	currentEffect = NONE;
	lastUpdate = 0;
	interval = 200;
	step = 0;
	brightness = 0;
}

void ChameleonLedController::resetEffect()
{
	step = 0;
	brightness = 0;
	lastUpdate = millis();
}

void ChameleonLedController::on()
{
	if (currentEffect != ON)
	{
		currentEffect = ON;
		digitalWrite(pin, HIGH); // Encendido inmediato
	}
}

void ChameleonLedController::update()
{
	switch (currentEffect)
	{
	case BLINK:
		updateBlink();
		break;
	case BREATHING:
		updateBreathing();
		break;
	case RANDOM:
		updateRandom();
		break;
	default:
		break;
	}
}

void ChameleonLedController::blink(unsigned long msInterval)
{
	if (currentEffect != BLINK)
	{
		currentEffect = BLINK;
		interval = msInterval;
		resetEffect();
	}
}

void ChameleonLedController::breathing(unsigned long msInterval)
{
	if (currentEffect != BREATHING)
	{
		currentEffect = BREATHING;
		interval = msInterval;
		step = 5; // velocidad de cambio
		resetEffect();
	}
}

void ChameleonLedController::randomEffect(unsigned long msInterval)
{
	if (currentEffect != RANDOM)
	{
		currentEffect = RANDOM;
		interval = msInterval;
		resetEffect();
	}
}

// ======================
// Actualización de efectos
// ======================
void ChameleonLedController::updateBlink()
{
	if (millis() - lastUpdate >= interval)
	{
		lastUpdate = millis();
		step = !step;
		digitalWrite(pin, step ? HIGH : LOW);
	}
}

void ChameleonLedController::updateBreathing()
{
	if (millis() - lastUpdate >= interval)
	{
		lastUpdate = millis();
		brightness += step;
		if (brightness <= 0 || brightness >= 255)
			step = -step;
		analogWrite(pin, brightness);
	}
}

void ChameleonLedController::updateRandom()
{
	if (millis() - lastUpdate >= interval)
	{
		lastUpdate = millis();
		int val = random(0, 2);
		digitalWrite(pin, val ? HIGH : LOW);
	}
}
