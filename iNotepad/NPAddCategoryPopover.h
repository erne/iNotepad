//
//  NPAddCategoryPopover.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 10-08-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NPAddCategoryPopover : NSPopover

- (void)setLabelText:(NSString *)labelText;
- (void)setupWithDictionary:(NSDictionary *)dictionary;

@property (strong, nonatomic) NSDictionary *categoryDictionary;
@property BOOL canceled;

- (IBAction)cancelAction:(id)sender;
- (IBAction)okAction:(id)sender;

@end
