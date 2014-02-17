//
//  ScopeBar.h
//  Mac Notepad
//
//  Created by Ernesto Giannotta on 3-11-10.
//  Copyright 2010 Arti Sonanti. All rights reserved.
//

@class NPScopeBar;

@protocol NPScopebarDelegate <NSObject>

@optional

- (void)scopebarAnimationDidEnd:(NPScopeBar *)scopebar context:(id)contextData;
- (void)viewDidLoad;

// Autolayout support
- (NSLayoutConstraint *)scopeBarConstraint;
- (NSLayoutConstraint *)attachedViewConstraint;

@end

@interface NPScopeBar : NSView <NSAnimationDelegate> 

@property (weak) IBOutlet id<NPScopebarDelegate> delegate;
@property (weak) IBOutlet NSView *attachedView;

@property BOOL hideSlidingToBottom;
@property BOOL allowWindowDrag;
@property (nonatomic, retain) NSColor *startingColor;
@property (nonatomic, retain) NSColor *endingColor;
@property (nonatomic, retain) NSColor *borderColor;
@property (assign) int angle;

- (void)hideAnimating:(BOOL)animate;
- (void)showAnimating:(BOOL)animate;

- (BOOL)isAnimating;

- (IBAction)toggle:(id)sender;
- (void)toggleWithContext:(id)context;
- (void)toggleWithCompletionHandler:(AnimationCompletionBlock)completionHandler;
- (void)adjustView;

- (void)addDisposableItem:(id)item;
- (void)removeDisposableItem:(id)item;

@end
