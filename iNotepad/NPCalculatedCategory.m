//
//  NPCalculatedCategory.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPCalculatedCategory.h"


@implementation NPCalculatedCategory

@dynamic categoryID;

- (NSString *)categoryName
{
    
    [self willAccessValueForKey:@"categoryName"];
    NSString *tmpValue;
    if ([self.categoryID isEqualToString:kAllNotesCategoryIdentifier]) {
        tmpValue = NSLocalizedString(@"All Notes", @"All Notes");
    } else if ([self.categoryID isEqualToString:kRecentNotesCategoryIdentifier]) {
        tmpValue = NSLocalizedString(@"Recent Notes", @"Recent Notes");
    } else if ([self.categoryID isEqualToString:kNoCategoryIdentifier]) {
        tmpValue = NSLocalizedString(@"No Category", @"No Category");
    } else {
        tmpValue = [self primitiveValueForKey:@"categoryName"];
    }
    [self didAccessValueForKey:@"categoryName"];
    
    return tmpValue;

}

@end
