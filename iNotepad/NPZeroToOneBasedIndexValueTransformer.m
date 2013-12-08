//
//  NPZeroToOneBasedIndexValueTransformer.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 18-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPZeroToOneBasedIndexValueTransformer.h"

@implementation NPZeroToOneBasedIndexValueTransformer

- (id)transformedValue:(id)value
{
	
	if ([value integerValue] == NSNotFound) {
		return [NSNumber numberWithInt:0];
	}
	
	return [NSNumber numberWithInt:[value intValue] + 1];
	
}

@end
