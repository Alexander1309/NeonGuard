#ifndef CHAMELEONLEDCONTROLLER_H
#define CHAMELEONLEDCONTROLLER_H

#include <Arduino.h>
#include "Config.h"

class ChameleonLedController
{
private:
	uint8_t pin = STATUS_LED_PIN; // Pin del LED
	unsigned long lastUpdate;
	unsigned long interval;
	int currentEffect;
	int step;
	int brightness;

	void resetEffect();
	void updateBlink();
	void updateBreathing();
	void updateRandom();

public:
	enum Effect
	{
		NONE = 0,
		ON,
		BLINK,
		BREATHING,
		RANDOM
	};

	ChameleonLedController();

	void update();

	void on();
	void blink(unsigned long msInterval = 500);
	void breathing(unsigned long msInterval = 50);
	void randomEffect(unsigned long msInterval = 200);
};

#endif
