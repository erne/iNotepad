//
//  NPGlobalConstants.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-04-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPGlobalConstants.h"

#define NSNotFoundRange ((NSRange){.location = (NSUInteger)NSNotFound, .length = 0UL})

@implementation NPGlobalConstants

// Notes handling
NSString * const kEmptyNoteName = @"…";

// Toolbar
NSString * const kHistoryToolIdentifier = @"com.apimac.notepad.navigationtool";


+ (BOOL)regexValid:(NSString *)regexString error:(NSError *__autoreleasing*)error
{
    
    if (!regexString) {
        return NO;
    }
    
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:regexString
                                                                           options:0
                                                                             error:error];
    
    if (!regex) {
        return NO;
    }

    return YES;
    
}

+ (BOOL)indexValid:(NSInteger)index inArray:(NSArray *)array
{
	
	if (array) {
		return (index >= 0) && (index < [array count]);
	}
	
	return NO;
	
}

@end
