//
//  NPVersionCheckDateValueTransformer.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 19-05-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPVersionCheckDateValueTransformer.h"

@implementation NPVersionCheckDateValueTransformer

- (id)transformedValue:(id)value
{
	
	if (value) {
		
        // create a date formatter
		NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
		[dateFormatter setTimeStyle:NSDateFormatterShortStyle];
		[dateFormatter setDateStyle:NSDateFormatterLongStyle];
		
        return [NSString stringWithFormat:NSLocalizedStringFromTable(@"Last update check run on %@.", @"Registration", @"Last update status"), [dateFormatter stringFromDate:value]];

    }
	
	return NSLocalizedStringFromTable(@"Update check never run.", @"Registration", @"Update check never run");
	
}

@end
