//
//  NPPredicateTransformer.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 15-11-20.
//  Copyright © 2020 Ernesto Giannotta. All rights reserved.
//

#import "NPPredicateTransformer.h"

@implementation NPPredicateTransformer
- (id)transformedValue:(id)value
{
    NSError __autoreleasing *error = nil;
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:value
                                         requiringSecureCoding:YES
                                                         error:&error];
    if (error) {
        NSLog(@"failed trasforming data: %@", error);
        return nil;
    }

    return data;
}

- (id)reverseTransformedValue:(id)value
{
//    if (@available(macOS 10.13, *)) {
//        return [NSKeyedUnarchiver unarchivedObjectOfClass:NSPredicate.class fromData:value error:nil];
//    } else {
        // Fallback on earlier versions
    return [NSKeyedUnarchiver unarchivedObjectOfClass:NSPredicate.class fromData:value error:nil];
//        [NSKeyedUnarchiver unarchiveObjectWithData:value];
//    }
}

@end
