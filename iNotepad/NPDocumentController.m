//
//  NPDocumentController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPDocumentController.h"
#import "NPNoteDataProvider.h"

//@interface NSKeyedUnarchiver (PlistExplorer)
//
//- (id)_blobForCurrentObject; // returns the current blob object
////- (void)setClass:(Class)arg1 forClassName:(NSString*)name;
////- (void)reset;
//
//@end

@implementation NPDocumentController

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

#pragma mark menu delegate methods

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

@end
