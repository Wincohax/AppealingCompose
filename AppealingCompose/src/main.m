//
//  main.m
//  AppealingCompose
//
//  Created by Wincohax on 11/06/26.
//
#import <Cocoa/Cocoa.h>
#import <InputMethodKit/InputMethodKit.h>
#import <Carbon/Carbon.h>
#import "ComposerAdapter.h"
#import "AppealingCompose-Swift.h"

NSString* connectionName = @"AppealingCompose";
IMKServer* server;

/*
 Apps that were already connected to a previous run of the input method (after a restart, a crash or an Xcode run)
 keep talking to the dead process and ignore every key. Switching to the keyboard layout and back makes macOS
 tell every app the input source changed, so they open a fresh connection to this process.
 */
static void ReconnectExistingClients(void) {
    TISInputSourceRef current = TISCopyCurrentKeyboardInputSource();
    if (!current) {
        return;
    }

    NSString *currentID = (__bridge NSString *)TISGetInputSourceProperty(current, kTISPropertyInputSourceID);
    NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier];

    // only needed when we are the selected input source
    if (bundleID && [currentID hasPrefix:bundleID]) {
        TISInputSourceRef layout = TISCopyCurrentASCIICapableKeyboardLayoutInputSource();
        if (layout) {
            OSStatus away = TISSelectInputSource(layout);
            OSStatus back = TISSelectInputSource(current);
            if (away != noErr || back != noErr) {
                NSLog(@"Couldn't reselect the input source to reconnect apps (%d, %d)", (int)away, (int)back);
            }
            CFRelease(layout);
        }
    }

    CFRelease(current);
}

/*
 Run by the installer as `AppealingCompose --install`: registers this copy with the system and enables it,
 so it shows up in the input menu right away instead of after logging out. Returns the exit code.
 */
static int RegisterInputSource(void) {
    NSBundle *bundle = [NSBundle mainBundle];
    OSStatus registered = TISRegisterInputSource((__bridge CFURLRef)bundle.bundleURL);
    if (registered != noErr) {
        NSLog(@"Couldn't register the input source (%d)", (int)registered);
        return 1;
    }

    NSDictionary *filter = @{ (__bridge NSString *)kTISPropertyBundleID: bundle.bundleIdentifier };
    NSArray *sources = CFBridgingRelease(TISCreateInputSourceList((__bridge CFDictionaryRef)filter, true));

    for (id source in sources) {
        TISInputSourceRef inputSource = (__bridge TISInputSourceRef)source;
        OSStatus enabled = TISEnableInputSource(inputSource);
        if (enabled != noErr) {
            NSLog(@"Couldn't enable the input source (%d)", (int)enabled);
        }
    }

    return sources.count > 0 ? 0 : 1;
}

int main(int argc, char * argv[]) {
    @autoreleasepool{
        // installer mode, register and quit without starting the input method
        if (argc > 1 && strcmp(argv[1], "--install") == 0) {
            return RegisterInputSource();
        }

        server = [[IMKServer alloc] initWithName:(NSString*)connectionName bundleIdentifier:[[NSBundle mainBundle] bundleIdentifier]];
        NSString *ComposeFilePath = [[NSBundle mainBundle] pathForResource:@"Compose" ofType:@"pre"];
        
        ComposerAdapter *adapter = [[ComposerAdapter alloc] init];
        
        [adapter loadSequences:ComposeFilePath];
        
        [AppDelegateGUI initializeGUI];

        // once the server is up and running, make already open apps connect to it
        dispatch_async(dispatch_get_main_queue(), ^{
            ReconnectExistingClients();
        });

        [[NSApplication sharedApplication] run];

  }
  return 0;
}
