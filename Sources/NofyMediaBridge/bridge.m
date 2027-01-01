// Reads the system Now Playing state through the private MediaRemote framework.
//
// macOS only answers this framework for Apple-signed callers, so Nofy (ad hoc signed) cannot call
// it directly. This dylib is loaded into /usr/bin/perl, which is Apple-signed, and the output
// goes to Nofy over a pipe. Nothing is read from disk or sent over the network.
//
// Output, one line per second. Fields are separated by the ASCII unit separator (0x1F):
//   none
//   playing|paused <bundle id> <title> <artist> <album> <elapsed s> <duration s> <timestamp s> <rate>
// <timestamp> is the Unix time at which <elapsed> was true.

#include "NofyMediaBridge.h"

#include <CoreFoundation/CoreFoundation.h>
#include <Foundation/Foundation.h>
#include <objc/message.h>
#include <dispatch/dispatch.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define SEP "\x1f"
#define TIMEOUT_NS (2 * NSEC_PER_SEC)
#define FRAMEWORK "/System/Library/PrivateFrameworks/MediaRemote.framework/MediaRemote"

typedef void (*GetInfoFn)(dispatch_queue_t, void (^)(CFDictionaryRef));
typedef void (*GetIsPlayingFn)(dispatch_queue_t, void (^)(Boolean));
typedef void (*GetClientFn)(dispatch_queue_t, void (^)(CFTypeRef));
typedef CFStringRef (*ClientStringFn)(CFTypeRef);
typedef Boolean (*SendCommandFn)(int, CFDictionaryRef);

static void *symbol(const char *name) {
  static void *handle;
  if (!handle) handle = dlopen(FRAMEWORK, RTLD_NOW);
  return handle ? dlsym(handle, name) : NULL;
}

static void copy_clean(CFTypeRef value, char *out, size_t size) {
  out[0] = '\0';
  if (!value || CFGetTypeID(value) != CFStringGetTypeID()) return;
  if (!CFStringGetCString((CFStringRef)value, out, (CFIndex)size, kCFStringEncodingUTF8)) {
    out[0] = '\0';
    return;
  }
  for (char *p = out; *p; p++) {
    if (*p == '\n' || *p == '\r' || *p == '\x1f') *p = ' ';
  }
}

static double number(CFDictionaryRef info, const char *key, double fallback) {
  CFStringRef k = CFStringCreateWithCString(NULL, key, kCFStringEncodingUTF8);
  CFTypeRef v = CFDictionaryGetValue(info, k);
  CFRelease(k);
  double result = fallback;
  if (v && CFGetTypeID(v) == CFNumberGetTypeID()) CFNumberGetValue(v, kCFNumberDoubleType, &result);
  return result;
}

static CFTypeRef value_for(CFDictionaryRef info, const char *key) {
  CFStringRef k = CFStringCreateWithCString(NULL, key, kCFStringEncodingUTF8);
  CFTypeRef v = CFDictionaryGetValue(info, k);
  CFRelease(k);
  return v;
}

static void emit_state(void) {
  GetInfoFn get_info = symbol("MRMediaRemoteGetNowPlayingInfo");
  GetIsPlayingFn get_playing = symbol("MRMediaRemoteGetNowPlayingApplicationIsPlaying");
  GetClientFn get_client = symbol("MRMediaRemoteGetNowPlayingClient");
  ClientStringFn bundle_of = symbol("MRNowPlayingClientGetBundleIdentifier");
  ClientStringFn parent_of = symbol("MRNowPlayingClientGetParentAppBundleIdentifier");
  if (!get_info || !get_playing) {
    puts("none");
    return;
  }

  dispatch_queue_t queue = dispatch_get_global_queue(QOS_CLASS_UTILITY, 0);
  __block CFDictionaryRef info = NULL;
  __block Boolean playing = false;
  char bundle_storage[256] = "";
  char *bundle = bundle_storage;

  dispatch_semaphore_t s1 = dispatch_semaphore_create(0);
  get_info(queue, ^(CFDictionaryRef d) {
    if (d) info = CFRetain(d);
    dispatch_semaphore_signal(s1);
  });
  if (dispatch_semaphore_wait(s1, dispatch_time(DISPATCH_TIME_NOW, TIMEOUT_NS)) != 0) {
    puts("none");
    return;
  }

  dispatch_semaphore_t s2 = dispatch_semaphore_create(0);
  get_playing(queue, ^(Boolean p) {
    playing = p;
    dispatch_semaphore_signal(s2);
  });
  dispatch_semaphore_wait(s2, dispatch_time(DISPATCH_TIME_NOW, TIMEOUT_NS));

  if (get_client && bundle_of) {
    dispatch_semaphore_t s3 = dispatch_semaphore_create(0);
    get_client(queue, ^(CFTypeRef client) {
      if (client) {
        CFStringRef parent = parent_of ? parent_of(client) : NULL;
        copy_clean(parent ? (CFTypeRef)parent : (CFTypeRef)bundle_of(client), bundle, sizeof bundle_storage);
      }
      dispatch_semaphore_signal(s3);
    });
    dispatch_semaphore_wait(s3, dispatch_time(DISPATCH_TIME_NOW, TIMEOUT_NS));
  }

  if (!info) {
    puts("none");
    return;
  }

  char title[512], artist[512], album[512];
  copy_clean(value_for(info, "kMRMediaRemoteNowPlayingInfoTitle"), title, sizeof title);
  copy_clean(value_for(info, "kMRMediaRemoteNowPlayingInfoArtist"), artist, sizeof artist);
  copy_clean(value_for(info, "kMRMediaRemoteNowPlayingInfoAlbum"), album, sizeof album);
  double elapsed = number(info, "kMRMediaRemoteNowPlayingInfoElapsedTime", 0);
  double duration = number(info, "kMRMediaRemoteNowPlayingInfoDuration", 0);
  double rate = number(info, "kMRMediaRemoteNowPlayingInfoPlaybackRate", playing ? 1 : 0);
  double stamp = (double)time(NULL);
  CFTypeRef date = value_for(info, "kMRMediaRemoteNowPlayingInfoTimestamp");
  if (date && CFGetTypeID(date) == CFDateGetTypeID()) {
    stamp = CFDateGetAbsoluteTime((CFDateRef)date) + kCFAbsoluteTimeIntervalSince1970;
  }
  CFRelease(info);

  if (title[0] == '\0' && artist[0] == '\0') {
    puts("none");
    return;
  }
  printf("%s" SEP "%s" SEP "%s" SEP "%s" SEP "%s" SEP "%.3f" SEP "%.3f" SEP "%.3f" SEP "%.3f\n",
         playing ? "playing" : "paused", bundle, title, artist, album, elapsed, duration, stamp, rate);
}

void nofy_bridge_stream(void) {
  pid_t parent = getppid();
  setvbuf(stdout, NULL, _IOLBF, 0);
  while (getppid() == parent && parent != 1) {
    emit_state();
    if (fflush(stdout) != 0) return;
    sleep(1);
  }
}

void nofy_bridge_send(void) {
  const char *raw = getenv("NOFY_MR_COMMAND");
  SendCommandFn send = symbol("MRMediaRemoteSendCommand");
  if (!raw || !send) return;
  send(atoi(raw), NULL);
  usleep(500000);
}

// Writes the playing item's artwork (the image file bytes, usually JPEG) to stdout, or nothing.
void nofy_bridge_artwork(void) {
  @autoreleasepool {
    if (!symbol("MRMediaRemoteGetNowPlayingInfo")) return;  // loads the framework
    Class request = NSClassFromString(@"MRNowPlayingRequest");
    SEL ask = NSSelectorFromString(@"requestNowPlayingItemArtworkWithCompletion:");
    SEL bytes = NSSelectorFromString(@"imageData");
    if (!request) return;
    id instance = [[request alloc] init];
    if (![instance respondsToSelector:ask]) return;

    __block NSData *image = nil;
    dispatch_semaphore_t done = dispatch_semaphore_create(0);
    void (^completion)(id) = ^(id artwork) {
      if (artwork && [artwork respondsToSelector:bytes]) {
        id data = ((id (*)(id, SEL))objc_msgSend)(artwork, bytes);
        if ([data isKindOfClass:[NSData class]]) image = data;
      }
      dispatch_semaphore_signal(done);
    };
    ((void (*)(id, SEL, id))objc_msgSend)(instance, ask, completion);
    dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, TIMEOUT_NS));
    if (image.length > 0) {
      fwrite(image.bytes, 1, image.length, stdout);
      fflush(stdout);
    }
  }
}
