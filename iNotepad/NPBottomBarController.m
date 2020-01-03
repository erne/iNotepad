//
//  NPBottomBarController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 18-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPBottomBarController.h"

@implementation NPBottomBarController

// override view prop
@dynamic view;

// constraints hooks should be synthesized by properties

#pragma mark - NPScopebarDelegate delegate

- (void)viewDidLoad
{

//    self.view.overlap = YES;
    
//    self.view.material = NSVisualEffectMaterialLight;
    
    // set the scopebar sliding direction toward bottom
    self.view.hideSlidingToBottom = YES;
    //    self.view.allowWindowDrag = YES; // seems broken
    
    // full white background
    if (@available(macOS 10.13, *)) {
        self.view.startingColor = [NSColor colorNamed:@"BottomBarBackgroundColor"];
    } else {
        // Fallback on earlier versions
        self.view.startingColor = [NSColor colorWithCalibratedWhite:1.0 alpha:1.0];
    }
    self.view.endingColor = nil; //[NSColor colorWithCalibratedWhite:1.0 alpha:1.0];
    
    // match the divider color with the bottom bar border color
    self.verticalDivider.borderColor = self.view.borderColor;
    
}

- (void)toggleNavigationBarAnimating:(BOOL)animate
{
    
    if (self.navigationBar.isHidden) {
        
        [self showNavigationBarAnimating:animate];
        
    } else {
        
        [self hideNavigationBarAnimating:animate];
        
    }
    
}

- (void)showNavigationBarAnimating:(BOOL)animate
{
    
    if (self.navigationBar) {
        
        if (!self.navigationBar.isHidden) {
            // already shown, just return
            return;
        }
        
        if (self.navigationBarConstraint) {
            // this implementation depends on the correct constraint outlet being set
            
            // assume the view is anchored to the superview margin
            CGFloat offset = 0.0;

            // make the bar visible now
            [self.navigationBar setHidden:NO];
            
            if (animate ) {
                [self.navigationBarConstraint.animator setConstant:offset];
            } else {
                [self.navigationBarConstraint setConstant:offset];
            }
            
        }
        
    }
    
}

- (void)hideNavigationBarAnimating:(BOOL)animate
{
    
    if (self.navigationBar) {
        
        if (self.navigationBar.isHidden) {
            // already hidden, just return
            return;
        }
        
        if (self.navigationBarConstraint) {
            // this implementation depends on the correct constraint outlet being set
           
            // assume the view is anchored to the superview margin
            CGFloat offset = - NSWidth(self.navigationBar.bounds);;
            
            if (animate ) {
                // animation required, perform it on group block
                [NSAnimationContext runAnimationGroup:^(NSAnimationContext *context) {
                    
                    [self.navigationBarConstraint.animator setConstant:offset];
                    
                } completionHandler:^{
                    
                    // time to hide the navigation bar
                    [self.navigationBar setHidden:YES];
                    
                }];

            } else {
                
                [self.navigationBarConstraint setConstant:offset];
                
                [self.navigationBar setHidden:YES];
                
            }
            
        }
        
    }


}

// convenience methods
- (BOOL)isBarVisible
{

    return ![self.view isHidden];
    
}

- (void)showBarAnimating:(BOOL)animate
{

    [self.view showAnimating:animate withContext:NULL];
    
}

- (void)hideBarAnimating:(BOOL)animate
{
    
    [self.view hideAnimating:animate WithContext:NULL];
    
}

- (void)toggleBarAnimating:(BOOL)animate
{
    
    [self.view toggleAnimating:animate withContext:NULL];
    
}

@end
