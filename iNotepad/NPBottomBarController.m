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
    
    // set the scopebar sliding direction toward bottom
    self.view.hideSlidingToBottom = YES;
    //    self.view.allowWindowDrag = YES; // seems broken
    
    self.view.startingColor = [NSColor colorWithCalibratedWhite:1.0 alpha:1.0];
    self.view.endingColor = [NSColor colorWithCalibratedWhite:1.0 alpha:1.0];
    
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
            return;
        }
        
        if (self.navigationBarConstraint) {
            
            CGFloat offset = 0.0;
            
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
            return;
        }
        
        if (self.navigationBarConstraint) {
            
            CGFloat offset = - NSWidth(self.navigationBar.bounds);;
            
            if (animate ) {
                [self.navigationBarConstraint.animator setConstant:offset];
            } else {
                [self.navigationBarConstraint setConstant:offset];
            }
            
            [self.navigationBar setHidden:YES];
            
        }
        
    }
    
}

@end
