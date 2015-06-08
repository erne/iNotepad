//
//  NPVersionCheckWindowController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 19-05-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPVersionCheckWindowController.h"

@interface NPVersionCheckWindowController ()

@end

// context constants to deal with KVO
//static void* const KVO_CONTEXT_AUTO_CHECK_FOR_UPDATES = (void *)@"KVO_CONTEXT_AUTO_CHECK_FOR_UPDATES";

@implementation NPVersionCheckWindowController

- (NSString *)windowNibName
{
    
    return @"NPVersionCheckWindow";
    
}

- (id)initWithWindow:(NSWindow *)window
{
    self = [super initWithWindow:window];
    if (self) {
        // Initialization code here.
    }
    return self;
}

- (void)windowDidLoad
{
    [super windowDidLoad];
    
	// center the window
	[[self window] center];
    
//    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
//    BOOL autoCheckEnabled = [defaults boolForKey:kAutoCheckForUpdates];
//    if (!autoCheckEnabled) {
//        [self.checkButton setTitle:NSLocalizedStringFromTable(@"Enable Checking", @"Registration", @"Enable Checking")];
//        [self.checkButton setToolTip:NSLocalizedStringFromTable(@"Enable automatic check for updates", @"Registration", @"Enable automatic check for updates")];
//    }
//
//    [defaults addObserver:self
//               forKeyPath:kAutoCheckForUpdates
//                  options:NSKeyValueObservingOptionNew
//                  context:KVO_CONTEXT_AUTO_CHECK_FOR_UPDATES];
    
}

//- (void)dealloc
//{
//    
//    [[NSUserDefaults standardUserDefaults] removeObserver:self
//                                               forKeyPath:kAutoCheckForUpdates];
//    
//}

//- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
//{
//
//    if (context == KVO_CONTEXT_AUTO_CHECK_FOR_UPDATES) {
//        BOOL autoCheckEnabled = [change[NSKeyValueChangeNewKey] boolValue];
//        if (autoCheckEnabled) {
//            [self.checkButton setTitle:NSLocalizedString(@"Disable Checking", @"Disable Checking")];
//            [self.checkButton setToolTip:NSLocalizedString(@"Disable automatic check for updates", @"Disable automatic check for updates")];
//        } else {
//            [self.checkButton setTitle:NSLocalizedString(@"Enable Checking", @"Enable Checking")];
//            [self.checkButton setToolTip:NSLocalizedString(@"Enable automatic check for updates", @"Enable automatic check for updates")];
//        }
//    }
//    
//    
//}

#pragma mark Window delegate
- (void)windowWillClose:(NSNotification *)notification
{
    
    [self.delegate controllerWillCloseWindow:self];
	
}

- (IBAction)toggleVersionCheck:(id)sender {
    
    BOOL autoCheckEnabled = ![[NSUserDefaults standardUserDefaults] boolForKey:kAutoCheckForUpdates];
    [[NSUserDefaults standardUserDefaults] setBool:autoCheckEnabled forKey:kAutoCheckForUpdates];
    
}

- (IBAction)skipThisVersionAction:(id)sender {
    
    [[NSUserDefaults standardUserDefaults] setValue:[self.delegate lastVersion]
                                             forKey:kSkipUpdateVersion];
    
    [self close];
    
}

- (IBAction)laterAction:(id)sender {
    
    [self close];
    
}

- (IBAction)downloadAction:(id)sender {
    
    [self.delegate downloadUpdate];
    
    [self close];
    
}

@end
