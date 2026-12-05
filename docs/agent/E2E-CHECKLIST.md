# End to end checklist (gate G1)

Run this on your own laptop with the real build. Tick each item. Record anything that fails as an issue; G1 passes only when every item is ticked or consciously waived.

## Install and start
- [ ] The signed package installs by sideloading
- [ ] The tray app starts at login and shows an icon
- [ ] Diagnostics page shows every collector with a recent timestamp and no errors

## Widgets on the lock screen
- [ ] Each widget appears in the Widgets board
- [ ] Each widget can be added to the lock screen (strategy A or B from the spike)
- [ ] Locking and unlocking, sleep and resume, and sign-out and sign-in keep the widgets working

## Battery+
- [ ] Charge, state and time remaining match Windows
- [ ] Health figure matches the system battery report within rounding
- [ ] 24 hour and 7 day graphs fill in after a day of use
- [ ] Unplug and plug in: state updates within a minute

## Habits
- [ ] Logging water from the widget (if supported), from the notification and from the tray all update the same total
- [ ] Setting an age or date of birth proposes a target; overriding it sticks
- [ ] Logging exercise raises the water target by the expected amount
- [ ] A reminder arrives inside active hours, is skipped when ahead of pace, and snooze works
- [ ] A recurring sports session can be marked done, cancelled and missed; cancelled does not break the streak up to the monthly allowance
- [ ] The consistency graph shows excused days distinctly

## Study
- [ ] A session in Study with Sarang appears in the study ring within a minute of finishing
- [ ] With Study with Sarang closed, the last known data is shown with a "not connected" or "last updated" state, never a made-up value
- [ ] Malformed lines in the bridge file are ignored without crashing

## Calendar and tasks
- [ ] Google sign-in works with your own client ID
- [ ] Next events show with a countdown and match Google Calendar
- [ ] The year browser lets you move across the whole year
- [ ] Tasks can be added, reordered and completed from the app (and the widget where supported)

## Privacy
- [ ] Full, Redacted and Counts only each show exactly what they promise on the lock screen
- [ ] Notifications also respect the privacy mode

## Other
- [ ] GitHub streak matches your profile
- [ ] Today card and weekly recap show correct numbers
- [ ] Layout choice (combined card, separate widgets, or both) works
- [ ] Uninstall removes the widgets and leaves no stray processes
