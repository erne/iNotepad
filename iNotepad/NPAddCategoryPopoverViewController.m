//
//  NPAddCategoryPopoverViewController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 10-08-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPAddCategoryPopoverViewController.h"

@interface NPAddCategoryPopoverViewController ()

/*!
 The popover that will contain our view.
 */
@property (strong, nonatomic) NSPopover *popover;

@property (strong, nonatomic) NSDictionary *contextInfo;

//@property BOOL viewLoaded;

@end

@implementation NPAddCategoryPopoverViewController

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Initialization code here.
        self.canceled = YES;
    }
    return self;
}

- (NSString *)nibName
{
    
    return @"NPAddCategoryPopoverView";
    
}

- (void)loadView
{
    
    [super loadView];
    
//    self.viewLoaded = YES;
    
    NSString *labelText = [NSString stringWithFormat:NSLocalizedString(@"Create new “%@” category?", @"Create new category?"), self.categoryDictionary[@"categoryName"]];
    [self setLabelText:labelText];
    
}

#pragma mark - Public methods

- (BOOL)popoverVisible
{
    // our popover is visible while it exists
    return ([self.popover isShown]);
    
}

- (void)setLabelText:(NSString *)labelText
{
    
    self.messageTextField.stringValue = labelText;
    
}

- (void)showPopoverForCategoryDictionary:(NSDictionary *)dictionary
                                fromView:(NSView *)view
                                 inFrame:(NSRect)frame
                             contextInfo:(NSDictionary *)contextInfo;
{
    
    self.contextInfo = contextInfo;
    
    // cancel by default
    self.canceled = YES;
    
    self.categoryDictionary = dictionary;
    
    if (!self.popover) {
        // no popover, must create one
        self.popover = [[NSPopover alloc] init];
        self.popover.contentViewController = self;
        self.popover.delegate = self;
        self.popover.behavior = NSPopoverBehaviorSemitransient;
        
    }
    
    if (self.view) {
        NSString *labelText = [NSString stringWithFormat:NSLocalizedString(@"Create new “%@” category?", @"Create new category?"), self.categoryDictionary[@"categoryName"]];
        [self setLabelText:labelText];
    }
    
    // we're ready to spawn the popover
    [self.popover showRelativeToRect:frame ofView:view preferredEdge:NSMinYEdge];

    
}

- (IBAction)cancelAction:(id)sender {
    
    self.canceled = YES;
    
    [self.popover performClose:sender];
    
}

- (IBAction)okAction:(id)sender {
    
    self.canceled = NO;
    
    if ([self.delegate respondsToSelector:@selector(addCategoryPopoverViewController:addCategoryWithDictionary:contextInfo:)]) {
        [self.delegate addCategoryPopoverViewController:self
                              addCategoryWithDictionary:self.categoryDictionary
                                            contextInfo:self.contextInfo];
    }
    
    [self.popover performClose:sender];
    
}

#pragma mark - Popover delegate

- (void)popoverDidClose:(NSNotification *)notification
{
    
    // release our popover
    self.popover.contentViewController = nil;
    self.popover.delegate = nil;
    self.popover = nil;
    
    if ([self.delegate respondsToSelector:@selector(addCategoryPopoverViewControllerDidClose:contextInfo:)]) {
        [self.delegate addCategoryPopoverViewControllerDidClose:self contextInfo:self.contextInfo];
    }

}

@end
