//
//  NPMessageWindowController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 08-12-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NPWindowControllerDelegate.h"

@interface NPMessageWindowController : NSWindowController

- (id)initWithMessageURL:(NSURL *)URL;

@property (weak) IBOutlet id<NPWindowControllerDelegate> delegate;

@property (strong, nonatomic) NSURL *messageURL;

@end
