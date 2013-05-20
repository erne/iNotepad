//
//  NPSearchStringFormatter.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPSearchStringFormatter.h"
#import "NPGlobalConstants.h"

@implementation NPSearchStringFormatter

- (BOOL)getObjectValue:(out __autoreleasing id *)obj forString:(NSString *)string errorDescription:(out NSString *__autoreleasing *)error
{
    
    *obj = string;
    
    return YES;
    
}

- (NSString *)stringForObjectValue:(id)obj
{
    
    return obj;
    
}

- (BOOL)isPartialStringValid:(NSString *__autoreleasing *)partialStringPtr proposedSelectedRange:(NSRangePointer)proposedSelRangePtr originalString:(NSString *)origString originalSelectedRange:(NSRange)origSelRange errorDescription:(NSString *__autoreleasing *)error
{
    
    if (self.regexSearch) {
        
        NSError *regexError = nil;
        if (![NPGlobalConstants regexValid:*partialStringPtr error:&regexError]) {
            
            *partialStringPtr = [NSString stringWithString:origString];
            *error = regexError.localizedDescription;
            NSRange newRange = NSMakeRange(origString.length, 0);
            proposedSelRangePtr = &newRange;
            return NO;
            
        }
        
    }
    
    return YES;
    
}

@end
