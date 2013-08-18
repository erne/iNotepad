//
//  NPNotesListBottomValueTransformer.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 18-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPNotesListBottomValueTransformer.h"

@implementation NPNotesListBottomValueTransformer

- (id)transformedValue:(id)value
{
	
	NSString *stringValue = nil;
	
	if ([value integerValue] == 0) {
		stringValue = NSLocalizedString(@"no notes", @"No Notes String");
	} else if ([value integerValue] == 1) {
		stringValue = [NSString stringWithFormat:NSLocalizedString(@"%@ note", @"Note String"), value];
	} else if ([value integerValue] > 1) {
		stringValue = [NSString stringWithFormat:NSLocalizedString(@"%@ notes", @"Notes String"), value];
	}
	
	return stringValue;
	
}

@end
