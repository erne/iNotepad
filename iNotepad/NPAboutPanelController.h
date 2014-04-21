//
//  NPAboutPanelController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPWindowControllerDelegate.h"

@class NPFadingCap;

/*!
 NSWindowController subclass to handle the about screen.
 */
@interface NPAboutPanelController : NSWindowController

/*!
 An object conforming to the NPWindowControllerDelegate protocol.
 */
@property (weak) IBOutlet id<NPWindowControllerDelegate> delegate;

/*!
 Hook to the scroll view containing the text view that displays the about contents.
 */
@property (weak) IBOutlet NSScrollView *textScrollView;

/*!
 Hook to the bottom fading cap.
 */
@property (weak) IBOutlet NPFadingCap *bottomCap;

/*!
 The about contents.
 */
@property (strong) NSAttributedString *textToScroll;

@end
