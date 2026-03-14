//
//  NPDocumentController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPDocumentController.h"
#import "NPNoteDataProvider.h"
#import "NPWelcomeWindowController.h"
#import "NPRecentDocumentsWindowController.h"
#import "NPPreferencesWindowController.h"
#import "NPAboutPanelController.h"
#import "NPMessageWindowController.h"
#import "NPMainWindowController.h"
#import "NSAlert+Blocks.h"

//#import "RVNReceiptValidation.h"

//#import "NPSharewareReminderWindowController.h"
#ifndef XSTORE_FULL

#import "NPTeaser.h"

#endif  // XSTORE_FULL

#ifndef XSTORE

#import "kCheckPreferences.h"
#import "NPVersionCheck.h"

#elif defined XSTORE_LITE

#import "NPStoreKitManager.h"

#endif // !XSTORE

@interface NPDocumentController ()

// documents handling
- (void)documentActivateNotification:(NSNotification *)notification;
- (void)documentDeactivateNotification:(NSNotification *)notification;

// Font handling
- (void)handleDefaultFontChange:(NSNotification *)aNotification;

// registration

#ifdef REG_REQUIRED

- (void)updateCoolMenuState;

#ifndef XSTORE
- (NSURL *)coolFileUrl;
//- (NSURL *)applicationSupportFolder;
- (BOOL)checkPreferences:(NSURL *)preferencesURL;

// version check
- (void)setCheckTimer:(BOOL)activate;
- (void)checkTimerAction;
@property (strong, nonatomic) NSTimer *versionCheckTimer;

#elif defined XSTORE_LITE

- (BOOL)checkInAppPurchase;
- (void)AppStoreStateChanged:(NSNotification *)notification;

#endif // !XSTORE

#endif  // registration required

@property (strong, nonatomic) NPWelcomeWindowController *welcomeWindowController;
@property (strong, nonatomic) NPRecentDocumentsWindowController *recentDocumentsWindowController;
@property (strong, nonatomic) NPPreferencesWindowController *preferencesWindowController;
@property (strong, nonatomic) NPAboutPanelController *aboutPanelController;
@property (strong, nonatomic) NPMessageWindowController *licenseAgreementController;
@property (strong, nonatomic) NPMessageWindowController *acknowledgmentsController;

@end

@implementation NPDocumentController

NSString * const kCoolFileName = @"Reg.bin";
NSString * const kCompanyFolderName = @"Apimac";
NSString * const kApplicationFolderName = @"iNotepad";

// set up all the initial defaults here
+ (void)initialize
{
    
	// create a dictionary
	NSMutableDictionary *defaults = [NSMutableDictionary dictionary];
	
	// init launches info
	[defaults setObject:[NSNumber numberWithInteger:0] forKey:kTimesLaunched];
	
    // init file creation info
    [defaults setObject:[NSNumber numberWithInteger:0] forKey:kTimesCreated];
    
	// init show Welcome
	[defaults setObject:[NSNumber numberWithBool:YES] forKey:kShowWelcomeKey];
	
	// init print page header and footer
	[defaults setObject:[NSNumber numberWithBool:NO] forKey:kNumberPagesWhenPrinting];
	
	// init print page top / bottom margins
	[defaults setObject:[NSNumber numberWithFloat:72.0] forKey:kTopBottomPrintMargins];
	// init print page left / right margins
	[defaults setObject:[NSNumber numberWithFloat:72.0] forKey:kLeftRightPrintMargins];
	
	// init default note style
    NSError __autoreleasing *error = nil;
    NSData *defaultFontData = [NSKeyedArchiver archivedDataWithRootObject:[NSFont systemFontOfSize:[NSFont systemFontSize]]
                                                    requiringSecureCoding:YES
                                                                    error:&error];
    if (error) {
        NSLog(@"failed to archive font: %@", error);
    }
	[defaults setObject:defaultFontData forKey:kDefaultFontKey];

    NSData *defaultFontColor = [NSKeyedArchiver archivedDataWithRootObject:[NSColor blackColor]
                                                     requiringSecureCoding:YES
                                                                     error:&error];
	[defaults setObject:defaultFontColor forKey:kDefaultFontColorKey];
    
    // init default paragraph style
    NSData *defaultParagraphStyle = [NSKeyedArchiver archivedDataWithRootObject:[NSParagraphStyle defaultParagraphStyle]
                                                          requiringSecureCoding:YES
                                                                          error:&error];
    if (error) {
        NSLog(@"failed to archive paragraph style: %@", error);
    }
    [defaults setObject:defaultParagraphStyle forKey:kDefaultParagraphStyleKey];

	// store an initial value for ruler units identifier
	[defaults setObject:@"Inches" forKey:kRulerUnitsKey];
	
	// store an initial value for export file type
	[defaults setObject:(NSString *)kUTTypeRTF forKey:kExportFileTypeKey];
	
	// store an initial value for export file encoding
	[defaults setObject:[NSNumber numberWithUnsignedInt:NSUTF8StringEncoding] forKey:kExportFileEncodingKey];
	
	// store an initial value for export add extension checkox
	[defaults setObject:[NSNumber numberWithBool:YES] forKey:kExportAddExtensionKey];
	
	// store an initial value for alternate rows in notes list
	[defaults setObject:[NSNumber numberWithBool:NO] forKey:kAlternateRowsInNotesListKey];
    
#ifndef XSTORE
    
    [defaults setObject:[NSNumber numberWithBool:YES] forKey:kAutoCheckForUpdates];
    [defaults setObject:@"" forKey:kSkipUpdateVersion];
//    [defaults setObject:nil forKey:kLastUpdatesCheck];
    
#endif // !XSTORE
	
	// register the value
	[[NSUserDefaults standardUserDefaults] registerDefaults:defaults];
    
}

- (void)dealloc
{

    // remove observations
    
#ifndef XSTORE
    
    [[NSUserDefaults standardUserDefaults] removeObserver:self
                                               forKeyPath:kAutoCheckForUpdates];
    
#endif // !XSTORE
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];

}

- (BOOL)applicationSupportsSecureRestorableState:(NSApplication *)app
{
    return YES;
}

// override the addDocument method
- (void)addDocument:(NSDocument *)document
{
    
    // we don't want no Welcome window when a document is open
    [self.welcomeWindowController close];
    // we don't want no Recents window when a document is open
    [self.recentDocumentsWindowController close];
 
    // now let super do the job
    [super addDocument:document];
    
}


#ifndef XSTORE

- (void)observeValueForKeyPath:(NSString *)keyPath
                      ofObject:(id)object
                        change:(NSDictionary *)change
                       context:(void *)context
{
    
    if (keyPath == kAutoCheckForUpdates) {
        
        BOOL doCheck = [change[NSKeyValueChangeNewKey] boolValue];
        
        [self setCheckTimer:doCheck];
        
    }
    
}

#endif // !XSTORE

#pragma mark - private methods

// keep the default note style up to date here
- (void)handleDefaultFontChange:(NSNotification *)aNotification
{
    
	// the prefs window will notify us for default note attributes change
    NSDictionary *attributes = aNotification.userInfo;
    
    NSFont *defaultFont = attributes[NSFontAttributeName];
    if (!defaultFont) {
        defaultFont = self.defaultStringAttributes[NSFontAttributeName];
    }
    NSColor *defaultFontColor = attributes[NSForegroundColorAttributeName];
    if (!defaultFontColor) {
        defaultFontColor = self.defaultStringAttributes[NSForegroundColorAttributeName];
    }
//    NSParagraphStyle *defaultParagraphStyle = attributes[NSParagraphStyleAttributeName];
//    if (!defaultParagraphStyle) {
//        defaultParagraphStyle = self.defaultStringAttributes[NSParagraphStyleAttributeName];
//    }
    
    self.defaultStringAttributes = @{NSFontAttributeName : defaultFont,
                                     NSForegroundColorAttributeName : defaultFontColor};
	
}

#pragma mark - registration

- (BOOL)checkAddCategoryRegistrationLimit:(NSInteger)categoriesToAdd showWarning:(BOOL)showWarning
{

#ifdef REG_REQUIRED
#ifndef TIME_TRIAL

    return [self.currentDocument checkAddCategoryRegistrationLimit:categoriesToAdd showWarning:showWarning];
    
#endif // #if !TIME_TRIAL
#endif // #if REG_REQUIRED

    return YES;
    
}

#ifdef REG_REQUIRED

- (void)updateCoolMenuState
{
    
#ifdef TIME_TRIAL
    BOOL hide = NO;
#else
    BOOL hide = !self.isCool;
#endif  // TIME_TRIAL
    
    // init a menu object
    NSMenu *theMenu;
    
    // the File menu
    theMenu = [[[NSApp mainMenu] itemWithTag:201] submenu];
    // Require Password
    [[theMenu itemWithTag:1] setHidden:hide];
    
    // the Edit menu
    theMenu = [[[NSApp mainMenu] itemWithTag:301] submenu];
    // Edit Image
    [[theMenu itemWithTag:2] setHidden:hide];
    
    // the Notes menu
    theMenu = [[[NSApp mainMenu] itemWithTag:401] submenu];
    // Open in Separate Window
    [[theMenu itemWithTag:1] setHidden:hide];
    
    // the View menu
    theMenu = [[[NSApp mainMenu] itemWithTag:601] submenu];
    // Toggle tags
    [[theMenu itemWithTag:1] setHidden:hide];
    
}

#ifndef TIME_TRIAL
- (void)unregisteredFeatureWarning:(unregisteredFeature)feature
{
    
    NSString *appName = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"];
    NSString *message = nil;
    NSString *infoString = nil;
    NSWindow *window = nil;
    
    if (feature == addNoteFeature) {
        
        message = NSLocalizedStringFromTable(@"Create an unlimited number of notes", @"Registration", @"Create an unlimited number of notes");
        infoString = [NSString stringWithFormat:NSLocalizedStringFromTable(@"With the basic version of %@ you can create a limited number of notes for each notepad file. You can remove this limitation by upgrading to full version.", @"Registration", @"Create an unlimited number of notes message"), appName];
        //, MAX_NOTES_LIMIT];
        window = [self.currentDocument mainWindow];
        
    } else if (feature == addFileFeature) {
        
        message = NSLocalizedStringFromTable(@"Create an unlimited number of notepad files", @"Registration", @"Create an unlimited number of notepad files");
        infoString = [NSString stringWithFormat:NSLocalizedStringFromTable(@"With the unregistered version of %@ you can create up to %d notepad files per day. You can remove this limitation by upgrading to full version.", @"Registration", @"Create an unlimited number of notepad files message"), appName, MAX_FILES_LIMIT];
        
    } else if (feature == addCategoryFeature) {
        
        message = NSLocalizedStringFromTable(@"Create custom tags", @"Registration", @"Create custom tags");
//        message = NSLocalizedStringFromTable(@"Create an unlimited number of tags", @"Registration", @"Create an unlimited number of tags");
        infoString = [NSString stringWithFormat:NSLocalizedStringFromTable(@"With the basic version of %@ you cannot create custom tags. You can remove this limitation by purchasing the full version.", @"Registration", @"Cannot create custom tags message"), appName]; //, MAX_CATEGORIES_LIMIT];
//        infoString = [NSString stringWithFormat:NSLocalizedStringFromTable(@"With the basic version of %@ you can create a limited number of tags for each notepad file. You can remove this limitation by upgrading to full version.", @"Registration", @"Create an unlimited number of tags message"), appName]; //, MAX_CATEGORIES_LIMIT];
        window = [self.currentDocument keyWindow];
        
    }
    
#ifdef XSTORE_LITE
    
    NSString *purchaseButtonText = NSLocalizedString(@"More Info…", @"More Info…");
    
#else

    NSString *purchaseButtonText = [NSString stringWithFormat:NSLocalizedStringFromTable(@"Purchase %@…", @"Registration", @"Purchase button"), appName];
   
#endif
    
    [NSAlert showSheetModalForWindow:window
                             message:message
                     informativeText:infoString
                          alertStyle:NSAlertStyleWarning
                   cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
                   otherButtonTitles:@[purchaseButtonText]
              suppressionButtonTitle:nil
                           onDismiss:^(NSInteger buttonIndex, BOOL suppress) {
                               
                               if (buttonIndex == 0) {
#ifdef XSTORE_LITE
                                   
                                   [self showPreferencesPanel:[[NPTagMessenger alloc] initWithTag:3]];
//                                   NPTeaser *teaser = [[NPTeaser alloc] init];
//                                   [teaser showWindow:self];

#else
                                   
                                   NPTagMessenger *messenger = [[NPTagMessenger alloc] initWithTag:storeURL];
                                   [self openURL:messenger];
                                   
#endif
                               }
                               
                           }
                            onCancel:nil];
    
    
}
#endif // !TIME_TRIAL

#ifdef XSTORE_LITE

- (BOOL)checkInAppPurchase
{
    
    return [[NPStoreKitManager sharedInstance] purchased];
    
}

- (void)AppStoreStateChanged:(NSNotification *)notification
{
    
    SKPaymentTransaction *transaction = notification.object;
    if (transaction.transactionState == SKPaymentTransactionStatePurchased ||
        transaction.transactionState == SKPaymentTransactionStateRestored) {
        dispatch_async(dispatch_get_main_queue(), ^{
            // register the app
            self.isCool = YES;
            [self updateCoolMenuState];

        });
    }
    
}

#else

- (NSURL *)applicationSupportFolder
{
	
	NSError *error = nil;
	NSFileManager *fileManager = [NSFileManager defaultManager];
	NSURL *applicationSupportFolder = nil;
    
	NSURL *applicationSupportURL = [fileManager URLForDirectory:NSApplicationSupportDirectory
													   inDomain:NSUserDomainMask
											  appropriateForURL:NULL
														 create:YES
														  error:&error];
	
	if (error) {
        
        [NSAlert showSheetModalForWindow:nil
                                 message:NSLocalizedStringFromTable(@"Can't find Application Support folder.", @"Registration", @"Can't find Application Support folder")
                         informativeText:[error localizedDescription]
                              alertStyle:NSAlertStyleCritical
                       cancelButtonTitle:nil
                       otherButtonTitles:@[NSLocalizedString(@"Quit", @"Quit")]
                  suppressionButtonTitle:nil
                               onDismiss:^(NSInteger buttonIndex, BOOL suppress) {
                                   [NSApp terminate:self];
                               }
                                onCancel:NULL];

	} else {
        
		applicationSupportFolder =  [NSURL fileURLWithPath:[[applicationSupportURL path]
                                                            stringByAppendingPathComponent:kApplicationFolderName]
                                               isDirectory:YES];
        
		if (![fileManager createDirectoryAtURL:applicationSupportFolder
                   withIntermediateDirectories:YES
                                    attributes:nil
                                         error:nil]) {
            
            [NSAlert showSheetModalForWindow:nil
                                     message:NSLocalizedStringFromTable(@"Can't find Application Support folder.", @"Registration", @"Can't find Application Support folder")
                             informativeText:[error localizedDescription]
                                  alertStyle:NSAlertStyleCritical
                           cancelButtonTitle:nil
                           otherButtonTitles:@[NSLocalizedString(@"Quit", @"Quit")]
                      suppressionButtonTitle:nil
                                   onDismiss:^(NSInteger buttonIndex, BOOL suppress) {
                                       [NSApp terminate:self];
                                   }
                                    onCancel:NULL];
  
		}
        
	}
    
    return applicationSupportFolder;
	
}

- (NSURL *)coolFileUrl
{
	
    NSURL *applicationSupportURL = [self applicationSupportFolder];

	return [NSURL fileURLWithPath:[[applicationSupportURL path] stringByAppendingPathComponent:kCoolFileName]];
	
}

- (BOOL)checkPreferences:(NSURL *)preferencesURL
{

    // test build valid reg file
//    if ([kCheckPreferences savePref:@{@"pref": @"006-016-584-7201",
//                                      @"userName": @"Erne"}
//                              toURL:preferencesURL]) {
//        
//        
//        
//    }
    
    kCheckPreferences *prefs = [[kCheckPreferences alloc] init];
    
    if ([prefs checkPrefAtURL:preferencesURL]) {
        
        self.userName = prefs.userName;
//        NSLog(@"User Name: %@", self.userName);
        return YES;

    }
    
    return NO;
    
}

#ifdef USE_PADDLE

- (void)buyWithWindow:(NSWindow *)window {
    Paddle *paddle = Paddle.sharedInstance;
    [paddle startPurchaseWithWindow:window completionBlock:^(NSString * _Nullable email, NSString * _Nullable licenceCode, BOOL activate, NSDictionary * _Nullable checkoutData) {
        if (activate && licenceCode) {
            [self coolWithDictionary:@{kPref: licenceCode,
                                       kUserName: email}
                            inWindow:window];
        }
    }];
}

- (void)coolWithDictionary:(NSDictionary *)coolDictionary inWindow:(NSWindow *)window {
    [Paddle.sharedInstance activateLicence:coolDictionary[kPref]
                                     email:coolDictionary[kUserName]
                       withCompletionBlock:^(BOOL activated, NSError * _Nonnull error) {
                           if (error) {
                               [NSAlert showSheetModalForWindow:window
                                                        message:error.localizedDescription
                                                informativeText:error.localizedFailureReason
                                                     alertStyle:NSWarningAlertStyle
                                              cancelButtonTitle:nil
                                              otherButtonTitles:@[NSLocalizedString(@"OK", @"OK")]
                                         suppressionButtonTitle:nil
                                                      onDismiss:nil
                                                       onCancel:nil];
                           }
                       }];
}

#else

- (BOOL)coolWithDictionary:(NSDictionary *)coolDictionary
{
    
    if ([kCheckPreferences savePref:coolDictionary
                              toURL:[self coolFileUrl]]) {
        
        self.isCool = YES;
        self.userName = coolDictionary[kUserName];
        [self updateCoolMenuState];
        
    }
    
    return self.isCool;
    
}

#endif // USE_PADDLE

- (void)removePrefsInfo
{
    
    NSFileManager *fileManager = [[NSFileManager alloc] init];
    [fileManager removeItemAtURL:[self coolFileUrl] error:nil];
    
}

- (void)unCool
{

    self.isCool = NO;
    self.userName = @"";
    [self removePrefsInfo];
    
#if defined (USE_PADDLE) || defined (CHECK_PADDLE)
#else
    [self updateCoolMenuState];
#endif

}

- (IBAction)unCool:(id)sender {
    
#ifdef USE_PADDLE //|| defined (CHECK_PADDLE)
    [[Paddle NPPadProduct] deactivateWithCompletion:^(BOOL deactivated, NSError * _Nullable error) {
        if (deactivated) {
            // uncool only on success
            [self unCool];
        }
    }];
#else
    // uncool straight away
    [self unCool];
#if defined CHECK_PADDLE
    // try to deactivate paddle also
    [[Paddle NPPadProduct] deactivateWithCompletion:nil];
#endif
#endif

//    [self unCool];
    
}

#pragma mark - Paddle delegate

#ifdef USE_PADDLE

// redeem: D4C0E155

//- (int)failedAttemptsBeforeLicenceDestruction {
//    return 10;
//}
//
//- (void)licenceActivated {
//    // make sure to set these on main thread since they can have effect on the UI
//    dispatch_async(dispatch_get_main_queue(), ^{
//        self.userName = Paddle.sharedInstance.activatedEmail;
//        self.isCool = YES;
//
//        NSString *appName = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"];
//        NSString *thankYouMessage = [NSString stringWithFormat:NSLocalizedStringFromTable(@"Thank you for registering %@.", @"Registration", @"Thank You Message"), appName];
//
//        [NSAlert showSheetModalForWindow:nil
//                                 message:NSLocalizedStringFromTable(@"Activated", @"Registration", @"Activated")
//                         informativeText:thankYouMessage
//                              alertStyle:NSInformationalAlertStyle
//                       cancelButtonTitle:nil
//                       otherButtonTitles:nil
//                  suppressionButtonTitle:nil
//                               onDismiss:nil
//                                onCancel:nil];
//    });
//}
//
//- (void)licenceDeactivated:(BOOL)deactivated message:(NSString *)deactivateMessage productId:(NSString *)productId {
//    // make sure to set these on main thread since they can have effect on the UI
//    dispatch_async(dispatch_get_main_queue(), ^{
//        self.userName = @"";
//        self.isCool = NO;
//    });
//}

#endif // USE_PADDLE

#pragma mark - version check

- (void)setCheckTimer:(BOOL)activate
{
    
    if (activate) {
        
        self.versionCheckTimer = [NSTimer scheduledTimerWithTimeInterval:60
                                                                  target:self
                                                                selector:@selector(checkTimerAction)
                                                                userInfo:nil
                                                                 repeats:YES];
        
        if (floor(NSAppKitVersionNumber) > NSAppKitVersionNumber10_8) {
            [self.versionCheckTimer setTolerance:6];
        }
        
    } else {
        
        [self.versionCheckTimer invalidate];
        self.versionCheckTimer = nil;
        
    }

}

- (void)checkTimerAction
{
    
    // check every week
    const NSInteger checkInterval = 7*60*60*24;
    
    // init interval with checkInterval negative
    NSTimeInterval interval = -checkInterval;
    
    // get the last check date from user defaults
    NSDate *lastCheck = [[NSUserDefaults standardUserDefaults] valueForKey:kLastUpdatesCheck];
    if (lastCheck) {
        // get the time interval elapsed, this will be negative
        interval = [lastCheck timeIntervalSinceNow];
    }
    
    // algebric sum of intervals, will be 0 or negative when time is due
    interval = interval + checkInterval;
    if (interval <= 0) {
        // time is due
        [self checkVersion:self];
        // reset interval
        interval = checkInterval;
    }
    
    // set timer next fire date
    [self.versionCheckTimer setFireDate:[NSDate dateWithTimeIntervalSinceNow:interval]];
    
}

- (IBAction)checkVersion:(id)sender
{
    
    if ([sender isKindOfClass:[NSMenuItem class]]) {
        [[NPVersionCheck sharedInstance] setDelegate:(id<kVersionCheckDelegate>)self];
    }
    [[NPVersionCheck sharedInstance] checkVersion];
    
}

// kVersionCheckDelegate rquired method
- (void)versionCheckCompleteNotification:(NSNotification *)aNotification{
    
    // get the version dictionary
    NSDictionary *versionDictionary = aNotification.userInfo;
    
    // look for an error object in it
    NSError *error = versionDictionary[kVersionCheckErrorKey];
    if (error) {
        // error found, display it in an alert
        dispatch_async(dispatch_get_main_queue(), ^{
            NSAlert *alert = [NSAlert alertWithError:error];
            alert.alertStyle = NSAlertStyleInformational;
            BOOL showMore = (error.code != kVersionCheckErrorNoUpdates);
            NSModalResponse response = [alert runModal];
            if (showMore && response == NSAlertFirstButtonReturn) {
                [self openURL:[[NPTagMessenger alloc] initWithTag:downloadURL]];
            }
        });
    }
    
    // job done, make sure to remove us as delegate of the kCheckVersion shared instance
    [[NPVersionCheck sharedInstance] setDelegate:nil];
    
}

#endif // XSTORE

#endif  // REG_REQUIRED

- (IBAction)openURL:(id)sender
{
    
	// the sender tag will determine which URL
	NSString *URLString = nil;
    
    URLTag tag = [sender tag];
	
	switch (tag) {
		case helpURL:
			URLString = kHelpUrl;
			break;
		case siteURL:
			URLString = kApimacSiteUrl;
			break;
		case storeURL:
			URLString = kSecureOrderFormUrl;
			break;
        case downloadURL:
            URLString = kDownloadPageUrl;
            break;
	}
	
	NSURL *siteURL = [NSURL URLWithString:URLString];
	[[NSWorkspace sharedWorkspace] openURL:siteURL];

}

#pragma mark - application delegate methods

- (void)applicationWillFinishLaunching:(NSNotification *)notification
{
    
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];

#ifdef XSTORE
    
    // remove unnecessary menus
    NSMenu *theMenu;
    
    // the Application menu
    theMenu = [[[NSApp mainMenu] itemWithTag:101] submenu];
    // Updates check
    [theMenu removeItem:[theMenu itemWithTag:1]];
    // Buy
    [theMenu removeItem:[theMenu itemWithTag:2]];
    // Register
    NSMenuItem *registerMenu = [theMenu itemWithTag:3];
#ifdef XSTORE_LITE
    registerMenu.title = NSLocalizedString(@"Store…", @"Store…");
#ifndef XSTORE_INAPP
    NSString *iNotepad = @"iNotepad";
    NSString *appName = [[NSBundle mainBundle] localizedInfoDictionary][@"CFBundleDisplayName"];
    for (NSMenuItem *item in [theMenu itemArray]) {
        if ([item.title containsString:iNotepad]) {            
            item.title = [item.title stringByReplacingOccurrencesOfString:iNotepad withString:appName];
        }
    }
#endif
#else
    [theMenu removeItem:registerMenu];
#endif // XSTORE_LITE
    
    // the Help menu
    theMenu = [[[NSApp mainMenu] itemWithTag:102] submenu];
    // the Apimac Store menu
    [theMenu removeItem:[theMenu itemWithTag:2]];
    
#endif // XSTORE
    
    // make sure app starts cool (as safety net)
    self.isCool = YES;
    
//    NSDictionary *receiptInfo = RVNReceiptInfo();
//    NSString *originalApplicationVersion = receiptInfo[kRVNReceiptInfoKeyOriginalApplicationVersion];
//    if ([originalApplicationVersion compare:@"2.0" options:NSNumericSearch] == NSOrderedAscending) {
//        
//        BOOL cool = YES;
//        
//    }
    
#ifdef REG_REQUIRED
    
#ifdef XSTORE_LITE
    
    self.isCool = [self checkInAppPurchase];

    // observe the app store events
    if (!self.isCool) {
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(AppStoreStateChanged:)
                                                     name:kAppStoreStatusChangeNotification
                                                   object:nil];

    }

    
#else
    
    self.isCool = [self checkPreferences:[self coolFileUrl]];
    
    if ([userDefaults valueForKey:kAutoCheckForUpdates]) {
        [self setCheckTimer:YES];
    }
    
    [userDefaults addObserver:self
                   forKeyPath:kAutoCheckForUpdates
                      options:NSKeyValueObservingOptionNew
                      context:NULL];
    
#if defined (USE_PADDLE) || defined (CHECK_PADDLE)

//    // Paddle implementation
//    Paddle *paddle = Paddle.sharedInstance;
//    paddle.delegate = self;
        
#endif // USE_PADDLE || CHECK_PADDLE
    
#endif //XSTORE_LITE
    
    [self updateCoolMenuState];

#endif  // REG_REQUIRED
    
    // build the share menu

    NSArray *sharingServices = [NSSharingService sharingServicesForItems:@[@""]];
    SEL action = @selector(shareFromService:);
    
    for (NSSharingService *sharingService in sharingServices) {
        NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:sharingService.title
                                                      action:action
                                               keyEquivalent:@""];
        item.image = sharingService.image;
        item.representedObject = sharingService;
//        item.target = self;
       
        [self.shareMenu addItem:item];
        
    }
    
    // default font
	NSData *data = [userDefaults objectForKey:kDefaultFontKey];
    NSFont *defaultFont = [NSKeyedUnarchiver unarchivedObjectOfClass:NSFont.class fromData:data error:nil];
//    [NSKeyedUnarchiver unarchiveObjectWithData:data];
    data = [userDefaults objectForKey:kDefaultFontColorKey];
    NSColor *defaultFontColor = [NSKeyedUnarchiver unarchivedObjectOfClass:NSColor.class fromData:data error:nil];
//    [NSKeyedUnarchiver unarchiveObjectWithData:data];
    
//    data = [userDefaults objectForKey:kDefaultParagraphStyleKey];
//    NSParagraphStyle *defaultParagraphStyle = [NSKeyedUnarchiver unarchiveObjectWithData:data];

    self.defaultStringAttributes = @{NSFontAttributeName : defaultFont,
                                     NSForegroundColorAttributeName : defaultFontColor};

    // get the notificaion center
    NSNotificationCenter *notificationCenter = [NSNotificationCenter defaultCenter];

    // watch for document switches
    [notificationCenter addObserver:self
                           selector:@selector(documentActivateNotification:)
                               name:NPDocumentActivateNotification
                             object:nil];
    
    [notificationCenter addObserver:self
                           selector:@selector(documentDeactivateNotification:)
                               name:NPDocumentDeactivateNotification
                             object:nil];

    // Observe the preferences change
	[notificationCenter addObserver:self
                           selector:@selector(handleDefaultFontChange:)
                               name:kDefaultFontChangeNotification
                             object:nil];

    // observe the frontmost document changing
    [self addObserver:self
           forKeyPath:@"currentDocument"
              options:NSKeyValueObservingOptionNew
              context:nil];
    
//    if ([[NSUserDefaults standardUserDefaults] boolForKey:kShowWelcomeKey]) {
//        // user wants to see the Welcome at startup
    [self showWelcome:nil];
//    }
    
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification
{
    
#ifdef REG_REQUIRED
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSInteger timesLaunched = [defaults integerForKey:kTimesLaunched];
    if (timesLaunched == NSIntegerMax - 1) {
        // well you really love this app!
        timesLaunched = 1;
    }

#if defined (USE_PADDLE) || defined (CHECK_PADDLE)
    
    if (!self.isCool) {
        // the app is not registered so check paddle state
        PADProduct *product = [Paddle NPPadProduct];
        Paddle *paddle = [Paddle NPSharedInstance];
        [product refresh:^(NSDictionary * _Nullable productDelta, NSError * _Nullable error) {
            if (product.activated) {
                [product verifyActivationWithCompletion:^(PADVerificationState state, NSError * _Nullable error) {
                    if (state == PADVerificationVerified) {
                        NSLog(@"Verified");
                    } else {
                        NSLog(@"Not verified: %@", [error localizedDescription]);
                    }
                }];
                self.isCool = YES;
                self.userName = product.activationEmail;
            } else {
#ifdef USE_PADDLE
                [paddle showProductAccessDialogWithProduct:product];
#endif // USE_PADDLE
            }
        }];
    }
#endif // (USE_PADDLE) || defined (CHECK_PADDLE)


#ifndef USE_PADDLE
        
    if (!self.isCool) {
        // still not registered
        // show teaser right away
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            // wait a cycle so the modal is guaranteed on top
            NPTeaser *teaser = [[NPTeaser alloc] init];
            [teaser showWindow:self];
            //        NPSharewareReminderWindowController *reminderController = [[NPSharewareReminderWindowController alloc] init];
            //        [reminderController showWindow:self];
        });
        
    }

#endif // USE_PADDLE
    
    [defaults setInteger:++timesLaunched forKey:kTimesLaunched];
    
#endif // REG_REQUIRED
    
#ifdef XSTORE_LITE
    
    [[SKPaymentQueue defaultQueue] addTransactionObserver:[NPStoreKitManager sharedInstance]];
    
#endif  // XSTORE_LITE
    
}

// we don't want an untitled file created on open
- (BOOL)applicationShouldOpenUntitledFile:(NSApplication *)sender
{
	
	return NO;
	
}

// we want to show the Welcome window when no other window is visible
- (BOOL)applicationShouldHandleReopen:(NSApplication *)theApplication hasVisibleWindows:(BOOL)flag
{
	
	if (!flag) {
		// show welcome if no window is visible
		[self showWelcome:self];
	}
	
	return NO;
	
}

- (void)reopenDocumentForURL:(NSURL *)urlOrNil withContentsOfURL:(NSURL *)contentsURL display:(BOOL)displayDocument completionHandler:(void (^)(NSDocument *document, BOOL documentWasAlreadyOpen, NSError *error))completionHandler
{
    
    if (self.recentDocumentsWindowController) {
        [self.recentDocumentsWindowController close];
    }
    
    [super reopenDocumentForURL:urlOrNil
              withContentsOfURL:contentsURL
                        display:displayDocument
              completionHandler:completionHandler];
    
}

// here we get notified when frontmost document changes
- (void)documentActivateNotification:(NSNotification *)notification
{
    
    if ([notification.object respondsToSelector:@selector(delegateForHistoryMenu)]) {
        // the delegate of the History menu for the frontmost document
        [self.historyMenu setDelegate:[notification.object delegateForHistoryMenu]];
    }

//    if ([notification.object respondsToSelector:@selector(delegateForShareMenu)]) {
//        // the delegate of the History menu for the frontmost document
//        [self.shareMenu setDelegate:[notification.object delegateForShareMenu]];
//    }

}

- (void)documentDeactivateNotification:(NSNotification *)notification
{

    // the History and Share menu delegate must be unwired here
    [self.historyMenu setDelegate:nil];
//    [self.shareMenu setDelegate:nil];

}

#pragma mark - menu delegate methods

- (void)menuNeedsUpdate:(NSMenu *)menu
{
	
	// we're the delegate only of the Windows Menu, so no need to check what the passed menu is
	
	// store all menu items referring to windows in a dictionary and remove them
    NSArray *itemArray = menu.itemArray;
    
	NSMutableDictionary *menuItemsDictionary = [NSMutableDictionary dictionaryWithCapacity:1];
	
	SEL selector = @selector(makeKeyAndOrderFront:);
	for (NSMenuItem *item in itemArray) {
		if ([item tag] == -1) {
			// remove the custom separators
			[menu removeItem:item];
		} else if (item.action == selector) {
            NSWindow *targetWindow = item.target;
            menuItemsDictionary[@(targetWindow.windowNumber)] = item;
			[menu removeItem:item];
		}
	}
	
	// get an array of main window controllers
	NSArray *openDocuments = [self documents];
	NSMutableArray *controllersArray = [NSMutableArray arrayWithCapacity:openDocuments.count];
	for (NSDocument *document in openDocuments) {
        // we assume here Main Window controllers are always at index 0
		[controllersArray addObject:document.windowControllers[0]];
	}
	
	// build a descriptor to sort controllers
	NSSortDescriptor *controllersSortDescriptor = [[NSSortDescriptor alloc] initWithKey:@"window.title"
																			  ascending:YES
																			   selector:@selector(localizedStandardCompare:)];
	
	// sort the array
	NSArray *sortedControllersArray = [controllersArray sortedArrayUsingDescriptors:@[controllersSortDescriptor]];
	
	// start build the menu
	NSUInteger i, mainControllersCount = sortedControllersArray.count;
	for (i = 0; i < mainControllersCount; i++) {
		
		NSMenuItem *item = nil;
		if (i > 0) {
			// add a separator
			item = [NSMenuItem separatorItem];
			item.tag = -1;  // kMySeparatorTag
			[menu addItem:item];
		}
		
		// get main window
		NSWindowController *controller = sortedControllersArray[i];
		NSWindow *window = controller.window;
		// get the corresponding item, it already has all necessary settings
        item = menuItemsDictionary[@(window.windowNumber)];
        
        if (!item) {
            continue;
        }
        
		if (![item onStateImage] && [window isDocumentEdited]) {
			// we just add an edited dot if needed and no other mark is set
			[item setOnStateImage:[NSImage imageNamed:@"editedImage"]];
            [item setState:NSControlStateValueOn];
		}
		// add to menu
		[menu addItem:item];
        
		// get subwindows
		NSDocument *document = [controller document];
		NSArray *windowControllers = [document windowControllers];
		// first controller is main, so strip it out
		NSRange range = NSMakeRange(1, windowControllers.count - 1);
		windowControllers = [windowControllers subarrayWithRange:range];
		// sort them
		windowControllers = [windowControllers sortedArrayUsingDescriptors:@[controllersSortDescriptor]];
		// add to menu
		NSUInteger j, subControllersCount = windowControllers.count;
		for (j = 0; j < subControllersCount; j++) {
			controller = windowControllers[j];
			window = [controller window];
			// get the corresponding item, it already has all necessary settings
			item = menuItemsDictionary[@(window.windowNumber)];
			// add an indentation level
			[item setIndentationLevel:1];
			if (![item onStateImage] && [(id<NPNoteDataProvider>)controller noteDirty]) {
				// add an edited dot if needed and no other mark is set
				[item setOnStateImage:[NSImage imageNamed:@"editedImage"]];
                [item setState:NSControlStateValueOn];
			}
			// add to menu
			[menu addItem:item];
            
		}
		
	}
	
}

#pragma mark - NPWindowControllerDelegate

- (void)controllerWillCloseWindow:(NSWindowController *)controller
{
    
    // get rid of closed window controllers 
    
    if (controller == self.welcomeWindowController) {
        
        self.welcomeWindowController = nil;
        return;
        
    }
    
    if (controller == self.recentDocumentsWindowController) {
        
        self.recentDocumentsWindowController = nil;
        return;
        
    }
    
    if (controller == self.preferencesWindowController) {
        
        self.preferencesWindowController = nil;
        return;
        
    }
   
    if (controller == self.aboutPanelController) {
        
        self.aboutPanelController = nil;
        return;
        
    }
    
    if (controller == self.licenseAgreementController) {
        
        self.licenseAgreementController = nil;
        return;
        
    }
    
    if (controller == self.acknowledgmentsController) {
        
        self.acknowledgmentsController = nil;
        return;
        
    }
    
}

#pragma mark - actions

#ifdef XSTORE_LITE

- (void)purchase
{
    
    [NPStoreKitManager purchase];
    
}

- (void)restorePurchase
{
    
    [[NPStoreKitManager sharedInstance] restorePurchasesWithDelegate:nil];
    
}

#endif  // XSTORE_LITE

- (IBAction)newDocument:(id)sender
{
    
    // remove documents creation limitation
//    if (!self.isCool) {
//        
//        // the app is not registered so check how many documents have been created
//        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
//        
//        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
//        formatter.dateFormat = @"MMdd";
//        NSUInteger todayNumber = [[formatter stringFromDate:[NSDate date]] integerValue];
//        
//        if ([defaults integerForKey:kTimesLaunched] == todayNumber) {
//            NSInteger createCount = [defaults integerForKey:kTimesCreated];
//            if (createCount >= MAX_FILES_LIMIT) {
//                // limit encountered
//                [self unregisteredFeatureWarning:addFileFeature];
//                
//                return;
//                
//            } else {
//                [defaults setInteger:(createCount + 1) forKey:kTimesCreated];
//            }
//        } else {
//            [defaults setInteger:1 forKey:kTimesCreated];
//            [defaults setInteger:todayNumber forKey:kTimesLaunched];
//        }
//        
//    }
    
    [super newDocument:sender];
    
}

//#endif // !XSTORE

- (IBAction)showWelcome:(id)sender
{

    if (!self.recentDocumentsWindowController) {
        // init the welcome controller
        self.recentDocumentsWindowController = [[NPRecentDocumentsWindowController alloc] init];
        self.recentDocumentsWindowController.delegate = self;
    }
    
    [self.recentDocumentsWindowController showWindow:self];

//	if (!self.welcomeWindowController) {
//		// init the welcome controller
//		self.welcomeWindowController = [[NPWelcomeWindowController alloc] init];
//        self.welcomeWindowController.delegate = self;
//	} else {
//		[self.welcomeWindowController updateRecentsList];
//	}
//    
//	[self.welcomeWindowController showWindow:self];
	
}

- (IBAction)showPreferencesPanel:(id)sender
{
	
	if (!self.preferencesWindowController) {
		// init the prefs controller
		self.preferencesWindowController = [[NPPreferencesWindowController alloc] init];
        self.preferencesWindowController.delegate = self;
	}
	
	[self.preferencesWindowController showWindow:self];
	if ([sender tag] == 3) {
		// use tag to identify the pane to show
        
#ifndef XSTORE
        
		[self.preferencesWindowController selectPane:kRegistrationPane];
        
#elif XSTORE_LITE
        
        [self.preferencesWindowController selectPane:kAppStorePane];
        
#endif

    }

}

- (IBAction)showAboutPanel:(id)sender
{
    
    if (!self.aboutPanelController) {

		// init the about controller
        self.aboutPanelController = [[NPAboutPanelController alloc] init];
        self.aboutPanelController.delegate = self;

        // get the correct about file path in main bundle
		NSString *aboutTextPath = [[NSBundle mainBundle] pathForResource:@"AboutText" ofType:@"rtf"];

        // store the about file contents in an attributed string and pass it to controller
        self.aboutPanelController.textToScroll = [[NSAttributedString alloc] initWithURL:[[NSURL alloc] initFileURLWithPath:aboutTextPath]
                                                                                 options:[[NSDictionary alloc] init]
                                                                      documentAttributes:nil error:nil];

    }
    
    [self.aboutPanelController showWindow:self];
    
}

- (IBAction)buy:(id)sender
{
#ifdef USE_PADDLE
    if (!self.isCool) {
        [self buyWithWindow:nil];
        return;
    }
#endif
    // go to the store site
    [self openURL:sender];
}

- (IBAction)showLicenseAgreement:(id)sender
{
    
	if (!self.licenseAgreementController) {
		// get the correct agreement file path in main bundle
//		NSString *licenseAgreementPath = [[NSBundle mainBundle] pathForResource:@"LicenseAgreement" ofType:@"rtf"];
		// init the agreement controller  by getting the correct agreement file path in main bundle
        NSURL *licenseAgreementURL = [[NSBundle mainBundle] URLForResource:@"LicenseAgreement" withExtension:@"rtf"];
        self.licenseAgreementController = [[NPMessageWindowController alloc] initWithMessageURL:licenseAgreementURL];
//                                      [NSURL fileURLWithPath:[licenseAgreementPath stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding]]];
        self.licenseAgreementController.delegate = self;
		[[self.licenseAgreementController window] setTitle:NSLocalizedString(@"License Agreement", @"License Agreement Window Title")];
	}
	
	[self.licenseAgreementController showWindow:self];
	
    
}

- (IBAction)showAcknowledgments:(id)sender
{

    if (!self.acknowledgmentsController) {
        
		// get the correct acknowledgment file path in main bundle
//#ifdef XSTORE
//		NSString *acknowledgmentsPath = [[NSBundle mainBundle] pathForResource:@"Acknowledgments_XStore" ofType:@"rtf"];
//#else
//		NSString *acknowledgmentsPath = [[NSBundle mainBundle] pathForResource:@"Acknowledgments" ofType:@"rtf"];
//#endif
		
		// init the acknowledgment controller
        NSURL *acknowledgmentsURL = [[NSBundle mainBundle] URLForResource:@"Acknowledgments" withExtension:@"rtf"];
		self.acknowledgmentsController = [[NPMessageWindowController alloc] initWithMessageURL:acknowledgmentsURL];
//        [NSURL fileURLWithPath:[acknowledgmentsPath stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding]]];
        self.acknowledgmentsController.delegate = self;
		[[self.acknowledgmentsController window] setTitle:NSLocalizedString(@"Acknowledgments", @"Acknowledgments Window Title")];
	}
	
	[self.acknowledgmentsController showWindow:self];

}

@end
