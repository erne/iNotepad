//
//  NPDocumentController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPWindowControllerDelegate.h"

@interface NPDocumentController : NSDocumentController <NSApplicationDelegate, NSMenuDelegate, NPWindowControllerDelegate>

// hook the history menu
@property (weak) IBOutlet NSMenu *historyMenu;

// Text style properties
@property (strong, nonatomic) NSDictionary *defaultStringAttributes;

// KVO access to security vars
@property (readwrite) BOOL requirePassword;
@property (readwrite, copy) NSString *password;

- (IBAction)showWelcome:(id)sender;
- (IBAction)showPreferencesPanel:(id)sender;
- (IBAction)showAboutPanel:(id)sender;
- (IBAction)showLicenseAgreement:(id)sender;
- (IBAction)showAcknowledgments:(id)sender;

@end
