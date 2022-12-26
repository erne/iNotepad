//
//  NPColorValueTransformer.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 11/12/22.
//  Copyright © 2022 Ernesto Giannotta. All rights reserved.
//

#import "NPColorValueTransformer.h"

@implementation NPColorValueTransformer

+ (BOOL)allowsReverseTransformation
{
    return YES;
}

+ (Class)transformedValueClass
{
    return NSColor.class;
}

+ (NSArray<Class> *)allowedTopLevelClasses
{
    return @[NSColor.class];
}

- (id)transformedValue:(id)value
{
    if ([value isKindOfClass:NSData.class]) {
        return [super transformedValue:value];
    }
    return nil;
}

- (id)reverseTransformedValue:(id)value
{
    if ([value isKindOfClass:NSColor.class]) {
        return [super reverseTransformedValue:value];
    }
    return nil;
}

@end
