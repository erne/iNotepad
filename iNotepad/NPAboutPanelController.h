//
//  NPAboutPanelController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPWindowControllerDelegate.h"

@class NPFadingCap;

@interface NPAboutPanelController : NSWindowController

@property (weak) IBOutlet id<NPWindowControllerDelegate> delegate;

@property (weak) IBOutlet NSScrollView *textScrollView;
@property (weak) IBOutlet NPFadingCap *bottomCap;

@property (strong) NSAttributedString *textToScroll;

@end
