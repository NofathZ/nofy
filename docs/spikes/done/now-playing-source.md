# Spike: Now Playing source on macOS 27.2

**Status: released v0.3.0.**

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

## 2027-01-01 status note: browser media, follow-up spike and decision

Moved to `in-progress/`: browser media is being built on `feat/browser-now-playing`. The owner approved the private-API route (option 1 above) on the condition that Music and Spotify stay on AppleScript as the fallback. The owner's Mac is the only target for now; a public distribution would need this decision revisited.

### What the Control Center widget does

macOS 27.3.1 (26C91), Brave playing YouTube, read-only. Browsers publish their media to macOS; the `mediaremoted` daemon holds one system-wide state; Control Center links the private `MediaRemote.framework`, holds the entitlement `com.apple.mediaremote.send-commands`, and reads that state. The browser icon is the bundle ID of the client (`com.brave.Browser`). Data available for the playing tab: title, artist, album (empty), duration (`inf` on live streams), elapsed time with a timestamp, playback rate, artwork size, MIME type and an identifier (no image bytes).

### Who is allowed to read it

| Caller | Result |
| --- | --- |
| Script run through the Apple-signed `swift` interpreter | Full data |
| The same code compiled and ad hoc signed (how Nofy is built) | `nil` client, not playing, no info |
| Ad hoc signed dylib loaded into `/usr/bin/perl` from a constructor (first try) | Loads and runs, callback never fires. The cause was the test: callbacks cannot be waited for from inside `dlopen` |
| Ad hoc signed dylib loaded into `/usr/bin/perl`, exported function installed as an XS sub (`DynaLoader::dl_install_xsub`) and called after load | Full data. This is the route used |
| An ad hoc signed binary using the real `SystemNowPlayingProvider` and the real dylib | Full data; no helper left running after `shutdown()` |

Not determined: what exactly the daemon checks (entitlement, platform-binary flag, or signing identity). A Developer ID build was not tried; since the daemon looks to be trusting Apple identity rather than any valid signature, it is not expected to help, and it would need the owner's signing setup (`CLAUDE.md` rule 1).

### Commands

`MRMediaRemoteSendCommand` from the same perl host worked: pause then play (commands 1 and 0) changed Music's state as read back one second later. The app uses toggle / next / previous (2, 4, 5). The command goes to the system's active client, which was Music, not the browser tab that had been reading as playing a moment before. Next / previous were not sent (they would skip the owner's track); they use the same call. Not checked from a browser tab.

### Decision

Option 1, as `NofyMediaBridge` + `SystemNowPlayingProvider`, recorded in `docs/PRIVATE-APIS.md`. Read-only data is a one-line-per-second stream; commands and artwork are one-shot processes.

Correction, same day: this section first said artwork bytes are not available and the tile would show the app icon. That was wrong. The info dictionary only carries artwork metadata, but `MRNowPlayingRequest` (an instance, `requestNowPlayingItemArtworkWithCompletion:`) returns an `MRArtwork` whose `imageData` is the image. Found after the owner pointed at Control Center showing the picture. Through the bridge in Apple's perl it returned a 10,001-byte 150 × 83 JPEG of the playing YouTube tab.

### QC (this branch, 2027-01-01)

| Check | Result |
| --- | --- |
| Unit tests (parser, provider with stand-in helpers, composite ordering, settings) | 91 tests pass, three runs in a row |
| Lint | Clean |
| Real dylib through perl: stream, 3 lines | Passed, Brave tab and Music both read |
| Real dylib through perl: pause and play | Passed (Music) |
| Ad hoc signed binary with the real provider | Passed |
| Release build contains the dylib, exports only the two bridge functions, and the app binary does not link it | Passed |

The UI check in the running app is recorded in the PR body.
