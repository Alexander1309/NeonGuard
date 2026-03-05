
#include <Arduino.h>

void setup()
{
  Serial.begin(9600);
}

void loop()
{
  static int contador = 0;
  Serial.print("Contador: ");
  Serial.println(contador);
  contador++;
  delay(1000);
}