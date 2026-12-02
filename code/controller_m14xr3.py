#
# controller_m14xr3.py  --  PATCHED REFERENCE COPY
#
# Original: AlienFX project (trackmastersteve/alienfx), GPL-3.0.
# Change made for this setup: added the ALIEN_HEAD zone (0x0080) and mapped
# the name "Alien Head" to it. It was found with `alienfx -z` (zonescan) on
# an Alienware M14x R3 (USB 187c:0525). It controls the alien head on the lid
# and the lines around it.
#
# This file is for reference/backup. scripts/reinstall-alienfx.sh applies the
# same change to a fresh clone automatically.
#

""" Specialization of the AlienFxController class for the M14XR3 controller.

This module provides the following classes:
AlienFXControllerM14XR3 : M14XR3 controller
"""

import alienfx.core.controller as alienfx_controller

class AlienFXControllerM14XR3(alienfx_controller.AlienFXController):

    """ Specialization of the AlienFxController class for the M14XR3 controller.
    """

    # Speed capabilities. The higher the number, the slower the speed of
    # blink/morph actions. The min speed is selected by trial and error as
    # the lowest value that will not result in strange blink/morph behaviour.
    DEFAULT_SPEED = 200
    MIN_SPEED = 50

    # Zone codes
    LEFT_KEYBOARD = 0x0001
    MIDDLE_LEFT_KEYBOARD = 0x0002
    MIDDLE_RIGHT_KEYBOARD = 0x0004
    RIGHT_KEYBOARD = 0x0008
    RIGHT_SPEAKER = 0x0020
    LEFT_SPEAKER = 0x0040
    ALIEN_HEAD = 0x0080
    LOGO = 0x0100
    TOUCH_PAD = 0x0200
    STATUS_LEDS = 0x0800
    POWER_BUTTON = 0x2000
    HDD_LEDS = 0x4000

    # Reset codes
    RESET_ALL_LIGHTS_OFF = 3
    RESET_ALL_LIGHTS_ON = 4

    # State codes
    BOOT = 1
    AC_SLEEP = 2
    AC_CHARGED = 5
    AC_CHARGING = 6
    BATTERY_SLEEP = 7
    BATTERY_ON = 8
    BATTERY_CRITICAL = 9

    def __init__(self):
        alienfx_controller.AlienFXController.__init__(self)
        self.name = "Alienware M14XR3"

        # USB VID and PID
        self.vendor_id = 0x187c
        self.product_id = 0x0525

        # map the zone names to their codes
        self.zone_map = {
            self.ZONE_LEFT_KEYBOARD: self.LEFT_KEYBOARD,
            self.ZONE_MIDDLE_LEFT_KEYBOARD: self.MIDDLE_LEFT_KEYBOARD,
            self.ZONE_MIDDLE_RIGHT_KEYBOARD: self.MIDDLE_RIGHT_KEYBOARD,
            self.ZONE_RIGHT_KEYBOARD: self.RIGHT_KEYBOARD,
            self.ZONE_RIGHT_SPEAKER: self.RIGHT_SPEAKER,
            self.ZONE_LEFT_SPEAKER: self.LEFT_SPEAKER,
            "Alien Head": self.ALIEN_HEAD,
            self.ZONE_LOGO: self.LOGO,
            self.ZONE_TOUCH_PAD: self.TOUCH_PAD,
            self.ZONE_STATUS_LEDS: self.STATUS_LEDS,
            self.ZONE_POWER_BUTTON: self.POWER_BUTTON,
            self.ZONE_HDD_LEDS: self.HDD_LEDS
        }

        # zones that have special behaviour in the different power states
        self.power_zones = [
            self.ZONE_POWER_BUTTON,
            self.ZONE_HDD_LEDS,
            self.ZONE_STATUS_LEDS
        ]

        # map the reset names to their codes
        self.reset_types = {
            self.RESET_ALL_LIGHTS_OFF: "all-lights-off",
            self.RESET_ALL_LIGHTS_ON: "all-lights-on"
        }

        # map the state names to their codes
        self.state_map = {
            self.STATE_BOOT: self.BOOT,
            self.STATE_AC_SLEEP: self.AC_SLEEP,
            self.STATE_AC_CHARGED: self.AC_CHARGED,
            self.STATE_AC_CHARGING: self.AC_CHARGING,
            self.STATE_BATTERY_SLEEP: self.BATTERY_SLEEP,
            self.STATE_BATTERY_ON: self.BATTERY_ON,
            self.STATE_BATTERY_CRITICAL: self.BATTERY_CRITICAL
        }

alienfx_controller.AlienFXController.supported_controllers.append(
    AlienFXControllerM14XR3())
