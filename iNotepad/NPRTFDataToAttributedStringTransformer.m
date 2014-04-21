//
//  NPRTFDataToAttributedStringTransformer.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPRTFDataToAttributedStringTransformer.h"
#import "NSAttributedString+Additions.h"

@implementation NPRTFDataToAttributedStringTransformer

- (id)transformedValue:(id)value
{
    
    return [NSAttributedString attributedStringWithRTFData:value];
    
//    // init var
//    NSAttributedString *attributedString = nil;
//    
//    if (value) {
//        attributedString = [[NSAttributedString alloc]
//                             initWithRTFD:value
//                             documentAttributes:NULL];
//        
//        if (!attributedString) {
//            // try to get the plain RTF data
//            attributedString = [[NSAttributedString alloc]
//                                 initWithRTF:value
//                                 documentAttributes:NULL];
//        }
//        
//    }
//
//    return attributedString;
    
}

@end
