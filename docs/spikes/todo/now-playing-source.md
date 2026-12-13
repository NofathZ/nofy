# Spike: Now Playing source on macOS 27.2

## Question

Which source can read the current track (title, artist, artwork, position) and send play / pause / next / previous on macOS 27.2, without breaking the rules in `CLAUDE.md`?

## Candidates

1. Private MediaRemote framework (works for any app; undocumented, may be blocked on newer macOS).
2. AppleScript for Music and Spotify (documented; needs the Automation permission per app; covers only those two apps, not YouTube or other media in a browser).
3. Scripting the browser tab (title only, fragile, JavaScript from Apple Events is off by default in Chrome and Safari). Last resort.

## To find out

- Does YouTube in a browser show up with title, artist and artwork? Can play / pause / next be sent to it?
- Does MediaRemote still return data to an ad hoc signed app on 27.2?
- What does the Automation prompt look like, and what does the app show if the user says no?
- Latency and polling cost of each.

## Result

2026-12-13, macOS 27.2.1, YouTube playing in a browser (read-only probe, throwaway script, nothing sent anywhere):

| Caller | `MRMediaRemoteGetNowPlayingInfo` |
| --- | --- |
| Script run through the Apple-signed `swift` interpreter | Works. Returned title, artist, playback rate, timestamps. `Duration` was `inf` (a live stream). Artwork came back as metadata keys only (size, MIME type, identifier), no image bytes in that dictionary |
| The same code compiled and ad hoc signed (how Nofy is built) | Callback returned nil / empty |

So the YouTube data exists in the system, but an ad hoc signed app is not allowed to read it through the private framework on this macOS. The first row proves nothing about Nofy, because that caller is Apple-signed.

Not checked: sending play / pause / next; fetching artwork bytes; Music and Spotify through AppleScript (needs the Automation prompts); a Developer ID signed build; whether the empty result is a signing check or just a timing issue (one run each).

### Music app through AppleScript (2026-12-13, read-only)

| Check | Result |
| --- | --- |
| Automation permission | No prompt shown and no error; the call ran from this terminal session (the permission may already have been granted to it earlier, not confirmed) |
| Player state, title, artist, album | Worked: `playing`, "Mean It", "LAUV & LANY", "~How I'm Feeling~" |
| Position and duration | Worked: about 20.3 s of 232.9 s |
| Artwork | The track reports 1 artwork in PNG format. Image bytes were not read: my byte-count check returned 0, which is probably a bad check, not an empty image |

Not checked: play / pause / next / previous (would change playback), the permission prompt on a fresh install, the Spotify desktop app (not installed on this Mac), how often it can be polled.

## Options this leaves

1. Route the call through an Apple-signed host process (a community workaround). It works today, but it leans on undocumented behaviour Apple may close, so it needs the owner's go-ahead and its own entry in `docs/PRIVATE-APIS.md`.
2. Use AppleScript for Music and Spotify only. Safe and documented, but YouTube and other browser media show nothing.
3. AppleScript for Music and Spotify, plus scripting the browser tab for YouTube (title only, no controls guaranteed).

## Decision

2026-12-13 status note: v1 is built on option 2 (AppleScript for Music and the Spotify desktop app), by the owner's instruction to focus on those two apps. No private API is used. Spotify artwork is not shown: Spotify only gives a web URL, and Nofy makes no network calls (`CLAUDE.md` rule 4). Browser media stays out of v1.

Pending the owner's choice among the options above. Whatever is chosen sits behind `NowPlayingProvider`; a private API gets its own file and an entry in `docs/PRIVATE-APIS.md`.
