//
//  NSAttributedString+Additions.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 14-04-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NSAttributedString+Additions.h"

@implementation NSAttributedString (Additions)

// Class utility method to get raw attributed string
+ (NSAttributedString *)attributedStringWithRTFData:(NSData *)RTFData
{
    
	// init var
	NSAttributedString *attributedString = nil;
    
	if (RTFData) {
		
		// try to get the RTFD data
		attributedString = [[NSAttributedString alloc]
                            initWithRTFD:RTFData
                            documentAttributes:NULL];
		
		if (!attributedString) {
			// try to get the plain RTF data
			attributedString = [[NSAttributedString alloc]
                                initWithRTF:RTFData
                                documentAttributes:NULL];
		}
        
    }
    
    return attributedString;
    
}

- (NSData *)RTFData
{
    
    // init the styled RTF data
    NSData *RTFData = nil;
    
    if ([self containsAttachments]) {
        // get the styled RTFD data with image
        RTFData = [self RTFDFromRange:NSMakeRange(0, [self length])
                   documentAttributes:@{NSDocumentTypeDocumentAttribute: NSRTFDTextDocumentType}];
    } else {
        // get the styled RTF data
        RTFData = [self RTFFromRange:NSMakeRange(0, [self length])
                  documentAttributes:@{NSDocumentTypeDocumentAttribute: NSRTFTextDocumentType}];
    }
    
    return RTFData;
    
}

@end
