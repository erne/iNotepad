//
//  NPFlashingView.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 16-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

@class NPFlashingView;

/*!
 Protocol for a NPFlashingViewDelegate delegate.
 */
@protocol NPFlashingViewDelegate <NSObject>

@optional

/*!
 Optional method to inform the delegate that the flashing animation has ended.
 @param flashingView
 The NPFlashingView object whose animation has ended.
 @param contextData
 Some arbitrary data passed by the animation caller that may be used by the delegate.
 */
- (void)flashingViewAnimationDidEnd:(NPFlashingView *)flashingView context:(id)contextData;

@end

/*!
 NSImageView subclass used to draw a flashing image indicator.
 */
@interface NPFlashingView : NSImageView <NSAnimationDelegate>

/*!
 The delegate object conforming to the NPFlashingViewDelegate protocol.
 */
@property (weak) id<NPFlashingViewDelegate> delegate;

/*!
 The 0.0 to 1.0 alpha float value determining the maximum opacity of the flashing image.
 */
@property (readwrite) CGFloat opacity;

/*!
 Method to flash the image using the fade-in fade-out effect.
 @param context
 Some arbitrary data that will be passed to the delegate by the delegate methods, must conform to the NSCopying protocol.
 */
- (void)flashWithContext:(id<NSCopying>)context;

/*!
 Method to flash the image using the fade-in fade-out effect.
 @param completionHandler
 A completion handler block to be executed once the flashing animation has completed.
 */
- (void)flashWithCompletionHandler:(void(^)(void))completionHandler;

/*!
 Method to set the flipped state of the flashing image.
 */
- (void)setFlipped:(BOOL)flipped;

@end
