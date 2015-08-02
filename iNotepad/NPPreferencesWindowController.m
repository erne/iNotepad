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

#ifndef XSTORE
#import "NPVersionCheck.h"
#endif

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

// disabled support for fonts popup, default font is chosen via the font panel
///*!
// Private array to store the available fonts to be displayed in the fonts popup.
// */
//@property (strong, nonatomic) NSArray *fontsArray;
//
///*!
// Private array to store the available font sizes to be displayed in the font sizes popup.
// */
//@property (strong, nonatomic) NSArray *fontSizesArray;

#ifndef XSTORE
- (void)versionCheckDidRun:(NSNotification *)aNotification;
#endif // !XSTORE

@end


//#ifndef XSTORE
static void* const KVO_CONTEXT_IS_COOL_CHANGED = (void *)@"KVO_CONTEXT_IS_COOL_CHANGED";
//static void* const KVO_CONTEXT_REGISTRATION_TAB_INDEX_CHANGED = (void *)@"KVO_CONTEXT_REGISTRATION_TAB_INDEX_CHANGED";
//#endif // !XSTORE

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
        
//        [self addObserver:self
//               forKeyPath:@"registrationTabIndex"
//                  options:NSKeyValueObservingOptionNew
//                  context:KVO_CONTEXT_REGISTRATION_TAB_INDEX_CHANGED];

        NPDocumentController *documentController = [self documentController];
        
        self.registrationTabIndex = documentController.isCool;
        
        [documentController addObserver:self
                             forKeyPath:@"isCool"
                                options:NSKeyValueObservingOptionNew
                                context:KVO_CONTEXT_IS_COOL_CHANGED];
        
#ifndef XSTORE
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(versionCheckDidRun:)
                                                     name:kVersionCheckNotification
                                                   object:nil];
        
#endif // !XSTORE
        
        // we bind these arrays to popups in the nib
		self.unitsArray = @[@{@"title" : NSLocalizedString(@"Inches", @"Inches"), @"object" : @"Inches"},
                            @{@"title" : NSLocalizedString(@"Centimeters", @"Centimeters"), @"object" : @"Centimeters"},
                            @{@"title" : NSLocalizedString(@"Points", @"Points"), @"object" : @"Points"},
                            @{@"title" : NSLocalizedString(@"Picas", @"Picas"), @"object" : @"Picas"}];

        // disabled support for fonts popup, default font is chosen via the font panel
//        self.fontsArray = [[NSFontManager sharedFontManager] availableFontFamilies];
//
//        self.fontSizesArray = @[@(9),
//                                @(10),
//                                @(11),
//                                @(12),
//                                @(13),
//                                @(14),
//                                @(18),
//                                @(24),
//                                @(36),
//                                @(48),
//                                @(72)];
        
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
//    [self removeObserver:self forKeyPath:@"registrationTabIndex"];
    
    id documentController = [NSDocumentController sharedDocumentController];
    [documentController removeObserver:self forKeyPath:@"isCool"];
    
#ifndef XSTORE
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
#endif // !XSTORE

}

- (void)windowDidLoad
{
    // call super
    [super windowDidLoad];
    
    // get the user defaults
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    
	// the selected units (now selected via bindings to user defaults) 
//	NSString *selectedUnits = [userDefaults stringForKey:kRulerUnitsKey];
//    NSUInteger index = [self.unitsArray indexOfObjectPassingTest:^BOOL(id obj, NSUInteger idx, BOOL *stop) {
//        return [selectedUnits isEqualToString:[obj objectForKey:@"object"]];
//    }];
//	[self.unitsPopup selectItemAtIndex:index];
	
	// the selected font
	NSFont *defaultFont = [NSKeyedUnarchiver unarchiveObjectWithData:[userDefaults objectForKey:kDefaultFontKey]];
    NSColor *defaultColor = [NSKeyedUnarchiver unarchiveObjectWithData:[userDefaults objectForKey:kDefaultFontColorKey]];
    self.defaultFontText.font = defaultFont;
    self.defaultFontText.textColor = defaultColor;
    NSString *fontName = defaultFont.displayName;
    if (!fontName) {
        fontName = defaultFont.fontName;
    }
    self.defaultFontText.stringValue = [NSString stringWithFormat:@"%@ - %.1f", fontName, defaultFont.pointSize];
    [self.defaultFontColorWell setColor:defaultColor];

    // disabled support for fonts popup, using fonts panel
//	[fontsPopup selectItemWithTitle:[defaultFont familyName]];
//	[fontSizeCombo setObjectValue:[NSNumber numberWithFloat:[defaultFont pointSize]]];

//    // register to observe the isRegistered property of the app controller
//    [userDefaults addObserver:self
//                   forKeyPath:kDefaultFontColorKey
//                      options:NSKeyValueObservingOptionNew
//                      context:KVO_CONTEXT_DEFAULT_COLOR_CHANGED];

    
#ifdef XSTORE
	
	// MacStore will not allow registration or update check
	[[[self window] toolbar] removeItemAtIndex:1];
	[[[self window] toolbar] removeItemAtIndex:1];
	
	// 2 panes in dictionary
	self.panesDictionary = @{kGeneralPane: self.generalPane,
                             kAppStorePane: self.appStorePane};
    
    // the store needs to be checked for availability and price
    self.registrationTabIndex = 2;
    self.transactionStatusLabelText = NSLocalizedString(@"Waiting for the App Store…", @"Waiting for the App Store");
    [[NPStoreKitManager sharedInstance] checkAvailableProducts:self];
    
#else
	
    // MacStore will not allow in app purchase
    [[[self window] toolbar] removeItemAtIndex:3];

    // 3 panes in dictionary
	self.panesDictionary = @{kGeneralPane: self.generalPane,
                             kUpdatesPane: self.updatesPane,
                             kRegistrationPane: self.registrationPane};
	
//	NSString *updateStatusString;
//    
//	// not available for 10.5
//	//[dateFormatter setDoesRelativeDateFormatting:YES];
//	
//	// the update pane
//	NSDate *lastUpdateChekDate = [[SUUpdater sharedUpdater] lastUpdateCheckDate];
//	if (lastUpdateChekDate) {
//		// create a date formatter
//		NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
//		[dateFormatter setTimeStyle:NSDateFormatterShortStyle];
//		[dateFormatter setDateStyle:NSDateFormatterLongStyle];
//		updateStatusString = [NSString stringWithFormat:NSLocalizedString(@"Last update check run on %@", "Last update status"),
//                              [dateFormatter stringFromDate:lastUpdateChekDate]];
//		
//		[dateFormatter release];
//		
//	} else {
//		updateStatusString = NSLocalizedString(@"Update check never run", "Update check never run");
//	}
//    
//	[updateStatus setStringValue:updateStatusString];
    
#endif

    // the selected prefs pane
	[self selectPane:[userDefaults stringForKey:kSelectedPaneKey]];

}

+ (NSSet *)keyPathsForValuesAffectingValueForKey:(NSString *)key
{
    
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
		[[NSUserDefaults standardUserDefaults] setObject:[NSKeyedArchiver archivedDataWithRootObject:newFont] forKey:kDefaultFontKey];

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
		[[NSUserDefaults standardUserDefaults] setObject:[NSKeyedArchiver archivedDataWithRootObject:newColor] forKey:kDefaultFontColorKey];
        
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

- (NSUInteger)validModesForFontPanel:(NSFontPanel *)fontPanel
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

- (IBAction)fontsPanelAction:(id)sender {
    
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
    NSFontManager *fontManager = [NSFontManager sharedFontManager];
    [fontManager setTarget:self];
    [fontManager setSelectedFont:self.defaultFontText.font isMultiple:NO];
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
    
    NSInteger intChange = [change[NSKeyValueChangeNewKey] integerValue];
    
//    if (context == KVO_CONTEXT_REGISTRATION_TAB_INDEX_CHANGED) {
    
        //        [self willChangeValueForKey:@"registrationButtonEnabled"];
        //        [self didChangeValueForKey:@"registrationButtonEnabled"];
        
        //        if (intChange == 0) {
        //
        ////            self.registrationButtonTitle = NSLocalizedString(@"Register", @"Register");
        ////            self.registrationButtonEnabled = self.registrationButtonEnabled = (self.nameTextField.stringValue.length > 0) && (self.codeTextField.stringValue.length >= 13);
        //
        //        } else {
        //
        //            self.registrationButtonTitle = NSLocalizedString(@"Unregister This Copy", @"Unregister This Copy");
        //            self.re @"Remove the registration license"
        //            self.registrationButtonEnabled = YES;
        //
        //        }
        
//    } else
    
    if (context == KVO_CONTEXT_IS_COOL_CHANGED) {
        
        self.registrationTabIndex = intChange;
        
    }
    
}

- (IBAction)buy:(id)sender {
    
#ifndef XSTORE
    
    NPDocumentController *documentController = [self documentController];
    
    // make a dummy object
    NPTagMessenger *messenger = [[NPTagMessenger alloc] initWithTag:2];
    [documentController openURL:messenger];
    
#else
    
    self.window.hidesOnDeactivate = NO;
    self.registrationTabIndex = 2;
    [[NPStoreKitManager sharedInstance] purchaseProduct:self.product withDelegate:self];
    
#endif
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
//        NSString *appName = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"];
        NSString *string = [NSString stringWithFormat:@"%@\n%@", error.localizedDescription, error.localizedRecoverySuggestion];
        NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:string];
//        string = [NSString stringWithFormat:NSLocalizedStringFromTable(@"Please check if there is an update for %@ in the download page of our website.", @"Registration", @"Please check download page"), appName];
        [attributedString beginEditing];
        
//        [attributedString appendAttributedString:[[NSAttributedString alloc] initWithString:string]];
        
        NSRange range = [attributedString.string rangeOfString:NSLocalizedStringFromTable(@"download page", @"Registration", @"download page")];
        
        [attributedString addAttribute:NSLinkAttributeName
                                 value:kApimacSiteUrl
                                 range:range];
        [attributedString addAttribute:NSForegroundColorAttributeName
                                 value:[NSColor blueColor]
                                 range:range];
        [attributedString addAttribute:NSUnderlineStyleAttributeName
                                 value:@(NSSingleUnderlineStyle)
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
    
    // unregister always enabled
    if (self.registrationTabIndex) {
        return YES;
    }
    
    // remove spaces and dashes from the registration code
    NSString *pref = [self.codeTextField.stringValue stringByReplacingOccurrencesOfString:@"-" withString:@""];
    pref = [pref stringByReplacingOccurrencesOfString:@"" withString:@""];
    
    // enable register if there's an user name and a fitting code
    return (self.nameTextField.stringValue.length > 0) && (pref.length == 13);
    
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
        
        if (![documentController coolWithDictionary:@{kUserName: self.nameTextField.stringValue,
                                                      kPref: self.codeTextField.stringValue}]) {
            
            [NSAlert showSheetModalForWindow:self.window
                                     message:NSLocalizedStringFromTable(@"Registration code is invalid.", @"Registration", @"Invalid code")
                             informativeText:NSLocalizedStringFromTable(@"Check that it is typed exactly as the one that was sent to you in the registration confirmation email.", @"Registration", @"Check code typing")
                                  alertStyle:NSWarningAlertStyle
                           cancelButtonTitle:nil
                           otherButtonTitles:@[NSLocalizedString(@"OK", @"OK")]
                      suppressionButtonTitle:nil
                                   onDismiss:nil
                                    onCancel:nil];
            
        }
        
    }
    
}

- (void)controlTextDidChange:(NSNotification *)aNotification
{
    
    [self willChangeValueForKey:@"registrationButtonEnabled"];
    [self didChangeValueForKey:@"registrationButtonEnabled"];
    
//    self.registrationButtonEnabled = (self.nameTextField.stringValue.length > 0) && (self.codeTextField.stringValue.length >= 13);
    
}

//- (IBAction)checkVersion:(id)sender {
//    
//    [[self documentController] checkVersion:sender];
//    
//}

#else

- (BOOL)animateActivity
{
    return (self.registrationTabIndex == 2);
}

- (IBAction)restorePurchase:(id)sender
{
    
    self.window.hidesOnDeactivate = NO;
    self.registrationTabIndex = 2;
    self.transactionStatusLabelText = NSLocalizedString(@"Restoring purchase…", @"Restoring purchase…");
    [[NPStoreKitManager sharedInstance] restorePurchasesWithDelegate:self];
    
}

#pragma mark - Storekit manager delegate

- (void)requestComplete:(NSDictionary *)result
{

    NSError *error = result[@"error"];
    if (error) {
        NSLog(@"request error: %@", error.localizedDescription);
        if ([error.domain  isEqual: @"StoreKitManagerErrorDomain"]) {
            if (error.code == 666) {
                // something wrong in our setup, let's free the app
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self documentController].isCool = YES;
                });
            } else {
                NSString *messageText = [NSString stringWithFormat:@"%@\n%@", error.localizedDescription, error.localizedFailureReason];
                dispatch_async(dispatch_get_main_queue(), ^{
                    self.transactionResultLabelText = messageText;
                    self.transactionStatusLabelText = @"";
                    self.registrationTabIndex = 0;
                });
           }
        } else {
            NSString *messageText = nil;
            SKRequest *request = result[@"request"];
            if ([request isKindOfClass:[SKProductsRequest class]]) {
                messageText = NSLocalizedString(@"Product not found", @"Product not found");
            } else {
                messageText = NSLocalizedString(@"Restore not done", @"Restore not done");
            }
            if (error.code != SKErrorUnknown && error.code != -128) {
                // try to describe the problem
                messageText = [messageText stringByAppendingFormat:@"\n%@", error.localizedDescription];
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                self.transactionResultLabelText = messageText;
                self.transactionStatusLabelText = @"";
                self.registrationTabIndex = 0;
            });
        }
        return;
    }
    
    NSNumber *purchased = result[@"purchased"];
    if (purchased) {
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
        dispatch_async(dispatch_get_main_queue(), ^{
            self.transactionStatusLabelText = @"";
            self.registrationTabIndex = 0;
        });
    }

}

- (void)transactionUpdate:(SKPaymentTransaction *)transaction
{
    
    if (transaction.transactionState == SKPaymentTransactionStatePurchasing) {
        // make sure our interface is waiting for purchase
        dispatch_async(dispatch_get_main_queue(), ^{
            self.registrationTabIndex = 2;
            self.transactionStatusLabelText = NSLocalizedString(@"Purchasing…", @"Purchasing…");
        });

    } else if (transaction.transactionState == SKPaymentTransactionStateDeferred) {
        // make sure our interface is waiting for purchase
        dispatch_async(dispatch_get_main_queue(), ^{
            self.registrationTabIndex = 2;
            self.transactionStatusLabelText = NSLocalizedString(@"Waiting for the App Store…", @"Waiting for the App Store…");
        });
        
    } else if (transaction.transactionState == SKPaymentTransactionStateFailed) {
        // alert the user
        NSError *error = transaction.error;
        NSString *messageText = NSLocalizedString(@"Purchase not done", @"Purchase not done");
        if (error.code != SKErrorUnknown) {
            // try to describe the problem
            messageText = [messageText stringByAppendingFormat:@"\n%@", error.localizedDescription];
        }

        // do it on main thread
        dispatch_async(dispatch_get_main_queue(), ^{
            // disable alert since conflicts with some core animation stuff (apple bug?)
//             dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//                [alert runModal];
//            });
            
            self.transactionResultLabelText = messageText;
             self.transactionStatusLabelText = @"";
            // return our interface to the unregistered tab
            self.registrationTabIndex = 0;
        });
        
    } else if (transaction.transactionState == SKPaymentTransactionStatePurchased) {
        // did it! should be handled by document controller
        dispatch_async(dispatch_get_main_queue(), ^{
            self.transactionStatusLabelText = @"";
        });

    } else if (transaction.transactionState == SKPaymentTransactionStateRestored) {
        // did it! should be handled by document controller
        dispatch_async(dispatch_get_main_queue(), ^{
            self.transactionStatusLabelText = @"";
        });
        
    }
    
}

#endif // !XStore

#pragma mark - Window Delegate

- (void)windowWillClose:(NSNotification *)notification
{
    
    [self.delegate controllerWillCloseWindow:self];
    
}

- (void)windowDidBecomeKey:(NSNotification *)notification
{
    
    // stupid hack to deal with weird behavior of window when returning from storekit alert dialogs (hopefully no one will notice ;-)
    self.window.hidesOnDeactivate = YES;
    
}

@end
