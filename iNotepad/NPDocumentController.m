//
//  NPDocumentController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPDocumentController.h"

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

//+ (void)restoreWindowWithIdentifier:(NSString *)identifier state:(NSCoder *)state completionHandler:(void (^)(NSWindow *, NSError *))completionHandler
//{
//    
//    NSArray *splitPaneWidths = [state decodeObjectForKey:@"splitPaneWidths"];
//    NSInteger count = splitPaneWidths.count - 1;
//    
//    NSLog(@"Window panes: %@", splitPaneWidths);
//    
//    [super restoreWindowWithIdentifier:identifier state:state completionHandler:^(NSWindow *window, NSError *error) {
//        
//        if ([identifier isEqualToString:@"NPMainWindow"]) {
//            
//            NSSplitView *splitView = [[[window contentView] subviews] objectAtIndex:0];
//            
//            NSAssert([splitView isKindOfClass:[NSSplitView class]], @"Not the expected NSSplitview object");
//            
//            float width = 0.0;
//            for (NSInteger i = 0; i < count; i++) {
//                
//                NSNumber *widthNumber = splitPaneWidths[i];
//                width = width + widthNumber.floatValue;
//                [splitView setPosition:width ofDividerAtIndex:i];
//                
//            }
//            
//            completionHandler(window, error);
//
//        }
//         
//    } ];
//        
//}

@end
