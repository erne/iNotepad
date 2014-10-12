//
//  NPNotesListHeaderValueTransformer.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 13-08-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPNotesListHeaderValueTransformer.h"

@implementation NPNotesListHeaderValueTransformer

- (id)transformedValue:(id)value
{
	
	NSString *stringValue = nil;
	
//	if ([value integerValue] == 0) {
//		stringValue = NSLocalizedString(@"no notes", @"No Notes String");
//	} else if ([value integerValue] == 1) {
//		stringValue = [NSString stringWithFormat:NSLocalizedString(@"%@ note", @"Note String"), value];
//	} else if ([value integerValue] > 1) {
//		stringValue = [NSString stringWithFormat:NSLocalizedString(@"notes (%@)", @"Header Notes String"), value];
//	}
	
    stringValue = [NSString stringWithFormat:NSLocalizedString(@"Notes (%@)", @"Header Notes String"), value];

	return stringValue;
	
}

@end
