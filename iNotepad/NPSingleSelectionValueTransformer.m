//
//  NPSingleSelectionValueTransformer.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPSingleSelectionValueTransformer.h"

@implementation NPSingleSelectionValueTransformer

- (id)transformedValue:(id)value
{
	
	return [NSNumber numberWithBool:[value intValue] == 1];
	
}

@end
