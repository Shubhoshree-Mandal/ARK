const int POT_PIN = A0;       // Analog input pin connected to Potentiometer wiper
const int MOTOR_PWM_PIN = 9;  // Digital PWM pin (~9) connected to MOSFET Gate

// Variables for speed control
int currentPWM = 0;           // Current PWM duty cycle (0 to 255)
int targetPWM = 0;            // Desired PWM duty cycle read from potentiometer

void setup() {
  pinMode(MOTOR_PWM_PIN, OUTPUT); // Configure pin 9 as PWM output
  Serial.begin(9600);             // Start Serial communication at 9600 baud
  Serial.println("ESC System Initialized...");
}

void loop() {
  // 1. Read potentiometer value (returns 0 to 1023)
  int potValue = analogRead(POT_PIN);

  // 2. Map 0-1023 input to 0-255 PWM range (0% to 100% duty cycle)
  targetPWM = map(potValue, 0, 1023, 0, 255);

  // 3. Soft Start / Soft Stop Logic:
  // Gradually step currentPWM toward targetPWM instead of jumping instantly
  if (currentPWM < targetPWM) {
    currentPWM += 5;                       // Ramp speed up gradually
    if (currentPWM > targetPWM) {
      currentPWM = targetPWM;              // Prevent overshooting target
    }
  } 
  else if (currentPWM > targetPWM) {
    currentPWM -= 5;                       // Ramp speed down gradually (soft stop)
    if (currentPWM < targetPWM) {
      currentPWM = targetPWM;              // Prevent undershooting target
    }
  }

  // 4. Output PWM signal to MOSFET gate
  analogWrite(MOTOR_PWM_PIN, currentPWM);

  // 5. Calculate duty cycle percentage and print to Serial Monitor
  int dutyCyclePercent = (currentPWM * 100) / 255;
  Serial.print("Target: ");
  Serial.print((targetPWM * 100) / 255);
  Serial.print("% | Current Duty Cycle: ");
  Serial.print(dutyCyclePercent);
  Serial.println("%");

  delay(50); // Short delay (50 ms) controls how smooth the ramp is
}
