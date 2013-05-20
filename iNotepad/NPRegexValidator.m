//
//  NPRegexValidator.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPRegexValidator.h"

@implementation NPRegexValidator

//- (BOOL)control:(NSControl *)control isValidObject:(id)obj
//{
//    
////    NSString *stringValue = [obj stringValue];
//    if ([obj isEqualToString:@"*"]) {
//        return NO;
//    }
//    
//    return YES;
//    
//}

- (void)control:(NSControl *)control didFailToValidatePartialString:(NSString *)string errorDescription:(NSString *)error
{
    
    NSLog(@"%@", error);
    
    
    
}

@end
