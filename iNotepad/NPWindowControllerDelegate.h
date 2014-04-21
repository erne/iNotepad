//
//  NPWindowControllerDelegate.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

/*!
 Delegate protocol for the NSWindowController class.
 */
@protocol NPWindowControllerDelegate <NSObject>

@required
/*!
 Inform the delegate that the controller's window is about to close.
 */
- (void)controllerWillCloseWindow:(NSWindowController *)controller;

@end
