//
//  NSAttributedString+Additions.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 14-04-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

/*!
 NSAttributedString class extension with some useful functions.
 */
@interface NSAttributedString (Additions)

/*!
 Class utility method to get an attributed string from RTF data that may or may not contain attachments.
 */
+ (NSAttributedString *)attributedStringWithRTFData:(NSData *)RTFData;

- (NSData *)RTFData;

@end
