//
//  NPDocumentController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPWindowControllerDelegate.h"

/*!
 @class NPDocumentController
 
 A subclass of NSDocumentController that will be the app delegate to handle some application wide functionalities such as the History menu, the default style and the password setting as well as several utility windows such as Preferences, Welcome etc..
 */
@interface NPDocumentController : NSDocumentController <NSApplicationDelegate, NSMenuDelegate, NPWindowControllerDelegate>

/*!
 @var historyMenu
 
 The History menu hook is used to set the proper delegate whenever the frontmost document changes.
 */
@property (weak) IBOutlet NSMenu *historyMenu;

- (IBAction)openURL:(id)sender;

/*!
 @var defaultStringAttributes
 
 The default style for the note stored application wide into the user defaults.
 */
@property (strong, nonatomic) NSDictionary *defaultStringAttributes;

- (IBAction)showWelcome:(id)sender;
- (IBAction)showPreferencesPanel:(id)sender;
- (IBAction)showAboutPanel:(id)sender;
- (IBAction)showLicenseAgreement:(id)sender;
- (IBAction)showAcknowledgments:(id)sender;

/*!
 Exposed for bindings in Prefs panel
 */
@property (strong, nonatomic) NSString *userName;

#ifndef XSTORE

// registration
@property (readwrite) BOOL isCool;
- (IBAction)unCool:(id)sender;
- (IBAction)checkVersion:(id)sender;

- (BOOL)coolWithDictionary:(NSDictionary *)coolDictionary;

#endif // !XSTORE

@end
