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
#import "NPPreferencesWindowController.h"
#import "NPAboutPanelController.h"
#import "NPMessageWindowController.h"
#import "NPDocument.h"

@interface NPDocumentController ()

// documents handling
- (void)documentActivateNotification:(NSNotification *)notification;
- (void)documentDeactivateNotification:(NSNotification *)notification;

// Font handling
- (void)handleDefaultFontChange:(NSNotification *)aNotification;

@property (strong, nonatomic) NPWelcomeWindowController *welcomeWindowController;
@property (strong, nonatomic) NPPreferencesWindowController *preferencesWindowController;
@property (strong, nonatomic) NPAboutPanelController *aboutPanelController;
@property (strong, nonatomic) NPMessageWindowController *licenseAgreementController;
@property (strong, nonatomic) NPMessageWindowController *acknowledgmentsController;

@end

@implementation NPDocumentController

// set up all the initial defaults here
+ (void)initialize
{
    
	// create a dictionary
	NSMutableDictionary *defaults = [NSMutableDictionary dictionary];
	
	// init launches info
	[defaults setObject:[NSNumber numberWithInteger:0] forKey:kTimesLaunched];
	
	// init show Welcome
	[defaults setObject:[NSNumber numberWithBool:YES] forKey:kShowWelcomeKey];
	
	// init print page header and footer
	[defaults setObject:[NSNumber numberWithBool:NO] forKey:kNumberPagesWhenPrinting];
	
	// init print page top / bottom margins
	[defaults setObject:[NSNumber numberWithFloat:72.0] forKey:kTopBottomPrintMargins];
	// init print page left / right margins
	[defaults setObject:[NSNumber numberWithFloat:72.0] forKey:kLeftRightPrintMargins];
	
	// init default note style
	NSData *defaultFontData = [NSKeyedArchiver archivedDataWithRootObject:[NSFont systemFontOfSize:[NSFont systemFontSize]]];
	[defaults setObject:defaultFontData forKey:kDefaultFontKey];
    NSData *defaultFontColor = [NSKeyedArchiver archivedDataWithRootObject:[NSColor blackColor]];
	[defaults setObject:defaultFontColor forKey:kDefaultFontColorKey];

	// store an initial value for ruler units identifier
	[defaults setObject:@"Inches" forKey:kRulerUnitsKey];
	
	// store an initial value for export file type
	[defaults setObject:(NSString *)kUTTypeRTF forKey:kExportFileTypeKey];
	
	// store an initial value for export file encoding
	[defaults setObject:[NSNumber numberWithUnsignedInt:NSUTF8StringEncoding] forKey:kExportFileEncodingKey];
	
	// store an initial value for export add extension checkox
	[defaults setObject:[NSNumber numberWithBool:YES] forKey:kExportAddExtensionKey];
	
	// register the value
	[[NSUserDefaults standardUserDefaults] registerDefaults:defaults];
    
}

- (void)dealloc
{

    // remove observations
    [[NSNotificationCenter defaultCenter] removeObserver:self];

}

// override the addDocument method
- (void)addDocument:(id)sender
{
    
    if (self.welcomeWindowController) {
        // we don't want no Welcome window when a document is open
        [self.welcomeWindowController close];
    }

    // now let super do the job
    [super addDocument:sender];
    
}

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
    
    self.defaultStringAttributes = @{NSFontAttributeName : defaultFont,
                                     NSForegroundColorAttributeName : defaultFontColor};
	
}

#pragma mark - application delegate methods

- (void)applicationDidFinishLaunching:(NSNotification *)notification
{

    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    
    // default font
	NSData *data = [userDefaults objectForKey:kDefaultFontKey];
	NSFont *defaultFont = [NSKeyedUnarchiver unarchiveObjectWithData:data];
    data = [userDefaults objectForKey:kDefaultFontColorKey];
    NSColor *defaultFontColor = [NSKeyedUnarchiver unarchiveObjectWithData:data];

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
    
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kShowWelcomeKey]) {
        // user wants to see the Welcome at startup
        [self showWelcome:nil];
    }
    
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
	
	return YES;
	
}

// here we get notified when frontmost document changes
- (void)documentActivateNotification:(NSNotification *)notification
{
    
    if ([notification.object respondsToSelector:@selector(delegateForHistoryMenu)]) {
        // the delegate of the History menu for the frontmost document
        [self.historyMenu setDelegate:[notification.object delegateForHistoryMenu]];
    }

}

- (void)documentDeactivateNotification:(NSNotification *)notification
{

    // the History menu delegate must be unwired here
    [self.historyMenu setDelegate:nil];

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
			[item setState:NSOnState];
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
				[item setState:NSOnState];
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

- (IBAction)showWelcome:(id)sender
{
    
	if (!self.welcomeWindowController) {
		// init the welcome controller
		self.welcomeWindowController = [[NPWelcomeWindowController alloc] init];
        self.welcomeWindowController.delegate = self;
	} else {
		[self.welcomeWindowController updateRecentsList];
	}
    
	[self.welcomeWindowController showWindow:self];
	
}

- (IBAction)showPreferencesPanel:(id)sender
{
	
	if (!self.preferencesWindowController) {
		// init the prefs controller
		self.preferencesWindowController = [[NPPreferencesWindowController alloc] init];
        self.preferencesWindowController.delegate = self;
	}
	
	[self.preferencesWindowController showWindow:self];
    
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
		self.aboutPanelController.textToScroll = [[NSAttributedString alloc] initWithPath:aboutTextPath
                                                                       documentAttributes:NULL];

    }
    
    [self.aboutPanelController showWindow:self];
    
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
