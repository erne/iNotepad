//
//  NPRecentsWindowOpenOtherBoolToStringValueTransformer.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 23-11-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPRecentsWindowOpenOtherBoolToStringValueTransformer.h"

@implementation NPRecentsWindowOpenOtherBoolToStringValueTransformer

- (id)transformedValue:(id)value
{
    
    if ([value integerValue] > 0) {
        return NSLocalizedString(@"Open Other…", @"Open Other");
    } else {
        return NSLocalizedString(@"Open…", @"Open");
    }
    
    
}

@end
