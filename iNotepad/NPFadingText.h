//
//  NPFadingText.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@class NPFadingText;

@protocol NPFadingTextDelegate <NSObject>

@optional

- (BOOL)fadingTextAnimationShouldStart:(NPFadingText *)fadingText context:(id)contextData;
- (void)fadingTextAnimationDidEnd:(NPFadingText *)fadingText context:(id)contextData;

@end

@interface NPFadingText : NSTextField <NSAnimationDelegate>

@property (strong) IBOutlet id <NPFadingTextDelegate> fadingTextDelegate;

// public methods
- (void)toggleWithContext:(id)context;

@end
