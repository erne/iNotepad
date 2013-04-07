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
