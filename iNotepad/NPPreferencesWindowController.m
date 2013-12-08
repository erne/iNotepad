//
//  NPPreferencesWindowController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 20-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPPreferencesWindowController.h"
#import "NSToolbar+Additions.h"
#import "NPGlobalConstants.h"

@interface NPPreferencesWindowController ()

- (void)selectPane:(NSString *)paneIdentifier;
- (void)selectPane:(NSString *)paneIdentifier setTitle:(NSString *)title;
- (void)changeDefaultFont:(NSFont *)newFont;
- (void)changeDefaultFontColor:(NSColor *)newColor;

@property NSDictionary *panesDictionary;

@end

//NSString * const kRulerUnitsKey = @"RulerUnits";
//NSString * const kRulerUnitsChangeNotification = @"RulerUnitsChanged";
//NSString * const kDefaultFontKey = @"DefaultFont";
//NSString * const kDefaultFontColorKey = @"DefaultFontColor";
//NSString * const kDefaultFontChangeNotification = @"DefaultFontChanged";
//NSString * const kSelectedPaneKey = @"SelectedPane";
//NSString * const kExportFileTypeKey = @"ExportFileType";
//NSString * const kExportFileEncodingKey = @"ExportFileEncoding";
//NSString * const kExportAddExtensionKey = @"ExportAddExtension";

//static void* const KVO_CONTEXT_DEFAULT_COLOR_CHANGED = (void *)@"KVO_CONTEXT_DEFAULT_COLOR_CHANGED";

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

        self.fontsArray = [[NSFontManager sharedFontManager] availableFontFamilies];

        self.fontSizesArray = @[@(9),
                                @(10),
                                @(11),
                                @(12),
                                @(13),
                                @(14),
                                @(18),
                                @(24),
                                @(36),
                                @(48),
                                @(72)];
        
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

        self.formatsArray = [NSArray arrayWithArray:formats];

    }
    
    return self;
    
}

//- (void)dealloc
//{
//	
//	// unregister as observer
//	[[NSUserDefaults standardUserDefaults] removeObserver:self
//                                               forKeyPath:kDefaultFontColorKey
//                                                  context:KVO_CONTEXT_DEFAULT_COLOR_CHANGED];
//	
//}

- (void)windowDidLoad
{
    [super windowDidLoad];
    
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    
	// the selected units
	NSString *selectedUnits = [userDefaults stringForKey:kRulerUnitsKey];
	[self.unitsPopup selectItemWithTitle:selectedUnits];
	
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

//- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
//{
//    
//	if (context == KVO_CONTEXT_DEFAULT_COLOR_CHANGED) {
//		// set the color of default text
//		self.defaultFontText.textColor = self.defaultFontColorWell.color;
//	}
//	
//}

- (void)selectPane:(NSString *)paneIdentifier
{
	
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
        NSString *fontName = newFont.displayName;
        if (!fontName) {
            fontName = newFont.fontName;
        }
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
    
    NSFont *defaultFont = [sender convertFont:self.defaultFontText.font];
    [self changeDefaultFont:defaultFont];
    
}

- (void)changeAttributes:(id)sender
{
    
    NSFont *defaultFont = self.defaultFontText.font;
    NSDictionary *attributes = [sender convertAttributes:defaultFont.fontDescriptor.fontAttributes];
    NSColor *defaultColor = attributes[NSForegroundColorAttributeName];
    if (defaultColor) {
        [self changeDefaultFontColor:defaultColor];
    } else {
        
        // do nothing, don't support other attributes
        
//        NSFontDescriptor *fontDescriptor = [NSFontDescriptor fontDescriptorWithFontAttributes:attributes];
//        defaultFont = [NSFont fontWithDescriptor:fontDescriptor size:defaultFont.pointSize];
//        [self changeDefaultFont:defaultFont];
//        NSString *fontName = defaultFont.displayName;
//        if (!fontName) {
//            fontName = defaultFont.fontName;
//        }
//        NSAttributedString *attributedString = [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@ - %8.1f", fontName, defaultFont.pointSize]
//                                                                               attributes:attributes];
//        self.defaultFontText.attributedStringValue = attributedString;
    }
    
    
}

- (IBAction)panelSelected:(id)sender {
	
	[self selectPane:[sender itemIdentifier] setTitle:[sender label]];
	
}

- (IBAction)fontsPanelAction:(id)sender {
    
    if ([NSFontPanel sharedFontPanelExists]) {
        NSFontPanel *fontPanel = [NSFontPanel sharedFontPanel];
        if ([fontPanel isVisible]) {
            [fontPanel orderOut:self];
            return;
        }
    }
    
    NSFontManager *fontManager = [NSFontManager sharedFontManager];
    [fontManager setTarget:self];
    [fontManager setSelectedFont:self.defaultFontText.font isMultiple:NO];
    [fontManager orderFrontFontPanel:self];
    
}

- (IBAction)fontColorAction:(id)sender {
    
    self.defaultFontText.textColor = self.defaultFontColorWell.color;
    
}

- (IBAction)unitsPopupAction:(id)sender {
    
	NSString *rulerUnits = [[sender selectedItem] representedObject];
//	// store it into defaults
//	[[NSUserDefaults standardUserDefaults] setObject:rulerUnits forKey:kRulerUnitsKey];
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
