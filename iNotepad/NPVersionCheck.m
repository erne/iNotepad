//
//  NPVersionCheck.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 19-05-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPVersionCheck.h"

@interface NPVersionCheck ()

@property (strong, nonatomic) NPVersionCheckWindowController *versionCheckWindowController;

@end

@implementation NPVersionCheck

- (void)updateAvailable
{
    
    NSString *versionToSkip = [[NSUserDefaults standardUserDefaults] valueForKey:kSkipUpdateVersion];
    if ([versionToSkip isEqualToString:[self lastVersion]]) {
        // user decided to skip this version update
        return;
    }
    
    if (!self.versionCheckWindowController) {
        
		// init the about controller
        self.versionCheckWindowController = [[NPVersionCheckWindowController alloc] init];
        self.versionCheckWindowController.delegate = self;
        
    }
    
    if (self.versionCheckWindowController.window) {
        
        self.versionCheckWindowController.window.title = self.versionDictionary[kVersionCheckTitleTextKey];
        self.versionCheckWindowController.messageTextField.stringValue = self.versionDictionary[kVersionCheckInfoTextKey];
        
//        self.versionCheckWindowController.titleLabel.stringValue = self.versionDictionary[kVersionCheckTitleTextKey];
//        
//        NSString *lastAppVersionString = self.versionDictionary[kVersionCheckLastVersionKey];
//        NSString *appVersionString = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"];
//        NSString *detailsString = NSLocalizedStringFromTable(@"New version is %@, you have %@.", @"Registration", @"New version description");
//        detailsString = [NSString stringWithFormat:detailsString, lastAppVersionString, appVersionString];
//        self.versionCheckWindowController.detailsLabel.stringValue = detailsString;
//        
//        self.versionCheckWindowController.messageTextField.stringValue = self.versionDictionary[kVersionCheckInfoTextKey];
        
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.versionCheckWindowController showWindow:self];
        });
        
    }

}

#pragma mark - NPVersionCheckWindowControllerDelegate

- (void)downloadUpdate
{
    
    NSURL *downloadURL = [NSURL URLWithString:self.versionDictionary[kVersionCheckDownloadURLKey]];
    
    [[NSWorkspace sharedWorkspace] openURL:downloadURL];
    
}

- (void)disableVersionCheck
{
    
    [NSAlert showSheetModalForWindow:nil
                             message:NSLocalizedStringFromTable(@"Version checking disabled.", @"Registration", @"Version checking disabled")
                     informativeText:NSLocalizedStringFromTable(@"You can enable version checking at any time in the preferences panel.", @"Registration", @"Version checking disabled details")
                          alertStyle:NSInformationalAlertStyle
                   cancelButtonTitle:nil
                   otherButtonTitles:@[NSLocalizedString(@"OK", @"OK"),
                                       NSLocalizedStringFromTable(@"Enable Checking", @"Registration", @"Enable Checking")]
              suppressionButtonTitle:nil
                           onDismiss:^(NSInteger buttonIndex, BOOL suppress) {
                               if (buttonIndex == NSModalResponseOK) {
                                   // disable check here
                                   [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:NO]
                                                                             forKey:kAutoCheckForUpdates];
                               }
                           }
                            onCancel:nil];
    
}

- (NSString *)lastVersion
{
    
    return self.versionDictionary[kVersionCheckLastVersionKey];
    
}

- (void)controllerWillCloseWindow:(NSWindowController *)controller
{
    
    // get rid of closed window controllers
    self.versionCheckWindowController = nil;
    
}

@end
