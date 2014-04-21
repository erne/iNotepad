//
//  NPMessageWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 08-12-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPWindowControllerDelegate.h"

/*!
 NSWindowController subclass to display messages in a popover.
 */
@interface NPMessageWindowController : NSWindowController

/*!
 Designated init method.
 */
- (id)initWithMessageURL:(NSURL *)URL;

/*!
 An object conforming to the NPWindowControllerDelegate protocol.
 */
@property (weak) IBOutlet id<NPWindowControllerDelegate> delegate;

/*!
 The URL referencing the file whose text content will be on display.
 */
@property (strong, nonatomic) NSURL *messageURL;

@end
