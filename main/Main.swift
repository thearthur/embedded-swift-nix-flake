//===----------------------------------------------------------------------===//
//
// This source file is part of the Swift open source project
//
// Copyright (c) 2024 Apple Inc. and the Swift project authors.
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
//===----------------------------------------------------------------------===//
//
// SPDX-License-Identifier: Apache-2.0
// Modifications Copyright 2026 Arthur Ulfeldt.
// Derived from the Swift project's swift-embedded-examples (esp32-led-blink-sdk).
//

// Fades the onboard user LED with PWM (LEDC peripheral). Board: Seeed XIAO
// ESP32-C6 -> user LED on GPIO15, active-low (FadeLed inverts brightness).
@_cdecl("app_main")
func main() {
  print("Hello from Swift on ESP32-C6!")

  let led = FadeLed(gpioPin: 15)
  let steps: UInt32 = 100
  let tick: UInt32 = 10 / (1000 / UInt32(configTICK_RATE_HZ)) // 10ms

  while true {
    for i in 0...steps {
      led.setBrightness(led.maxDuty * i / steps)
      vTaskDelay(tick)
    }
    for i in 0...steps {
      led.setBrightness(led.maxDuty * (steps - i) / steps)
      vTaskDelay(tick)
    }
  }
}
