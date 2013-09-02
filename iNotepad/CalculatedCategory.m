//
//  CalculatedCategory.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "CalculatedCategory.h"


@implementation CalculatedCategory

@dynamic categoryID;

- (NSString *)categoryName
{
    
    [self willAccessValueForKey:@"categoryName"];
    NSString *tmpValue;
    if ([self.categoryID isEqualToString:kAllNotesCategoryIdentifier]) {
        tmpValue = NSLocalizedString(@"All Notes", @"All Notes");
    } else if ([self.categoryID isEqualToString:kRecentNotesCategoryIdentifier]) {
        tmpValue = NSLocalizedString(@"Recent Notes", @"Recent Notes");
    } else {
        tmpValue = [self primitiveValueForKey:@"categoryName"];
    }
    [self didAccessValueForKey:@"categoryName"];
    
    return tmpValue;

}

@end
