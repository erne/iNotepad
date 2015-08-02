//
//  NPAddEllipsisValueTransformer.m
//  iNotepad
//
//  Created by Erne on 28-07-15.
//  Copyright (c) 2015 Ernesto Giannotta. All rights reserved.
//

#import "NPAddEllipsisValueTransformer.h"

@implementation NPAddEllipsisValueTransformer

- (id)transformedValue:(id)value
{
    
    return (value ? [NSString stringWithFormat:@"%@…", value] : value);
    
}

@end
