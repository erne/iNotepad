//
//  NPDocumentController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPWindowControllerDelegate.h"
#import "NPDocument.h"

#if defined (USE_PADDLE) || defined (CHECK_PADDLE)
#import "Paddle/Paddle.h"
//#import <Paddle/PaddleAnalyticsKit.h>

/*!
 @class NPDocumentController
 
 A subclass of NSDocumentController that will be the app delegate to handle some application wide functionalities such as the History menu, the default style and the password setting as well as several utility windows such as Preferences, Welcome etc..
 */
@interface NPDocumentController : NSDocumentController <NSApplicationDelegate, NSMenuDelegate, NPWindowControllerDelegate, PaddleDelegate>
#else

/*!
 @class NPDocumentController
 
 A subclass of NSDocumentController that will be the app delegate to handle some application wide functionalities such as the History menu, the default style and the password setting as well as several utility windows such as Preferences, Welcome etc..
 */
@interface NPDocumentController : NSDocumentController <NSApplicationDelegate, NSMenuDelegate, NPWindowControllerDelegate>
#endif

/*!
 @var historyMenu
 
 The History menu hook is used to set the proper delegate whenever the frontmost document changes.
 */
@property (weak) IBOutlet NSMenu *historyMenu;

/*!
 @var shareMenu
 
 The Share menu hook is used to set the proper delegate whenever the frontmost document changes.
 */
@property (weak) IBOutlet NSMenu *shareMenu;

- (IBAction)openURL:(id)sender;

/*!
 @var defaultStringAttributes
 
 The default style for the note stored application wide into the user defaults.
 */
@property (strong, nonatomic) NSDictionary *defaultStringAttributes;

/*!
 Open the Welcome window.
 */
- (IBAction)showWelcome:(id)sender;
/*!
 Open the Prefrences window.
 */
- (IBAction)showPreferencesPanel:(id)sender;
/*!
 Open the About window.
 */
- (IBAction)showAboutPanel:(id)sender;
/*!
 Open the License Agreement window.
 */
- (IBAction)showLicenseAgreement:(id)sender;
/*!
 Open the Acknowledgments window.
 */
- (IBAction)showAcknowledgments:(id)sender;

/*!
 Exposed for bindings in Prefs panel.
 */
@property (strong, nonatomic) NSString *userName;

// registration

/*!
 Flag to retrieve the registered status of the app.
 */
@property (readwrite) BOOL isCool;

/*!
 Method to check if Category creation limit for unregistered app has been reached.
 @param categoriesToAdd
 The number of categories user wants to add.
 @param showWarning
 Flag whether a warning should be displayed.
 */
- (BOOL)checkAddCategoryRegistrationLimit:(NSInteger)categoriesToAdd showWarning:(BOOL)showWarning;

- (NSURL *)applicationSupportFolder;

#ifdef REG_REQUIRED
#ifndef TIME_TRIAL

// unregistered feature warning
- (void)unregisteredFeatureWarning:(unregisteredFeature)feature;

#endif // !TIME_TRIAL

#ifndef XSTORE

/*!
 Method to remove the app registration.
 */
- (IBAction)unCool:(id)sender;

#ifdef USE_PADDLE

- (void)buyWithWindow:(NSWindow *)window;
- (void)coolWithDictionary:(NSDictionary *)coolDictionary inWindow:(NSWindow *)window;

#else

/*!
 Method to register the app.
 @param coolDictionary
 A dictionary object containing the registration data.
 */
- (BOOL)coolWithDictionary:(NSDictionary *)coolDictionary;

#endif //USE_PADDLE

/*!
 Method to check if the app is up to date.
 */
- (IBAction)checkVersion:(id)sender;

#elif defined XSTORE_LITE

- (void)purchase;
- (void)restorePurchase;

#endif // !XSTORE

#endif // REG_REQUIRED

@end
