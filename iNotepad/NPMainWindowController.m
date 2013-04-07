//
//  NPMainWindowController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-03-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPMainWindowController.h"

//@interface NSCoder (PlistExplorer)
//
//- (id)_blobForCurrentObject; // returns the current blob object
//                             //- (void)setClass:(Class)arg1 forClassName:(NSString*)name;
//                             //- (void)reset;
//
//@end

@interface NPMainWindowController ()

@end

@implementation NPMainWindowController

- (id)init
{
    
    self = [super initWithWindowNibName:@"NPDocument"];
    
    if (self) {
        // Closing the main window will close also the document
		[self setShouldCloseDocument:YES];
    }
    
    return self;
    
}

//- (id)initWithWindow:(NSWindow *)window
//{
//	
//	NSLog(@"initWithWindow is not appropriate init method for Main Window Controller");
//
//	return nil;
//	
//}

- (id)initWithWindowNibName:(NSString *)windowNibName
{
    
    NSLog(@"initWithWindowNibName is not appropriate init method for Main Window Controller");

    return nil;
    
}

- (id)initWithWindowNibPath:(NSString *)windowNibPath owner:(id)owner
{
    
    NSLog(@"initWithWindowNibPath is not appropriate init method for Main Window Controller");
    
    return nil;
    
}

- (void)windowDidLoad
{
    [super windowDidLoad];
    
    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
}

//- (void)encodeRestorableStateWithCoder:(NSCoder *)coder
//{
//
//    NSSplitView *splitView = [[[self.window contentView] subviews] objectAtIndex:0];
//    
//    NSAssert([splitView isKindOfClass:[NSSplitView class]], @"Not the expected NSSplitview object");
//   
//    NSArray *splitViewPanes = splitView.subviews;
//    NSInteger count = splitViewPanes.count;
//    
//    NSMutableArray *splitPaneWidths = [NSMutableArray arrayWithCapacity:count];
//    for (NSView *pane in splitViewPanes) {
//        [splitPaneWidths addObject:@(pane.bounds.size.width)];
//    }
//    
//    NSLog(@"Window panes: %@", splitPaneWidths);
//    
//    [coder encodeObject:splitPaneWidths forKey:@"splitPaneWidths"];
//    
//}
//
//- (void)restoreStateWithCoder:(NSCoder *)coder
//{
//  
//    NSArray *splitPaneWidths = [coder decodeObjectForKey:@"splitPaneWidths"];
//    NSInteger count = splitPaneWidths.count - 1;
//
//    NSSplitView *splitView = [[[self.window contentView] subviews] objectAtIndex:0];
//    
//    NSAssert([splitView isKindOfClass:[NSSplitView class]], @"Not the expected NSSplitview object");
//    
//    float width = 0.0;
//    for (NSInteger i = 0; i < count; i++) {
//        
//        NSNumber *widthNumber = splitPaneWidths[i];
//        width = width + widthNumber.floatValue;
//        [splitView setPosition:width ofDividerAtIndex:i];
//        
//    }
//
//}

@end
