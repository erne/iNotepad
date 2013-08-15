//
//  NPTextView.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

// expand delegate protocol
@protocol NPTextViewDelegate <NSTextViewDelegate>

- (NSString *)currentNoteName;

@optional
- (BOOL)becomeFirstResponder:(NSResponder *)responder;
- (BOOL)resignFirstResponder:(NSResponder *)responder;

@end

@interface NPTextView : NSTextView

@property (weak) id<NPTextViewDelegate> delegate;

@end
