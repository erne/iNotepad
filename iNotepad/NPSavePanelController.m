//
//  NPSavePanelController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPSavePanelController.h"
//#import "NPPreferencesWindowController.h"
#import "EncodingManager.h"

#define SUPPRESS_PERFORM_SELECTOR_LEAK_WARNING(code)                    \
_Pragma("clang diagnostic push")                                        \
_Pragma("clang diagnostic ignored \"-Warc-performSelector-leaks\"")     \
code;                                                                   \
_Pragma("clang diagnostic pop")                                         \

// crate an object that acts as owner for the view
@interface NPAccessoryOwner : NSObject

// hooks to the view controls
@property (strong) IBOutlet NSView *accessoryView;
@property (weak) IBOutlet NSPopUpButton *formatsPopup;
@property (weak) IBOutlet NSPopUpButton *encodingsPopup;
@property (weak) IBOutlet NSButton *addExtensionCheckbox;

// the actions to be performed by the target
@property (readwrite) SEL formatsPopupSelector;
@property (readwrite) SEL encodingsPopupSelector;

@property (weak) id target;  // the object that will perform the selected actions
@property (strong) NSString *selectedFormat;
@property (strong) NSString *preferredFormat;

@property (readwrite) BOOL showSaveEncodingsPopup;
@property (readwrite) BOOL showExtensionCheckBox;

- (void)initAccessory;

- (IBAction)fileFormatsPopupSelected:(id)sender;
- (IBAction)fileEncodingsPopupSelected:(id)sender;
- (IBAction)addExtensionCheckboxChanged:(id)sender;

@end


@implementation NPAccessoryOwner

@synthesize showSaveEncodingsPopup;
@synthesize showExtensionCheckBox;

- (void)fillFormatsPopup
{
	
	// make sure to start with empty popup
	[self.formatsPopup removeAllItems];
	
	// make Auto the first option
	[self.formatsPopup addItemWithTitle:NSLocalizedString(@"Automatic", @"Automatic format")];
	[[self.formatsPopup lastItem] setRepresentedObject:@"Auto"];
    
	NSInteger itemToSelect = 0;
	
	NSArray *supportedFormats = [NSAttributedString textUnfilteredTypes];
	NSArray *excludeFormats = [NSArray arrayWithObjects:@"public.xml",
							   @"com.microsoft.word.dot",
							   @"org.openxmlformats.wordprocessingml.document.macroenabled",
							   @"org.openxmlformats.wordprocessingml.template",
							   @"org.openxmlformats.wordprocessingml.template.macroenabled",
							   @"org.oasis-open.opendocument.text-template",
							   @"org.openoffice.text",
							   @"org.openoffice.text-template",
							   nil];
	NSWorkspace *workSpace = [NSWorkspace sharedWorkspace];
	NSString *typeDescription = nil;
	for (NSString *type in supportedFormats) {
		
		if ((typeDescription = [workSpace localizedDescriptionForType:type])) {
			if (![excludeFormats containsObject:type] &&
				![[self.formatsPopup itemTitles] containsObject:typeDescription]) {
				[self.formatsPopup addItemWithTitle:typeDescription];
				[[self.formatsPopup lastItem] setRepresentedObject:type];
				if ([self.selectedFormat isEqualToString:type]) itemToSelect = [self.formatsPopup numberOfItems] - 1;
			}
		}
        
	}
    
	[self.formatsPopup selectItemAtIndex:itemToSelect];
	[self setShowSaveEncodingsPopup:[[NPSavePanelController sharedSavePanelController] isPlainTextType:[[self.formatsPopup selectedItem] representedObject]]];
	
}

- (void)initAddExtensionCheckbox
{
    
	if (self.preferredFormat) {
		// if we have a preferred format object we're handling a single note export and the extension checkbox is meant to force adding of proper extension
		// this makes sense only for plain text types and will be disabled otherwise
		[self setShowExtensionCheckBox:[self showSaveEncodingsPopup]];
		// if we have a preferred format we're handling a single note export
		[self.addExtensionCheckbox setState:([[NSUserDefaults standardUserDefaults] boolForKey:kExportAddExtensionKey] ? NSOnState : NSOffState)];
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
    
	// actually do nothing there
	if (self.formatsPopupSelector) {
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
	
	NSString *type = [[sender selectedItem] representedObject];
    
	NSSavePanel *savePanel = (NSSavePanel *)[sender window];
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
