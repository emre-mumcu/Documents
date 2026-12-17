# Windows Power Configuration Settings

Run these commands in an elevated terminal. To open one from an existing terminal:

```powershell
Start-Process wt -Verb runAs
```

## Hibernation

Disable hibernation completely:

* Turns off the hibernation feature.
* Deletes the `hiberfil.sys` file (often several GB in size).
* Removes the **Hibernate** option from the Start menu and disables **Fast Startup** (it depends on hibernation).

```powershell
powercfg -h off
powercfg -h on      # re-enable
```

Show the sleep states supported by the PC:

```powershell
powercfg /availablesleepstates
```

## Turn Off the Display After Locking

Turn off the display 10 seconds after the PC is locked (on both power and battery), and apply the current power plan:

```powershell
powercfg /SETACVALUEINDEX SCHEME_CURRENT SUB_VIDEO VIDEOCONLOCK 10
powercfg /SETDCVALUEINDEX SCHEME_CURRENT SUB_VIDEO VIDEOCONLOCK 10
powercfg /SETACTIVE SCHEME_CURRENT
```

## Never Turn Off the Display / Never Sleep

AC = plugged in, DC = on battery. `0` means never.

```powershell
# Display
powercfg -change -monitor-timeout-ac 0
powercfg -change -monitor-timeout-dc 0

# Sleep
powercfg -change -standby-timeout-ac 0
powercfg -change -standby-timeout-dc 0
```

## Other Useful Commands

```powershell
powercfg /list                 # power plans
powercfg /getactivescheme
powercfg /energy               # energy efficiency report (energy-report.html)
powercfg /batteryreport        # battery report (battery-report.html)
powercfg /requests             # what prevents sleep / display off
powercfg /lastwake             # what woke the PC
```
