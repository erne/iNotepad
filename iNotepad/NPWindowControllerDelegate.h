//
//  NPWindowControllerDelegate.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol NPWindowControllerDelegate <NSObject>

@required
- (void)controllerWillCloseWindow:(NSWindowController *)controller;

@end
