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

struct FadeLed {
  let channel: ledc_channel_t
  let maxDuty: UInt32 = (1 << 13) - 1

  init(gpioPin: Int32, channel: ledc_channel_t = LEDC_CHANNEL_0) {
    self.channel = channel

    // Configure the LEDC timer.
    var timer = ledc_timer_config_t()
    timer.speed_mode      = LEDC_LOW_SPEED_MODE
    timer.duty_resolution = LEDC_TIMER_13_BIT
    timer.timer_num       = LEDC_TIMER_0
    timer.freq_hz         = 5000
    timer.clk_cfg         = LEDC_AUTO_CLK
    guard ledc_timer_config(&timer) == ESP_OK else {
      fatalError("failed to start timer")
    }

    // Bind that timer to a channel on the LED gpio.
    var ch = ledc_channel_config_t()
    ch.gpio_num   = gpioPin
    ch.speed_mode = LEDC_LOW_SPEED_MODE
    ch.channel    = channel
    ch.timer_sel  = LEDC_TIMER_0
    ch.duty       = 0
    guard ledc_channel_config(&ch) == ESP_OK else {
      fatalError("failed to attach timer to channel")
    }
  }

  // brightness: 0 = off, maxDuty = full. Inverted for the active-low LED.
  // Clamp so b > maxDuty cannot underflow (UInt32 subtraction traps).
  func setBrightness(_ b: UInt32) {
    let brightness = min(b, maxDuty)
    ledc_set_duty(LEDC_LOW_SPEED_MODE, channel, maxDuty - brightness)
    ledc_update_duty(LEDC_LOW_SPEED_MODE, channel)
  }
}
