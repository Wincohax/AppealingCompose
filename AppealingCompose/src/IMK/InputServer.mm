//
//  InputServer.mm
//  AppealingCompose
//
//  Created by Wincohax on 11/06/26.
//

#import "InputServer.hpp"
#import "AccentVariants.hpp"

NS_ASSUME_NONNULL_BEGIN

/*
 
 This was insane to make, after reading a lot of docs from Chinese authors and smashing my head to Apple docs I managed to crack the code.
 I wanna write this to advice anyone new who's trying to use the Apple IMK but doesn't know how to start.
 
 This file only handles the IMK interaction Logic, u must create this file and @interface InputServer : IMKInputController
 so you can interact with it. this works by overritting the base methods and adding your own logic or behavior to them.
 
 based on your use case inputText might be better but most of the things are not really clear in Apple Docs so
 try and smash your head to the wall until you find smth useful.
 
 */


/*

 Press and hold accents: macOS only shows the à á â popup for keyboard layouts, as soon as an input method
 is selected the keys come to us instead. So we rebuild it with the IMK candidates window: when a letter
 starts repeating we show its variants, 1-9 (or a click) replaces the letter that was typed.

 */

// One popup for the whole input method. Its state is shared too: some apps (like Terminal) send the next key
// through a different input controller than the one that opened the popup, and that one still has to close it.
static IMKCandidates *accentCandidates { nil };
// variants currently shown in the popup, nil when it's closed
static NSArray<NSString *> *accentOptions { nil };
// text field that opened the popup, the chosen variant goes back there
static __weak id accentClient { nil };

@implementation InputServer

- (void) commitComposition:(id)sender recieved:(std::string_view)charRecieved
{
    
    // Takes the string of the composer and makes it an NSString so we can use it.
    NSString *convertedChar = [NSString stringWithUTF8String:charRecieved.data()];
    
    // sends the new char 
    [sender insertText:convertedChar replacementRange:NSMakeRange(NSNotFound, NSNotFound)];
    
    
    KeyboardState::clearInputs();
    
   // threadState.store(false);
    
  //  [self callKeyListener];
    
}

// Everything good now.

/*
- (void) callKeyListener {
     if (!threadState){
        threadState.store(true);
        std::thread keyboardThread(&Keyboard::startKeyWatch, std::ref(kbState));
        keyboardThread.detach();
        return;
    }
}
 */


// both methods tells which window is currently on use, I'd rather not use them to do things as it can hang the window based on what u do.
- (void) activateServer:(id)sender
{
    
    NSLog(@"Server activated for %@", [sender bundleIdentifier]);
  
}

- (void) deactivateServer:(id)sender
{
    NSLog(@"Server deactivated for %@", [sender bundleIdentifier]);
    [self hideAccents];
}


// MARK: Press and hold accents

// Opens the popup when a letter with variants starts repeating. Returns YES if the event was handled.
- (BOOL) showAccentsIfHeld:(NSEvent *) event {
    if (!event.isARepeat || (event.modifierFlags & (NSEventModifierFlagCommand | NSEventModifierFlagControl | NSEventModifierFlagOption))){
        return NO;
    }

    NSArray<NSString *> *variants = AccentVariants()[event.characters];
    if (!variants){
        return NO;
    }

    if (!accentCandidates){
        accentCandidates = [[IMKCandidates alloc] initWithServer:[self server] panelType:kIMKSingleRowSteppingCandidatePanel];
    }

    accentOptions = variants;
    accentClient = [self client];
    [accentCandidates updateCandidates];
    [accentCandidates show:kIMKLocateCandidatesBelowHint];
    return YES;
}

// Key handling while the popup is open. Returns YES if the event was used by the popup.
- (BOOL) handleAccentKey:(NSEvent *) event {
    // holding the key keeps sending repeats, they shouldn't type anything
    if (event.isARepeat){
        return YES;
    }

    if (event.keyCode == kVK_Escape){
        [self hideAccents];
        return YES;
    }

    // 1-9 pick a variant
    NSInteger number = event.characters.integerValue;
    if (event.characters.length == 1 && number >= 1 && number <= (NSInteger)accentOptions.count){
        [self commitAccent:accentOptions[number - 1]];
        return YES;
    }

    // anything else closes the popup and is typed normally
    [self hideAccents];
    return NO;
}

// Replaces the letter that started the popup with the chosen variant
- (void) commitAccent:(NSString *) accent {
    id client = accentClient ?: [self client];
    NSRange selection = [client selectedRange];
    NSRange typedLetter = (selection.location != NSNotFound && selection.location > 0)
        ? NSMakeRange(selection.location - 1, 1)
        : NSMakeRange(NSNotFound, NSNotFound);

    [client insertText:accent replacementRange:typedLetter];
    [self hideAccents];
}

- (void) hideAccents {
    if (accentOptions){
        accentOptions = nil;
        accentClient = nil;
        [accentCandidates hide];
    }
}

// IMK asks for what to show in the candidates window
- (NSArray *) candidates:(id)sender {
    return accentOptions ?: @[];
}

// Clicking a variant in the popup
- (void) candidateSelected:(NSAttributedString *) candidateString {
    [self commitAccent:candidateString.string];
}


- (BOOL) checkComposeKeyPress: (nonnull NSEvent*) keyEvent {
    // NSLog(@"code pressed: %hu", keyEvent.keyCode);

    if (keyEvent.keyCode == KeyboardState::GetInstance()->targetKeyCode.load()){
            // pressing the compose key again starts a fresh sequence
            KeyboardState::clearInputs();
            KeyboardState::GetInstance()->turnOnKey();
            [self showComposingText];
            return YES;
    }
    return NO;
}

- (void) stopComposing {
    KeyboardState::clearInputs();
    KeyboardState::turnOffKey();
    [self clearComposingText];
}


// MARK: Composing text

// Shows what's been typed so far underlined at the cursor, like X11/Wayland preedit text.
// Right after the compose key there's nothing typed yet, so we show a dot.
- (void) showComposingText {
    std::string typed {};
    for (const std::string &input : KeyboardState::GetInstance()->registeredInputs) {
        typed += input;
    }

    NSString *text = typed.empty() ? @"·" : [NSString stringWithUTF8String:typed.c_str()];
    NSRange wholeText = NSMakeRange(0, text.length);
    NSAttributedString *marked = [[NSAttributedString alloc] initWithString:text attributes:[self markForStyle:kTSMHiliteSelectedRawText atRange:wholeText]];

    [[self client] setMarkedText:marked selectionRange:NSMakeRange(text.length, 0) replacementRange:NSMakeRange(NSNotFound, NSNotFound)];
}

- (void) clearComposingText {
    [[self client] setMarkedText:@"" selectionRange:NSMakeRange(0, 0) replacementRange:NSMakeRange(NSNotFound, NSNotFound)];
}

// IMK calls this when the text field loses focus mid sequence, the sequence is dropped like on X11
- (void) commitComposition:(id)sender {
    if (KeyboardState::getKeyStatus()){
        [self stopComposing];
    }
}


/*
- (BOOL)inputText:(NSString*)string client:(id)sender
{
    if (keypress){
        NSLog(@"Controller got: %@", string);
        return YES;
    }
    return NO;
}
 */


// Handles every input event it happens on the system, when it returns NO it doesn't intercept the keypress. when it
// returns YES it will intercept it.

- (BOOL) handleEvent:(NSEvent *) event client:(id) sender{
    
    KeyboardState *kbpointer { KeyboardState::GetInstance() };

    BOOL composeKeyPressed { [self checkComposeKeyPress:event] };

    if (event.type == NSEventTypeFlagsChanged){
        return NO;
    }

    // the accent popup gets the keys first while it's open
    if (accentOptions){
        if (composeKeyPressed){
            [self hideAccents];
        } else if ([self handleAccentKey:event]){
            return YES;
        }
    }

    // a non modifier compose key (like §) shouldn't end up as part of the sequence
    if (composeKeyPressed){
        return YES;
    }

    // First we check if our key is pressed, state is def in the h file.
    // When we're not composing, holding a letter can still open the accent popup.
    if (!KeyboardState::getKeyStatus()){
        return [self showAccentsIfHeld:event];
    }

    // Backspace, forward delete and escape stop the composition without typing anything
    if (event.keyCode == kVK_Delete || event.keyCode == kVK_ForwardDelete || event.keyCode == kVK_Escape){
        [self stopComposing];
        return YES;
    }

    // Command shortcuts (copy, paste...) cancel the composition and go through to the app
    if (event.modifierFlags & NSEventModifierFlagCommand){
        [self stopComposing];
        return NO;
    }

    // We get the char from it
    NSString *character = [event characters];
    NSLog(@"Controller got: %@", [event characters]);

    // some keys don't send any character, nothing to compose with
    if (character.length == 0){
        return YES;
    }

    //We convert it to a C++ string and get only the char we need.
    std::string characterTyped {[character UTF8String]};

    // we send it to the collector
    Keyboard::collector(KeyboardState::getKeyStatus(), characterTyped);

    // we save our result
    ComposeResult result {Composer::lookUpForChar(kbpointer->registeredInputs)};

    switch (result.status) {
        // no sequence starts with what was typed, we swallow the key and stop.
        case ComposeStatus::NoMatch:
            [self stopComposing];
            return YES;

        // if our result is smth we expect we commit the comp and reset the key state.
        case ComposeStatus::Composed:
            KeyboardState::turnOffKey();
            [self commitComposition:sender recieved:result.composedChar];
            return YES;

        // still a valid start of a sequence, wait for the next key
        case ComposeStatus::Pending:
            [self showComposingText];
            return YES;
    }

    return YES;
}


// Recognizes each keypress and (MOST) Modifier Keys
- (NSUInteger) recognizedEvents:(nonnull id)sender {
    return NSEventMaskKeyDown | NSEventMaskFlagsChanged;
}

@end


NS_ASSUME_NONNULL_END
