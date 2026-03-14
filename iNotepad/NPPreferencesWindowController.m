//
//  NPPreferencesWindowController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 20-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPPreferencesWindowController.h"
#import "NSToolbar+Additions.h"
#import "NSAlert+Blocks.h"
#import "NPGlobalConstants.h"
#import "NPDocumentController.h"
#import "NSString+Additions.h"

#ifndef XSTORE

#import "NPVersionCheck.h"

#elif defined XSTORE_LITE

#import "Reachability.h"

#endif  // !XSTORE

@interface NPPreferencesWindowController ()

/*!
 Private method to get the shared document controller.
 */
- (NPDocumentController *)documentController;

/*!
 Private method to show in the contents box the view with the passed identifier and set the window title.
 @param paneIdentifier
 A string to identify which pane view must be displayed.
 @param title
 The title to be assigned to the window.
 */
- (void)selectPane:(NSString *)paneIdentifier setTitle:(NSString *)title;

/*!
 Private method to set the default font.
 */
- (void)changeDefaultFont:(NSFont *)newFont;

/*!
 Private method to set the default font color.
 */
- (void)changeDefaultFontColor:(NSColor *)newColor;

/*!
 Private method to make sure the shared font manager target is up to date.
 */
- (void)updateFontManager;

/*!
 Private dictionary to store the different prefs views to be shown in the window.
 */
@property NSDictionary *panesDictionary;

/*!
 Private array to store the localized units description to be displayed in the units popup.
 */
@property (strong, nonatomic) NSArray *unitsArray;

/*!
 Private array to store the localized file formats description to be displayed in the formats popup.
 */
@property (strong, nonatomic) NSArray *formatsArray;

#ifndef XSTORE

/*!
 Private method to observe the version check in the site version.
 */
- (void)versionCheckDidRun:(NSNotification *)aNotification;

#elif defined XSTORE_LITE

/*!
 Private property to store a network watcher for the MAS version.
 */
@property (strong, nonatomic) Reachability *reach;

#endif // !XSTORE

@end


/*!
 Observation context constant to identify the app registration event.
 */
static void* const KVO_CONTEXT_IS_COOL_CHANGED = (void *)@"KVO_CONTEXT_IS_COOL_CHANGED";

@implementation NPPreferencesWindowController

+ (void)initialize
{
	
	// create a dictionary
	NSMutableDictionary *defaults = [NSMutableDictionary dictionary];
	
	// store an initial value for selected pane identifier
	[defaults setObject:kGeneralPane forKey:kSelectedPaneKey];
    
	// register the value
	[[NSUserDefaults standardUserDefaults] registerDefaults:defaults];
	
}

- (NSString *)windowNibName
{
    
    return @"NPPreferencesWindow";
    
}

- (id)initWithWindow:(NSWindow *)window
{

    self = [super initWithWindow:window];
   
    if (self) {
        // Initialization code here.
        
        // get our document controller, which is also the app delegate
        NPDocumentController *documentController = [self documentController];
        
        // observe changes in the registered status of the app
        [documentController addObserver:self
                             forKeyPath:@"isCool"
                                options:NSKeyValueObservingOptionNew
                                context:KVO_CONTEXT_IS_COOL_CHANGED];
        
#ifdef USE_PADDLE
        self.userNameLabel = NSLocalizedStringFromTable(@"Your email:", @"Registration", @"Your email label");
#else
        self.userNameLabel = NSLocalizedStringFromTable(@"Your name:", @"Registration", @"Your name label");
#endif

#ifndef XSTORE
        
        // in the site app the tab to show when registered is 1
        self.registrationTabIndex = documentController.isCool;

        // install an observer for the version check
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(versionCheckDidRun:)
                                                     name:kVersionCheckNotification
                                                   object:nil];
         
#elif defined XSTORE_LITE
        
        // in the MAS app the tab to show when registered is 0
        self.registrationTabIndex = 0;
        
#endif // !XSTORE

        // we bind these arrays to popups in the nib
		self.unitsArray = @[@{@"title" : NSLocalizedString(@"Inches", @"Inches"), @"object" : @"Inches"},
                            @{@"title" : NSLocalizedString(@"Centimeters", @"Centimeters"), @"object" : @"Centimeters"},
                            @{@"title" : NSLocalizedString(@"Points", @"Points"), @"object" : @"Points"},
                            @{@"title" : NSLocalizedString(@"Picas", @"Picas"), @"object" : @"Picas"}];
        
        NSMutableArray *formats = [NSMutableArray arrayWithCapacity:5];
        
        [formats addObject:@{@"title" : NSLocalizedString(@"Automatic", @"Automatic format"),
                             @"object" : @"Auto"}];
        
        // get an array of text file formats supported by NSAttributedString
        NSArray *supportedFormats = [NSAttributedString textUnfilteredTypes];
        // make an array of formats we don't want to support
        NSArray *excludeFormats = @[@"public.xml",
                                    @"com.microsoft.word.dot",
                                    @"org.openxmlformats.wordprocessingml.document.macroenabled",
                                    @"org.openxmlformats.wordprocessingml.template",
                                    @"org.openxmlformats.wordprocessingml.template.macroenabled",
                                    @"org.oasis-open.opendocument.text-template",
                                    @"org.openoffice.text",
                                    @"org.openoffice.text-template"];
        
        supportedFormats = [supportedFormats filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"!(SELF IN %@)", excludeFormats]];

        NSWorkspace *workSpace = [NSWorkspace sharedWorkspace];
        NSString *typeDescription = nil;
        for (NSString *type in supportedFormats) {
            
            if ((typeDescription = [workSpace localizedDescriptionForType:type])) {
                // we got a valid description for type
                NSDictionary *typeDictionary = @{@"title" : typeDescription,
                                                 @"object" : type};
                if (![formats containsObject:typeDictionary]) {
                    // try to avoid duplicates
                    [formats addObject:typeDictionary];
                }
 
            }
            
        }

        // finally create the formats array
        self.formatsArray = [NSArray arrayWithArray:formats];

    }
    
    return self;
    
}

- (void)dealloc
{
    
    // remove observations
    [[self documentController] removeObserver:self forKeyPath:@"isCool"];
    
#ifndef XSTORE
    
    // the site version was observing the version check
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
#elif defined XSTORE_LITE
    
    // make sure to stop any network watching in the MAS version
    [self.reach stopNotifier];
    
#endif // !XSTORE

}

- (void)windowDidLoad
{
    // call super
    [super windowDidLoad];
    
    // get the user defaults
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
	
	// the selected font
    NSFont *defaultFont = [NSKeyedUnarchiver unarchivedObjectOfClass:NSFont.class fromData:[userDefaults objectForKey:kDefaultFontKey] error:nil];
//    [NSKeyedUnarchiver unarchiveObjectWithData:[userDefaults objectForKey:kDefaultFontKey]];
    NSColor *defaultColor = [NSKeyedUnarchiver unarchivedObjectOfClass:NSColor.class fromData:[userDefaults objectForKey:kDefaultFontColorKey] error:nil];
//    [NSKeyedUnarchiver unarchiveObjectWithData:[userDefaults objectForKey:kDefaultFontColorKey]];
    self.defaultFontText.font = defaultFont;
    self.defaultFontText.textColor = defaultColor;
    NSString *fontName = defaultFont.displayName;
    if (!fontName) {
        fontName = defaultFont.fontName;
    }
    self.defaultFontText.stringValue = [NSString stringWithFormat:@"%@ - %.1f", fontName, defaultFont.pointSize];
    [self.defaultFontColorWell setColor:defaultColor];
    
#ifdef XSTORE_LITE
	
    // MacStore will not allow registration or update check
    if (self.window.toolbar.visibleItems.count == 4) {
        [[[self window] toolbar] removeItemAtIndex:1];
        [[[self window] toolbar] removeItemAtIndex:1];
    }
    // default text for the buy button
    self.purchaseButtonLabel = NSLocalizedString(@"BUY NOW", @"BUY NOW");
    
	// 2 panes in dictionary
	self.panesDictionary = @{kGeneralPane: self.generalPane,
                             kAppStorePane: self.appStorePane};
    
    if (![[self documentController] isCool]) {
        // app is not registered, setup the store
        NPStoreKitManager *store = [NPStoreKitManager sharedInstance];
        // show the activity pane
        self.registrationTabIndex = 1;
       // init a default status message
        self.transactionStatusLabelText = NSLocalizedString(@"Waiting for the App Store…", @"Waiting for the App Store");
        if (store.status == idle) {
            // the store is idle
            // check for the internet connection
            self.reach = [Reachability reachabilityWithHostname:@"www.appple.com"];
            
            // set the reachability callback blocks
            __weak NPPreferencesWindowController *weakSelf = self;
            self.reach.reachableBlock = ^(Reachability *reachability) {
                // the web is on, check the store for availability and price
                weakSelf.transactionResultLabelText = nil;
                [[NPStoreKitManager sharedInstance] checkAvailableProducts:weakSelf];
                // stop watching here, we assume from now on that we have a web connection
                [reachability stopNotifier];
            };
            self.reach.unreachableBlock = ^(Reachability *reachability) {
                // no web connection found, keep watching
                dispatch_async(dispatch_get_main_queue(), ^{
                    weakSelf.registrationTabIndex = 0;
                    weakSelf.transactionResultLabelText = @"You're not connected to the internet";
                });
            };
            
            // start watching the network
            [self.reach startNotifier];
            
        } else {
            // the store is busy
            // hack to keep our window visible while Store kit does its job
            self.window.hidesOnDeactivate = NO;
            if (store.status == purchasing) {
                // purchasing, update the interface
                self.transactionStatusLabelText = NSLocalizedString(@"Purchasing…", @"Purchasing…");
                // set the transaction delegte
                store.transactionDelegate = self;
            } else if (store.status == requesting) {
                // set the request delegate
                store.requestDelegate = self;
            }
        }
    }
    
#elif defined XSTORE_FULL
    
    // MacStore Full will not allow store, registration or update check
    if (self.window.toolbar.visibleItems.count == 4) {
        [[[self window] toolbar] removeItemAtIndex:1];
        [[[self window] toolbar] removeItemAtIndex:1];
        [[[self window] toolbar] removeItemAtIndex:1];
    }
    // 1 pane in dictionary
    self.panesDictionary = @{kGeneralPane: self.generalPane};
    
  
#else
	
    // site app does not support in app purchase
    if (self.window.toolbar.visibleItems.count == 4) {
        [[[self window] toolbar] removeItemAtIndex:3];
    }
    // 3 panes in dictionary
	self.panesDictionary = @{kGeneralPane: self.generalPane,
                             kUpdatesPane: self.updatesPane,
                             kRegistrationPane: self.registrationPane};
    
#endif

    // the last selected prefs pane
	[self selectPane:[userDefaults stringForKey:kSelectedPaneKey]];

}

+ (NSSet *)keyPathsForValuesAffectingValueForKey:(NSString *)key
{
    
    // all the values for these keys are affected by registrationTabIndex
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"SELF IN %@", @[@"registrationButtonEnabled", @"registrationButtonTitle", @"registrationButtonTip", @"animateActivity"]];
    
    if ([predicate evaluateWithObject:key]) {
        return [NSSet setWithObjects:@"registrationTabIndex", nil];
    }
    
    return [super keyPathsForValuesAffectingValueForKey:key];
    
}

#pragma mark - public methods

- (void)selectPane:(NSString *)paneIdentifier
{
	
    // get the toolbar item with the passed identifier
	NSToolbarItem *selectedItem = [[[self window] toolbar] itemForIdentifier:paneIdentifier];
	if (!selectedItem) {
		// if selected item can't be found default to pane 0
		selectedItem = [[[[self window] toolbar] items] objectAtIndex:0];
		paneIdentifier = [selectedItem itemIdentifier];
	}
	if (selectedItem) {
		// we got a toolbar item to select
		[[[self window] toolbar] setSelectedItemIdentifier:paneIdentifier];
		// select the correct pane
		[self selectPane:paneIdentifier
				setTitle:[selectedItem label]];
	}
	
}

#pragma mark - private methods

- (NPDocumentController *)documentController
{
    
    return [NSDocumentController sharedDocumentController];
    
}

- (void)selectPane:(NSString *)paneIdentifier setTitle:(NSString *)title
{
	
	// make sure to end any editing
	NSWindow *window = [self window];
	if (![window makeFirstResponder:window]) {
		NSBeep();
		return;
	}
	
	// get the pane view via identifier
	NSView *pane = self.panesDictionary[paneIdentifier];
	
	if (!pane) {
		// no pane, no party
		return;
	}
	
	if ([window contentView] == pane) {
		// we are already showing the correct pane
		return;
	}
    
	// nulla osta, store this pane in defaults
	[[NSUserDefaults standardUserDefaults] setObject:paneIdentifier forKey:kSelectedPaneKey];
	
	if (title) {
		// got a valid title to set
		[window setTitle:title];
	}
	
	// Compute size
	NSSize currentSize = [self.contentBox frame].size;
	NSSize newSize = [pane frame].size;
	float deltaWidth = newSize.width - currentSize.width;
	float deltaHeight = newSize.height - currentSize.height;
	NSRect windowFrame = [window frame];
	windowFrame.size.height += deltaHeight;
	windowFrame.size.width += deltaWidth;
	windowFrame.origin.y -= deltaHeight;
	
	// Clear the box
	[self.contentBox setContentView:nil];
    // resize the window
	[window setFrame:windowFrame
			 display:YES
			 animate:YES];
	
	// set the new pane view
	[self.contentBox setContentView:pane];
	
}

- (IBAction)panelSelected:(id)sender {
	
	[self selectPane:[sender itemIdentifier] setTitle:[sender label]];
	
}

#pragma mark - Font panel methods

- (void)changeDefaultFont:(NSFont *)newFont
{
    
    if (newFont) {
		// got a valid font, store it into defaults
        NSError __autoreleasing *error = nil;
        NSData *fontData = [NSKeyedArchiver archivedDataWithRootObject:newFont
                                                 requiringSecureCoding:YES
                                                                 error:&error];
        if (error) {
            NSLog(@"failed archiving font data: %@", error);
        } else {
            [[NSUserDefaults standardUserDefaults] setObject:fontData
                                                      forKey:kDefaultFontKey];
        }

        // update UI
        self.defaultFontText.font = newFont;
        // get the font display name
        NSString *fontName = newFont.displayName;
        if (!fontName) {
            // no display name found, use the generic font name
            fontName = newFont.fontName;
        }
        // display it in the font field
        self.defaultFontText.stringValue = [NSString stringWithFormat:@"%@ - %.1f", fontName, newFont.pointSize];
        
        // tell observers about the change
		[[NSNotificationCenter defaultCenter] postNotificationName:kDefaultFontChangeNotification
															object:self
														  userInfo:[NSDictionary dictionaryWithObject:newFont
																							   forKey:NSFontAttributeName]];
    }

}

- (void)changeDefaultFontColor:(NSColor *)newColor
{
    
    if (newColor) {
		// got a valid color, store it into defaults
        NSError __autoreleasing *error = nil;
        NSData *colorData = [NSKeyedArchiver archivedDataWithRootObject:newColor
                                                  requiringSecureCoding:YES
                                                                  error:&error];

        if (error) {
            NSLog(@"failed archiving color data: %@", error);
            return;
        }
        
        [[NSUserDefaults standardUserDefaults] setObject:colorData
                                                  forKey:kDefaultFontColorKey];
                
        // update UI
        self.defaultFontText.textColor = newColor;
        self.defaultFontColorWell.color = newColor;

		// tell observers about the change
		[[NSNotificationCenter defaultCenter] postNotificationName:kDefaultFontChangeNotification
															object:self
														  userInfo:[NSDictionary dictionaryWithObject:newColor
																							   forKey:NSForegroundColorAttributeName]];
    }

}

//- (NSFontPanelModeMask)validModesForFontPanel:(NSFontPanel *)fontPanel
- (NSFontPanelModeMask)validModesForFontPanel:(NSFontPanel *)fontPanel
{
    
    return (NSFontPanelFaceModeMask |
            NSFontPanelSizeModeMask |
            NSFontPanelCollectionModeMask |
            NSFontPanelTextColorEffectModeMask);
    
}

- (void)changeFont:(id)sender
{
    
    // ask the font panel (sender) to create a new font converting the current font according to the new settings
    NSFont *defaultFont = [sender convertFont:self.defaultFontText.font];
    // make sure to register the change
    [self changeDefaultFont:defaultFont];
    
}

- (void)changeAttributes:(id)sender
{
    
    // get the current font
    NSFont *defaultFont = self.defaultFontText.font;
    // ask the font panel (sender) to create a new font converting the current font according to the new attributes
    NSDictionary *attributes = [sender convertAttributes:defaultFont.fontDescriptor.fontAttributes];
    // get the color attribute
    NSColor *defaultColor = attributes[NSForegroundColorAttributeName];
    if (defaultColor) {
        // handle the color change
        [self changeDefaultFontColor:defaultColor];
        
    } else {
        
        // do nothing, don't support other attributes
        
    }
    
    
}

- (void)updateFontManager
{
    // make sure to update correctly the font panel
    NSFontManager *fontManager = [NSFontManager sharedFontManager];
    if (self.window.isKeyWindow) {
        // get the shared font panel
        NSFontPanel *fontPanel = [NSFontPanel sharedFontPanel];
        if ([fontPanel isVisible]) {
            [fontManager setTarget:self];
            [fontManager setSelectedFont:self.defaultFontText.font isMultiple:NO];
       }
    } else {
        if (fontManager.target == self) {
            // make sure to remove self as target of the font manager
            [fontManager setTarget:nil];
        }
    }
}

- (IBAction)fontsPanelAction:(id)sender {
    
    // check for option key pressed
    NSUInteger flags = [[NSApp currentEvent] modifierFlags]; // & NSDeviceIndependentModifierFlagsMask;
    BOOL optionPressed = ((flags & NSEventModifierFlagOption) == NSEventModifierFlagOption);
    
    if (optionPressed) {
        // reset to system font
        NSFont *font = [NSFont systemFontOfSize:[NSFont systemFontSize]];
        [self changeDefaultFont:font];
        return;
    }
    
    if ([NSFontPanel sharedFontPanelExists]) {
        // get the shared font panel
        NSFontPanel *fontPanel = [NSFontPanel sharedFontPanel];
        if ([fontPanel isVisible]) {
            // just close it and bail out
            [fontPanel orderOut:self];
            return;
        }
    }
    
    // make sure to update correctly the font panel
    [self updateFontManager];
    NSFontManager *fontManager = [NSFontManager sharedFontManager];
//    [fontManager setTarget:self];
//    [fontManager setSelectedFont:self.defaultFontText.font isMultiple:NO];
    // display it
    [fontManager orderFrontFontPanel:self];
    
}

- (IBAction)fontColorAction:(id)sender {
    
    self.defaultFontText.textColor = self.defaultFontColorWell.color;
    
}

- (IBAction)unitsPopupAction:(id)sender {
    
    // get the unit string representation
	NSString *rulerUnits = [[sender selectedItem] representedObject];

	// tell observers about the change
	[[NSNotificationCenter defaultCenter] postNotificationName:kRulerUnitsChangeNotification
														object:self
													  userInfo:[NSDictionary dictionaryWithObject:rulerUnits
																						   forKey:kRulerUnitsKey]];
	
}

#pragma mark - Registration pane methods

- (NSString *)appName
{
	
	// expose this for keypaths
	NSString *name = [NSString stringWithFormat:@"%@ %@",
                      [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"],
                      [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"]];
	
	return name;
	
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    
    if (context == KVO_CONTEXT_IS_COOL_CHANGED) {
        // a change in the registered staus of the app
        
#ifndef XSTORE
        
        // for the site app version the registration tab to select is
        // 0 for unregistered
        // 1 for registered
        // so get the integer value of the bool in the change dictionary and use it to set the tab index
        NSInteger intChange = [change[NSKeyValueChangeNewKey] integerValue];
        
        self.registrationTabIndex = intChange;
        
#elif defined XSTORE_LITE
      
        // for the MAS version of the app the registration tab to select is always 0
        self.registrationTabIndex = 0;
        
#endif  // !XSTORE
        
    }
    
}

- (IBAction)buy:(id)sender {
    
#ifdef XSTORE
#ifdef XSTORE_LITE
    
    // reset the buy button label to the price of the app
    self.purchaseButtonLabel = [self.product localizedPrice];
    // keep the window visible while the App Store sends its dialogs
    self.window.hidesOnDeactivate = NO;
    // move to the progress indicator tab
    self.registrationTabIndex = 1;
    // finally ask the Store to purchase the product
    [[NPStoreKitManager sharedInstance] purchaseProduct:self.product withDelegate:self];
    
#endif // XSTORE_LITE
#else

    // get the document controller
    NPDocumentController *documentController = [self documentController];

#ifdef USE_PADDLE
 
    [documentController buyWithWindow:self.window];

#else
    // the site version of the app goes the site web page
    
    // make a dummy object, tag 2 stands for the site store page
    NPTagMessenger *messenger = [[NPTagMessenger alloc] initWithTag:storeURL];
    // pass
    [documentController openURL:messenger];

#endif //USE_PADDLE
#endif // XSTORE
    
//#ifndef XSTORE
//
//    // the site version of the app goes the site web page
//
//    // get the document controller
//    NPDocumentController *documentController = [self documentController];
//
//    // make a dummy object, tag 2 stands for the site store page
//    NPTagMessenger *messenger = [[NPTagMessenger alloc] initWithTag:storeURL];
//    // pass
//    [documentController openURL:messenger];
//
//#elif defined XSTORE_LITE
//
//    // reset the buy button label to the price of the app
//    self.purchaseButtonLabel = [self.product localizedPrice];
//    // keep the window visible while the App Store sends its dialogs
//    self.window.hidesOnDeactivate = NO;
//    // move to the progress indicator tab
//    self.registrationTabIndex = 1;
//    // finally ask the Store to purchase the product
//    [[NPStoreKitManager sharedInstance] purchaseProduct:self.product withDelegate:self];
//
//#endif  // !XSTORE
    
}

#ifndef XSTORE

- (void)versionCheckDidRun:(NSNotification *)aNotification
{
    
    // get the version dictionary
    NSDictionary *versionDictionary = aNotification.userInfo;
    
    // look for an error object in it
    NSError *error = versionDictionary[kVersionCheckErrorKey];
    if (error) {
        // error found, store its info into the update details property bound to the details text view
        NSString *string = [NSString stringWithFormat:@"%@\n%@", error.localizedDescription, error.localizedRecoverySuggestion];
        NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:string];
        [attributedString beginEditing];
        
        // get the download page string and make it a link
        NSRange range = [attributedString.string rangeOfString:NSLocalizedStringFromTable(@"download page", @"Registration", @"download page")];
        
        [attributedString addAttribute:NSLinkAttributeName
                                 value:kApimacSiteUrl
                                 range:range];
        [attributedString addAttribute:NSForegroundColorAttributeName
                                 value:[NSColor blueColor]
                                 range:range];
        [attributedString addAttribute:NSUnderlineStyleAttributeName
                                 value:@(NSUnderlineStyleSingle)
                                 range:range];
        
        [attributedString endEditing];
        
        self.updateDetails = attributedString;
        
    } else {
        // no error, a new version has been found
        // get its version number
        NSString *versionString = versionDictionary[kVersionCheckLastVersionKey];
        if (versionString) {
            // use it to build a string to be stored into the update details property bound to the details text view
            NSString *string = [NSString stringWithFormat:NSLocalizedStringFromTable(@"New version %@ available.", @"Registration", @"New version available"), versionString];
            NSAttributedString *attributedString = [[NSAttributedString alloc] initWithString:string];
            self.updateDetails = attributedString;
        } else {
            // just in case no version string was found
            self.updateDetails = [[NSAttributedString alloc] initWithString:@""];
        }
    }
    
}

- (BOOL)registrationButtonEnabled
{
    
    // unregister always enabled when the app is registered
    if (self.registrationTabIndex) {
        return YES;
    }
    
    // remove spaces and dashes from the registration code
    NSString *pref = [self.codeTextField.stringValue stringByReplacingOccurrencesOfString:@"-" withString:@""];
    pref = [pref stringByReplacingOccurrencesOfString:@"" withString:@""];
    
    // enable register if there's an user name and a fitting code
#ifdef USE_PADDLE
    BOOL enable = (self.nameTextField.stringValue.isValidEmail) && (pref.length == 40);
#else
    BOOL enable = (self.nameTextField.stringValue.length > 0) && (pref.length == 13);
#endif // USE_PADDLE
    
    return enable;
    
}

- (NSString *)registrationButtonTitle
{
    
    NSString *title = (self.registrationTabIndex ?
                       NSLocalizedStringFromTable(@"Unregister This Copy", @"Registration", @"Unregister This Copy") :
                       NSLocalizedStringFromTable(@"Register", @"Registration", @"Register"));

    return title;
            
}

- (NSString *)registrationButtonTip
{
    
    NSString *tip = (self.registrationTabIndex ?
                     NSLocalizedStringFromTable(@"Remove the registration license", @"Registration", @"Remove the registration license") :
                     NSLocalizedStringFromTable(@"Register the application", @"Registration", @"Register the application"));

    return tip;
    
}

- (IBAction)toggleCool:(id)sender {
    
    NPDocumentController *documentController = [self documentController];
    
    if (documentController.isCool) {
        
        [documentController unCool:sender];
        
    } else {
        
#ifdef USE_PADDLE
        [documentController coolWithDictionary:@{kUserName: self.nameTextField.stringValue,
                                                 kPref: self.codeTextField.stringValue}
                                      inWindow:self.window];
#else
        if (![documentController coolWithDictionary:@{kUserName: self.nameTextField.stringValue,
                                                      kPref: self.codeTextField.stringValue}]) {
            
            [NSAlert showSheetModalForWindow:self.window
                                     message:NSLocalizedStringFromTable(@"Registration code is invalid.", @"Registration", @"Invalid code")
                             informativeText:NSLocalizedStringFromTable(@"Check that it is typed exactly as the one that was sent to you in the registration confirmation email.", @"Registration", @"Check code typing")
                                  alertStyle:NSAlertStyleWarning
                           cancelButtonTitle:nil
                           otherButtonTitles:@[NSLocalizedString(@"OK", @"OK")]
                      suppressionButtonTitle:nil
                                   onDismiss:nil
                                    onCancel:nil];
            
        }
#endif // !USE_PADDLE
        
    }
    
}

- (void)controlTextDidChange:(NSNotification *)aNotification
{
    
    // just trigger the observations for the registration button enabled key
    [self willChangeValueForKey:@"registrationButtonEnabled"];
    [self didChangeValueForKey:@"registrationButtonEnabled"];
    
}

#elif defined XSTORE_LITE

- (BOOL)animateActivity
{
    // animate the wheel when the registration tab index is 1
    return (self.registrationTabIndex == 1);
}

- (IBAction)restorePurchase:(id)sender
{
    
    // keep the window visible while the App Store sends its dialogs
    self.window.hidesOnDeactivate = NO;
    // move to the progress indicator tab
    self.registrationTabIndex = 1;
    // update the status label
    self.transactionStatusLabelText = NSLocalizedString(@"Restoring purchase…", @"Restoring purchase…");
    // ask the store to restore
    [[NPStoreKitManager sharedInstance] restorePurchasesWithDelegate:self];
    
}

#pragma mark - NPRolloverButton Delegate

- (void)mouseEnteredInButton:(NSButton *)button
{
 
    self.purchaseButtonLabel = NSLocalizedString(@"BUY NOW", @"BUY NOW");
    
}

- (void)mouseExitedFromButton:(NSButton *)button
{
    
    if (self.product) {

        self.purchaseButtonLabel = [self.product localizedPrice];

    }
    
}

#pragma mark - Storekit manager delegate

- (void)storekitAlertWithMessage:(NSString *)messageText informativeText:(NSString *)informativeText
{
    
    NSAlert *alert = [[NSAlert alloc] init];
    alert.messageText = messageText;
    alert.informativeText = informativeText;
    [alert runModal];
    
}

- (void)requestComplete:(NSDictionary *)result
{
    
    NSError *error = result[@"error"];
    if (error) {
//        NSLog(@"request error: %@", error.localizedDescription);
        if ([error.domain  isEqual: @"StoreKitManagerErrorDomain"]) {
            if (error.code == 666) { 
                // something wrong in our setup, let's free the app
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self documentController].isCool = YES;
                });
            } else {
//                NSString *messageText = [NSString stringWithFormat:@"%@\n%@", error.localizedDescription, error.localizedFailureReason];
                dispatch_async(dispatch_get_main_queue(), ^{
//                    self.transactionResultLabelText = messageText;
                     self.transactionStatusLabelText = @"";
                    self.registrationTabIndex = 0;
                    // message to the user
                    [self storekitAlertWithMessage:NSLocalizedString(@"An error occurred", @"An error occurred")
                                   informativeText:NSLocalizedString(@"Please try again later.", @"try again later.")];
               });
           }
        } else {
            NSString *messageText = nil;
            NSString *informativeText = NSLocalizedString(@"Please try again later.", @"try again later.");
            SKRequest *request = result[@"request"];
            if ([request isKindOfClass:[SKProductsRequest class]]) {
                messageText = NSLocalizedString(@"Product not found", @"Product not found");
            } else {
                messageText = NSLocalizedString(@"Restore not done", @"Restore not done");
            }
//            if (error.code != SKErrorUnknown && error.code != -128) {
//                // try to describe the problem
//                informativeText = [informativeText stringByAppendingFormat:@"\n%@", error.localizedDescription];
//            }
            dispatch_async(dispatch_get_main_queue(), ^{
//                self.transactionResultLabelText = messageText;
                self.transactionStatusLabelText = @"";
                self.registrationTabIndex = 0;
                [self storekitAlertWithMessage:messageText
                               informativeText:informativeText];
            });
        }
        return;
    }
    
    NSNumber *purchased = result[@"purchased"];
    if (purchased) {
        // product restored, unlock the app
        dispatch_async(dispatch_get_main_queue(), ^{
            [self documentController].isCool = [purchased boolValue];
       });
        return;
    }
    
    NSArray *products = result[@"products"];
    if (products.count > 0) {
        // currently manage just 1 product
        SKProduct *product = products[0];
        [[self.priceTag formatter] setLocale:product.priceLocale];
        self.product = product;
        self.purchaseButtonLabel = [self.product localizedPrice];
        dispatch_async(dispatch_get_main_queue(), ^{
            self.transactionStatusLabelText = nil;
            self.registrationTabIndex = 0;
        });
    }

}

- (void)transactionUpdate:(SKPaymentTransaction *)transaction
{
    
    if (transaction.transactionState == SKPaymentTransactionStatePurchasing) {
        // make sure our interface is waiting for purchase
        dispatch_async(dispatch_get_main_queue(), ^{
            self.registrationTabIndex = 1;
            self.transactionStatusLabelText = NSLocalizedString(@"Purchasing…", @"Purchasing…");
        });

    } else if (transaction.transactionState == SKPaymentTransactionStateDeferred) {
        // make sure our interface is waiting for purchase
        dispatch_async(dispatch_get_main_queue(), ^{
            self.registrationTabIndex = 1;
            self.transactionStatusLabelText = NSLocalizedString(@"Waiting for the App Store…", @"Waiting for the App Store…");
        });
        
    } else if (transaction.transactionState == SKPaymentTransactionStateFailed) {
        // alert the user
//        NSError *error = transaction.error;
        NSString *messageText = NSLocalizedString(@"Purchase not done", @"Purchase not done");
        NSString *informativeText = NSLocalizedString(@"Please try again later.", @"try again later.");
//        if (error.code != SKErrorUnknown) {
//            // try to describe the problem
//            messageText = [messageText stringByAppendingFormat:@"\n%@", error.localizedDescription];
//        }

        // do it on main thread
        dispatch_async(dispatch_get_main_queue(), ^{
//            self.transactionResultLabelText = messageText;
             self.transactionStatusLabelText = nil;
            // return our interface to the unregistered tab
            self.registrationTabIndex = 0;
            // display an alert to the user
            [self storekitAlertWithMessage:messageText informativeText:informativeText];
       });
        
    } else if (transaction.transactionState == SKPaymentTransactionStatePurchased) {
        // did it! should be handled by document controller
        dispatch_async(dispatch_get_main_queue(), ^{
            // clear the status message
            self.transactionStatusLabelText = nil;
       });

    } else if (transaction.transactionState == SKPaymentTransactionStateRestored) {
        // did it! should be handled by document controller
        dispatch_async(dispatch_get_main_queue(), ^{
            // clear the status message
           self.transactionStatusLabelText = nil;
        });
        
    }
    
}

#endif // !XStore

#pragma mark - Window Delegate


-(void)windowDidBecomeKey:(NSNotification *)notification
{
    [self updateFontManager];
    
#ifdef XSTORE_LITE
    
    // stupid hack to deal with weird behavior of window when returning from storekit alert dialogs (hopefully no one will notice ;-)
    if ([[NPStoreKitManager sharedInstance] status] == idle) {
        self.window.hidesOnDeactivate = YES;
    }
    
#endif  // XSTORE_LITE
    
}

- (void)windowDidResignKey:(NSNotification *)notification
{
    [self updateFontManager];    
}

- (void)windowWillClose:(NSNotification *)notification
{
    
    [self.delegate controllerWillCloseWindow:self];
    
}

@end
