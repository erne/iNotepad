//
//  NPAddCategoryPopover.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 10-08-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPAddCategoryPopover.h"
#import "NPAddCategoryPopoverViewController.h"

@implementation NPAddCategoryPopover

- (void)setLabelText:(NSString *)labelText
{
    
    NPAddCategoryPopoverViewController *controller = (NPAddCategoryPopoverViewController *)self.contentViewController;
    controller.messageTextField.stringValue = labelText;
    
}

- (void)setupWithDictionary:(NSDictionary *)dictionary
{
    
    // cancel by default
    self.canceled = YES;
    
    self.categoryDictionary = dictionary;
    
    NSString *labelText = [NSString stringWithFormat:@"Add new “%@” category?", self.categoryDictionary[@"categoryName"]];
    [self setLabelText:labelText];
    
}

- (IBAction)cancelAction:(id)sender {
    
    self.canceled = YES;
    
    [self performClose:sender];
    
}

- (IBAction)okAction:(id)sender {
    
    self.canceled = NO;
    
    [self performClose:sender];
    
}

@end
