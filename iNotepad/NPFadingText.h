//
//  NPFadingText.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

@class NPFadingText;

/*!
 Protocol for a NPFadingTextDelegate delegate.
 */
@protocol NPFadingTextDelegate <NSObject>

@optional

/*!
 Optional method to ask the delegate if the fading animation can begin.
 @param fadingText
 The NPFadingText object asking if its animation should be started.
 @param contextData
 Some arbitrary data passed by the animation caller that may be used by the delegate.
 */
- (BOOL)fadingTextAnimationShouldStart:(NPFadingText *)fadingText context:(id)contextData;

/*!
 Optional method to inform the delegate that the fading animation has ended.
 @param fadingText
 The NPFadingText object whose animation has ended.
 @param contextData
 Some arbitrary data passed by the animation caller that may be used by the delegate.
 */
- (void)fadingTextAnimationDidEnd:(NPFadingText *)fadingText context:(id)contextData;

@end

/*!
 NSTextField subclass used to draw some text with a fade-in fade-out effect.
 */
@interface NPFadingText : NSTextField <NSAnimationDelegate>

/*!
 The delegate object conforming to the NPFadingTextDelegate protocol.
 */
@property (strong) IBOutlet id <NPFadingTextDelegate> fadingTextDelegate;

// public methods
/*!
 The method to display or hide the text using the fade-in or fade-out effect.
 @param context
 Some arbitrary data that will be passed to the delegate by the delegate methods, must conform to the NSCopying protocol.
 */
- (void)toggleWithContext:(id<NSCopying>)context;

@end
