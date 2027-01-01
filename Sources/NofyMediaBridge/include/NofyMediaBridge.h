#ifndef NOFY_MEDIA_BRIDGE_H
#define NOFY_MEDIA_BRIDGE_H

// Entry points of the bridge. They are not called from Swift: the dylib is loaded into Apple's
// /usr/bin/perl, which calls them as XS subs (see SystemNowPlayingProvider and
// docs/PRIVATE-APIS.md).

// Prints one line per second on stdout describing the system Now Playing state, until the
// parent process goes away or stdout is closed.
void nofy_bridge_stream(void);

// Sends the command in the NOFY_MR_COMMAND environment variable (MediaRemote command number) and
// returns.
void nofy_bridge_send(void);

// Writes the playing item's artwork image bytes to stdout (nothing if there is none), then
// returns.
void nofy_bridge_artwork(void);

#endif
