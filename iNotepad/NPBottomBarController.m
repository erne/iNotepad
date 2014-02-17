//
//  NPBottomBarController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 18-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPBottomBarController.h"

@interface NPBottomBarController ()

@end

@implementation NPBottomBarController

// override view prop
@dynamic view;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

#pragma mark - NPScopebarDelegate delegate


- (void)viewDidLoad
{
    
    self.view.hideSlidingToBottom = YES;
//    self.view.allowWindowDrag = YES;
    
}

// constraints hooks should be synthesized by properties

@end
