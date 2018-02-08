//
//  ScopeBar.h
//  Mac Notepad
//
//  Created by Ernesto Giannotta on 3-11-10.
//  Copyright 2010 Arti Sonanti. All rights reserved.
//

@class NPScopeBar;

/*!
 Delegate protocol for the NPScopeBar class.
 */
@protocol NPScopebarDelegate <NSObject>

@optional

/*!
 Optional delegate method to be called at the end of animation.
 */
- (void)scopebarAnimationDidEnd:(NPScopeBar *)scopebar context:(id)contextData;

/*!
 Optional delegate method to be called once the scope bar has benn loaded to allow for further customization.
 */
- (void)viewDidLoad;

// Autolayout support
/*!
 Optional delegate method to simplify the acquisition of the constraints of the scope bar and will be used by the animation engine.
 */
- (NSLayoutConstraint *)scopeBarConstraint;

/*!
 Optional delegate method to simplify the acquisition of the constraints of the attached view and will be used by the animation engine.
 */
- (NSLayoutConstraint *)attachedViewConstraint;

@end

/*!
 NSView subclass to handle a gradient bar that can animate in and out of view.
 */
@interface NPScopeBar : NSView <NSAnimationDelegate>

/*!
 An object conforming to the NPScopebarDelegate protocol.
 */
@property (weak) IBOutlet id<NPScopebarDelegate> delegate;

/*!
 A view object that will shrink or expand along with the scope bar when it gets showed or hidden.
 */
@property (weak) IBOutlet NSView *attachedView;

/*!
 A flag signaling the hiding animation direction. If YES the scope bar will hide sliding toward the bottom of its container view, if NO it will hide sliding toward the top.
 */
@property (nonatomic, readwrite) BOOL IBInspectable hideSlidingToBottom;

/*!
 A flag signaling that the view will overlap the attached view. If YES the scope bar will adjust the scroll inset of the attached view.
 */
@property (nonatomic, readwrite) BOOL IBInspectable overlap NS_AVAILABLE(10_10, NA);

/*!
 If YES the user can drag the window clicking on the scope bar. Currently broken.
 */
@property (nonatomic, readwrite) BOOL IBInspectable allowWindowDrag;

/*!
 The starting color at the top of the scope bar gradient.
 */
@property (nonatomic, retain) IBInspectable NSColor *startingColor;

/*!
 The ending color at the bottom of the scope bar gradient.
 */
@property (nonatomic, retain) IBInspectable NSColor *endingColor;

/*!
 The angle of the gradient.
 */
@property (readwrite, nonatomic) IBInspectable NSInteger angle;

/*!
 The color for the borders of the scope bar.
 */
@property (nonatomic, retain) IBInspectable NSColor *borderColor;

/*!
 Returns YES if the scope bar is being currently animated.
 */
- (BOOL)isAnimating;

/*!
 Method to hide the scope bar animating it if requested.
 @param animate
 YES if we want to animate the process.
 @param context
 Some arbitrary data to be passed to the delegate once the animation is completed.
 */
- (void)hideAnimating:(BOOL)animate WithContext:(id)context;

/*!
 Method to hide the scope bar animating it if requested.
 @param animate
 YES if we want to animate the process.
 @param completionHandler
 A block to be executed once the animation is completed.
 */
- (void)hideAnimating:(BOOL)animate withCompletionHandler:(void(^)(void))completionHandler;

/*!
 Method to show the scope bar animating it if requested.
 @param animate
 YES if we want to animate the process.
 @param context
 Some arbitrary data to be passed to the delegate once the animation is completed.
 */
- (void)showAnimating:(BOOL)animate withContext:(id)context;

/*!
 Method to show the scope bar animating it if requested.
 @param animate
 YES if we want to animate the process.
 @param completionHandler
 A block to be executed once the animation is completed.
 */
- (void)showAnimating:(BOOL)animate withCompletionHandler:(void(^)(void))completionHandler;

/*!
 Method to show or hide the scope bar as appropriate.
 @param animate
 YES if we want to animate the process.
 @param context
 Some arbitrary data to be passed to the delegate once the animation is completed.
 */
- (void)toggleAnimating:(BOOL)animate withContext:(id)context;

/*!
 Method to show or hide the scope bar as appropriate.
 @param animate
 YES if we want to animate the process.
 @param completionHandler
 A block to be executed once the animation is completed.
 */
- (void)toggleAnimating:(BOOL)animate withCompletionHandler:(void(^)(void))completionHandler;

/*!
 This method will compute if the scope bar contains visible views that don't fit inside its current size or vice versa hidden views that could be displayed. The list of disposable items will be used to decide what can be removed from view.
 */
- (void)adjustView;

/*!
 Will add the passed object to the list of subviews that can be hidden when there's not enough space in the scope bar. The passed object should of course be a subview of the scope bar.
 */
- (void)addDisposableItem:(id)item;

/*!
 Will remove the passed object from the list of subviews that can be hidden when there's not enough space in the scope bar.
 */
- (void)removeDisposableItem:(id)item;

/*!
 Action method to show or hide the scope bar as appropriate. This implementation will animate the process.
 */
- (IBAction)toggle:(id)sender;

@end

NS_CLASS_AVAILABLE(10_10, NA)
/*!
 NSView subclass to handle a vibrant bar that can animate in and out of view.
 */
@interface NPVibrantScopeBar : NPScopeBar 

@property (readwrite, nonatomic) NSVisualEffectMaterial material;

- (void)cleanup;

@end

