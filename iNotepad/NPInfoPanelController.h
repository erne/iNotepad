//
//  NPInfoPanelController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 08-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@class NPDocument;

@interface NPInfoPanelController : NSWindowController

+ (NPInfoPanelController *)sharedInfoPanelController;

@property (unsafe_unretained) IBOutlet NSTextView *noteInfo;

@property NPDocument *currentDocument;

- (void)toggleInfoPanel;

@end
