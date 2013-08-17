//
//  NPFlashingView.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 16-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@class NPFlashingView;

@protocol NPFlashingViewDelegate <NSObject>

@optional

- (void)flashingViewAnimationDidEnd:(NPFlashingView *)flashingView context:(id)contextData;

@end

@interface NPFlashingView : NSImageView <NSAnimationDelegate>

@property (weak) id<NPFlashingViewDelegate> delegate;
@property (readwrite) CGFloat opacity;

- (void)flashWithContext:(id)context;
- (void)flashWithCompletionHandler:(AnimationCompletionBlock)completionHandler;
- (void)setFlipped:(BOOL)flipped;

@end
