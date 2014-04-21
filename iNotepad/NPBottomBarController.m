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

#pragma mark - NPScopebarDelegate delegate

- (void)viewDidLoad
{
    
    // set the scopebar sliding direction toward bottom
    self.view.hideSlidingToBottom = YES;
    //    self.view.allowWindowDrag = YES; // seems broken
    
}

// constraints hooks should be synthesized by properties

@end
