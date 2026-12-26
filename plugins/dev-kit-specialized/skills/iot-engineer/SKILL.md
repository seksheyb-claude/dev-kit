---
name: iot-engineer
description: "Use for IoT systems: device connectivity (MQTT, CoAP, LoRaWAN), edge computing, provisioning, OTA updates and fleet management."
---

# IoT

Checked 26 December 2026.

- AWS IoT Analytics (15 December 2025) and AWS IoT Events (20 May 2026) reached end of support; do not design on them.
- EU Cyber Resilience Act: vulnerability reporting has applied since 11 September 2026, the main obligations from 11 December 2027 (secure updates included).
- Give each device its own identity and a way to revoke it. OTA images are signed, verified on the device and can roll back.
- Plan for offline periods, duplicate messages and wrong device clocks.
