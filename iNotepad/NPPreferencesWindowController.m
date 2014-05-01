//
//  NPPreferencesWindowController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 20-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPPreferencesWindowController.h"
#import "NSToolbar+Additions.h"

@interface NPPreferencesWindowController ()

/*!
 Private method to select a toolbar item having the passed identifier.
 @param paneIdentifier
 A string to identify which toobar item must be selected, will default to first item if no matching identifier is found.
 */
- (void)selectPane:(NSString *)paneIdentifier;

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

@end


@implementation NPPreferencesWindowController

+ (void)initialize
{
	
	// create a dictionary
	NSMutableDictionary *defaults = [NSMutableDictionary dictionary];
	
	// store an initial value for selected pane identifier
	[defaults setObject:@"GeneralPane" forKey:kSelectedPaneKey];
    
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

    // only 1 pane in dictionary
	self.panesDictionary = [NSDictionary dictionaryWithObjectsAndKeys:
                            self.generalPane, @"GeneralPane", nil];

    // the selected prefs pane
	[self selectPane:[userDefaults stringForKey:kSelectedPaneKey]];

}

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

#pragma mark - Font panel methods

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

- (IBAction)panelSelected:(id)sender {
	
	[self selectPane:[sender itemIdentifier] setTitle:[sender label]];
	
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

#pragma mark - Window Delegate

- (void)windowWillClose:(NSNotification *)notification
{
    
    [self.delegate controllerWillCloseWindow:self];
    
}

@end
