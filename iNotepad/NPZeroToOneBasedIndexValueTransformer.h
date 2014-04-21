//
//  NPZeroToOneBasedIndexValueTransformer.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 18-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

/*!
 NSValueTransformer subclass to transform a 0 based index number to a 1 based index number, used in interface bindings to describe selected rows.
 */
@interface NPZeroToOneBasedIndexValueTransformer : NSValueTransformer

@end
