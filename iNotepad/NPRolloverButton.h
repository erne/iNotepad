//
//  NPRolloverButton.h
//  iNotepad
//
//  Created by Erne on 06-08-15.
//  Copyright (c) 2015 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@protocol NPRolloverButtonDelegate <NSObject>

- (void)mouseEnteredInButton:(NSButton *)button;
- (void)mouseExitedFromButton:(NSButton *)button;

@end

@interface NPRolloverButton : NSButton

@property (weak) IBOutlet id<NPRolloverButtonDelegate> delegate;

@end
