# Private and undocumented Apple APIs

Each entry: what it is, which file wraps it, why the public route is not enough, what happens when it breaks, and the macOS versions it was last checked on.

None in use yet. Now Playing v1 uses only documented AppleScript (Music, Spotify desktop app).

Candidate under study: the `MediaRemote` framework for system-wide Now Playing. Apple restricted it in macOS 15.4. The spike (`docs/spikes/todo/now-playing-source.md`) found it unreadable from an ad hoc signed app on macOS 27.2, so v1 does not use it; revisit if browser media (YouTube, Spotify web) is added.
