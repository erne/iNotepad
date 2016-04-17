//
//  NPInfoPanelController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 08-09-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

@class NPDocument;

/*!
 NSWindowController subclass to handle the note info panel.
 */
@interface NPInfoPanelController : NSWindowController

/*!
 Class method that creates if needed and returns the note info panel shared between the application documents.
 */
+ (NPInfoPanelController *)sharedInfoPanelController;

@property (weak) IBOutlet NSTextField *infoHeaderTextField;
@property (weak) IBOutlet NSLayoutConstraint *infoHeaderHeightConstraint;

/*!
 Hook to the info text view.
 */
@property (unsafe_unretained) IBOutlet NSTextView *noteStatistics;
@property (unsafe_unretained) IBOutlet NSTextView *noteInfo;

/*!
 The document currently being edited whose info will be displayed.
 */
@property NPDocument *currentDocument;

/*!
 Show or hide the info panel.
 */
- (void)toggleInfoPanel;

@end
