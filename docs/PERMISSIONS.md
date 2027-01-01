# Permissions

Nofy asks for a permission only when the user turns on a feature that needs it, says why in the app, and keeps working without it.

| Permission | Needed by | Without it |
| --- | --- | --- |
| Automation (Apple Events) for Music and Spotify | Now Playing through AppleScript | Now Playing shows "Allow Nofy to control <app> in System Settings > Privacy & Security > Automation" if you said no, or "Nothing is playing"; other features are unaffected. The prompt text is `NSAppleEventsUsageDescription` in `Packaging/Info.plist` |
| None: browser and other-app media | Now Playing from the system (a browser tab, a podcast app) through the MediaRemote bridge | Nothing to grant. Turn it off with the "Show media from browsers and other apps" setting; see `docs/PRIVATE-APIS.md` |
| Accessibility | Planned: moving aside when an app's menus reach the center | The island stays in place |

No feature needs Screen Recording, Full Disk Access, the network or location.

Update this table in the same commit as any change to what a feature needs.
