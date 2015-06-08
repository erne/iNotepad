//
//  NPSetToArrayValueTransformer.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 10-08-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPSetToArrayValueTransformer.h"
#import "NPCategory+Additions.h"

@implementation NPSetToArrayValueTransformer

+ (Class)transformedValueClass
{
    
    return [NSMutableArray class];
    
}

+ (BOOL)allowsReverseTransformation
{
    
    return YES;
}

- (id)transformedValue:(id)value
{
    
//    if ([value isKindOfClass:[NSSet class]]) {
//        NSSet *set = value;
////        set = [set objectsPassingTest:^BOOL(id obj, BOOL *stop) {
////            return [obj isPlainCategory];
////        }];
//        
//        return [set allObjects];
//    
//    }
    
    return value; //[value allObjects];
    
}

//- (id)reverseTransformedValue:(id)value
//{
//    
//    NSMutableSet *set = [[NSMutableSet alloc] init];
//    
//    for (id object in value) {
//        
//        if ([object isKindOfClass:[NSManagedObject class]]) {
//            [set addObject:object];
//        }
//        
//    }
//    
//    return set;
//    
//}

@end
