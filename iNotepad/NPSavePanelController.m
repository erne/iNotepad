//
//  NPSavePanelController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPSavePanelController.h"
#import "EncodingManager.h"

// ignore the warning for the eventual leak triggered by the performSelector method on target of generic id class
#define SUPPRESS_PERFORM_SELECTOR_LEAK_WARNING(code)                    \
_Pragma("clang diagnostic push")                                        \
_Pragma("clang diagnostic ignored \"-Warc-performSelector-leaks\"")     \
code;                                                                   \
_Pragma("clang diagnostic pop")                                         \

/*!
 An object that acts as owner for the view.
 */
@interface NPAccessoryOwner : NSObject

// hooks to the view controls
/*!
 Hook to the view itself.
 */
@property (strong) IBOutlet NSView *accessoryView;

/*!
 The popup to display the available file formats for save.
 */
@property (weak) IBOutlet NSPopUpButton *formatsPopup;

/*!
 The popup to display the available file encodings for save.
 */
@property (weak) IBOutlet NSPopUpButton *encodingsPopup;

/*!
 * A checkbox to handle the extension on saved files.
 *
 * If we're saving a single file it will be used to choose whether a default .txt file extension should be added in case file name has no extension assigned.
 *
 * If we're saving more than one file it will be used to choose whether these files extension will be shown or hidden in Finder.
 */
@property (weak) IBOutlet NSButton *addExtensionCheckbox;

// the actions to be performed by the target
/*!
 The actions to be performed by the target when a format is selected.
 */
@property (readwrite) SEL formatsPopupSelector;

/*!
 The actions to be performed by the target when an encoding is selected.
 */
@property (readwrite) SEL encodingsPopupSelector;

/*!
 The object that will perform the selected actions.
 */
@property (weak) id target;

/*!
 The file format currently selected.
 */
@property (strong) NSString *selectedFormat;

/*!
 The preferred file format.
 */
@property (strong) NSString *preferredFormat;

/*!
 Flag to determine if the encodings popup must be displayed.
 */
@property (readwrite) BOOL showSaveEncodingsPopup;

/*!
 Flag to determine if the extension checkbox is meant to handle the hide extension in Finder option.
 */
@property (readwrite) BOOL showExtensionCheckBox;

/*!
 Method to fill the formats popup.
 */
- (void)fillFormatsPopup;

/*!
 Method to properly init the extension checkbox.
 */
- (void)initAddExtensionCheckbox;

/*!
 Method to set up the accessory view.
 */
- (void)initAccessory;

/*!
 Action method to handle the selection of an item in the formats popup.
 */
- (IBAction)fileFormatsPopupSelected:(id)sender;

/*!
 Action method to handle the selection of an item in the encodings popup.
 */
- (IBAction)fileEncodingsPopupSelected:(id)sender;

/*!
 Action method to handle value change in the extension checkbox.
 */
- (IBAction)addExtensionCheckboxChanged:(id)sender;

@end

@implementation NPAccessoryOwner

- (void)fillFormatsPopup
{
	
	// make sure to start with empty popup
	[self.formatsPopup removeAllItems];
	
	// make Auto the first option
	[self.formatsPopup addItemWithTitle:NSLocalizedString(@"Automatic", @"Automatic format")];
	[[self.formatsPopup lastItem] setRepresentedObject:@"Auto"];
    
    // init selection to auto
	NSInteger itemToSelect = 0;
	
    // get all the formats supported by NSAttributedString
	NSArray *supportedFormats = [NSAttributedString textUnfilteredTypes];

    // get the formats we don't want to handle
    NSArray *excludeFormats = [NSArray arrayWithObjects:@"public.xml",
							   @"com.microsoft.word.dot",
							   @"org.openxmlformats.wordprocessingml.document.macroenabled",
							   @"org.openxmlformats.wordprocessingml.template",
							   @"org.openxmlformats.wordprocessingml.template.macroenabled",
							   @"org.oasis-open.opendocument.text-template",
							   @"org.openoffice.text",
							   @"org.openoffice.text-template",
							   nil];
    
    // get the shared workspace
	NSWorkspace *workSpace = [NSWorkspace sharedWorkspace];
    // init a var for description
	NSString *typeDescription = nil;
    // iterate types
	for (NSString *type in supportedFormats) {
		
		if ((typeDescription = [workSpace localizedDescriptionForType:type])) {
            // got a description for the type
			if (![excludeFormats containsObject:type] &&
				![[self.formatsPopup itemTitles] containsObject:typeDescription]) {
                // the type is not in the excluded list and its description is not already in list (different types can have the same description), so add the item to the popup with type description as title
				[self.formatsPopup addItemWithTitle:typeDescription];
                // set the represented object to type
				[[self.formatsPopup lastItem] setRepresentedObject:type];
                // check if the type is the one that we want to be initially selected
				if ([self.selectedFormat isEqualToString:type]) itemToSelect = [self.formatsPopup numberOfItems] - 1;
			}
		}
        
	}
    
    // select initial item
	[self.formatsPopup selectItemAtIndex:itemToSelect];
    
    // display the encodings popup only if the selected type conforms to plain text
	[self setShowSaveEncodingsPopup:[[NPSavePanelController sharedSavePanelController] isPlainTextType:[[self.formatsPopup selectedItem] representedObject]]];
	
}

- (void)initAddExtensionCheckbox
{
    
	if (self.preferredFormat) {
		// if we have a preferred format object we're handling a single note export and the extension checkbox is meant to force adding of proper extension
		// this makes sense only for plain text types and will be disabled otherwise
		[self setShowExtensionCheckBox:[self showSaveEncodingsPopup]];
		// if we have a preferred format we're handling a single note export
        [self.addExtensionCheckbox setState:([[NSUserDefaults standardUserDefaults] boolForKey:kExportAddExtensionKey] ? NSControlStateValueOn : NSControlStateValueOff)];
	} else {
		// we're handling multiple notes export
		[self.addExtensionCheckbox setTitle:NSLocalizedString(@"Hide extension", @"Hide extension")];
		// if we don't have a preferred format object we're handling multiple notes export and the extension checkbox is meant to decide if exported files should have a visible extension
		// so we shall enable it for choice
		[self setShowExtensionCheckBox:YES];
		[self.addExtensionCheckbox setToolTip:nil];
		// remove any existing binding from nib
		[self.addExtensionCheckbox unbind:NSValueBinding];
		// bind it to user defaults hide extension value
		[self.addExtensionCheckbox bind:NSValueBinding
                               toObject:[NSUserDefaults standardUserDefaults]
                            withKeyPath:@"NSNavLastUserSetHideExtensionButtonState"
                                options:nil];
	}
	
}

- (void)initAccessory
{
    
	[self fillFormatsPopup];
	[self initAddExtensionCheckbox];
	
}

- (IBAction)fileFormatsPopupSelected:(id)sender
{
    
	if (self.formatsPopupSelector) {
        // time to call the selector on target
        SUPPRESS_PERFORM_SELECTOR_LEAK_WARNING(
		[self.target performSelector:self.formatsPopupSelector withObject:sender];
                                               )
	}
	
	// we should enable encodings choice only for plain text document files
	[self setShowSaveEncodingsPopup:[[NPSavePanelController sharedSavePanelController] isPlainTextType:[[self.formatsPopup selectedItem] representedObject]]];
	
	// if we have a preferred format object we're handling a single note export and the extension checkbox is meant to force adding of proper extension
	// this makes sense only for plain text types and will be disabled otherwise
	// if we don't have a preferred format object we're handling multiple notes export and the extension checkbox is meant to decide if exported files should have a visible extension
	// so we shall enable it for choice
	[self setShowExtensionCheckBox:(self.preferredFormat ? [self showSaveEncodingsPopup] : YES)];
	
    // get the selected type
	NSString *type = [[sender selectedItem] representedObject];
    
    // get the calling save panel
	NSSavePanel *savePanel = (NSSavePanel *)[sender window];
    
    // init allow other file types flag
	BOOL allowOtherFileTypes = NO;
	
	if ([type isEqualToString:@"Auto"]) {
		type = self.preferredFormat;  // may be nil, in which case the target will decide best format to use
	} else {
		if (self.preferredFormat) {
			// if we have a preferred format we're handling a single note export
			if ([self showSaveEncodingsPopup]) {
				// if we show the encodings popup we want to export a plain text file
				if ([self.addExtensionCheckbox state]) {
					// if we force an extension we must allow other file types so that user will have the option to use an extension of his choice
					allowOtherFileTypes = YES;
				} else {
					// we don't force any extension, pass nil to the allowed file types function
					type = nil;
				}
			}
		}
	}
    
	[savePanel setAllowsOtherFileTypes:allowOtherFileTypes];
    if (type) {
        [savePanel setAllowedFileTypes:@[type]];
    }
	
}

- (IBAction)fileEncodingsPopupSelected:(id)sender
{
	
	// actually do nothing there
	if (self.encodingsPopupSelector) {
        SUPPRESS_PERFORM_SELECTOR_LEAK_WARNING(
		[self.target performSelector:self.encodingsPopupSelector withObject:self.encodingsPopup];
                                               )
	}
	
}

- (IBAction)addExtensionCheckboxChanged:(id)sender
{
	
	if (self.preferredFormat) {
		// if we have a preferred format we're handling a single note export
		NSSavePanel *savePanel = (NSSavePanel *)[sender window];
		// if we force an extension we must allow other file types so that user will have the option to use an extension of his choice
		[savePanel setAllowsOtherFileTypes:[sender state]];
		// if we don't force any extension we pass nil to allow any file type to be saved
		[savePanel setAllowedFileTypes:[sender state] ? [NSArray arrayWithObject:(NSString *)kUTTypePlainText] : nil];
	}
	
}

@end

@implementation NPSavePanelController

// class method
+ (NPSavePanelController *)sharedSavePanelController
{
	
    // single instance
    static NPSavePanelController *sharedInstance = nil;

    static dispatch_once_t onceToken;
    
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    
	return sharedInstance;
    
}

// Return thesupported formats
//+ (NSArray *)fileFormats
//{
//
//	static NSMutableArray *fileFormats = nil;
//
//	if (!fileFormats) {
//		NSArray *supportedFormats = [NSAttributedString textUnfilteredTypes];
//		NSWorkspace *workSpace = [NSWorkspace sharedWorkspace];
//		for (NSString *type in supportedFormats) {
//
//			[fileFormats addObject:[NSDictionary dictionaryWithObjectsAndKeys:
//									[workSpace localizedDescriptionForType:type],
//									@"typeDescription",
//									type,
//									@"typeUTI", nil]];
//
//		}
//
//	}
//
//	return fileFormats;
//
//}

+ (NSView *)saveAccessoryView:(NSString *)selectedFormat
              preferredFormat:(NSString *)preferredFormat  // this may be nil, thus deferring the choice of a preferred format to the target
					   target:(id)target
		 formatsPopupSelector:(SEL)formatsPopupSelector
	   encodingsPopupSelector:(SEL)encodingsPopupSelector
// addExtensionCheckboxSelector:(SEL)addExtensionCheckboxSelector
{
	
	// create the owner object
	NPAccessoryOwner *owner = [[NPAccessoryOwner alloc] init];
    [self sharedSavePanelController].owner = owner;
    
	// load the nib with the owner
	if (![[NSBundle mainBundle] loadNibNamed:@"NPSaveAccessory"
                                       owner:owner
                             topLevelObjects:nil]) {
        //		NSLog(@"Failed to load SaveAccessory.xib");
		return nil;
	}
	
	// pass arguments to owner
	owner.selectedFormat = selectedFormat;
	owner.preferredFormat = preferredFormat;  // this may be nil, thus deferring the choice of a preferred format to the target
	owner.target = target;
	owner.formatsPopupSelector = formatsPopupSelector;
	owner.encodingsPopupSelector = encodingsPopupSelector;
    //	owner->addExtensionCheckboxSelector = addExtensionCheckboxSelector;
    
	// tell the owner to do init job
	[owner initAccessory];
	
	// handle encoding with the singleton instance of Encoding Manager
	[[EncodingManager sharedInstance] setupPopUpCell:[owner.encodingsPopup cell]
									selectedEncoding:[[NSUserDefaults standardUserDefaults] integerForKey:kExportFileEncodingKey]
									withDefaultEntry:NO];
	
	// pass back the view loaded by owner
	return owner.accessoryView;
	
}

- (BOOL)isPlainTextType:(NSString *)type
{
    
	NSWorkspace *workspace = [NSWorkspace sharedWorkspace];
	
	if ([workspace type:type conformsToType:(NSString *)kUTTypePlainText]) {
		return YES;
	}
	
	return NO;
	
}

@end
