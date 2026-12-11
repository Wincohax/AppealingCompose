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

int main(int argc, char * argv[]) {
    @autoreleasepool{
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
