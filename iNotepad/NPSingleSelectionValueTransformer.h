//
//  NPSingleSelectionValueTransformer.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

/*!
 NSValueTransformer subclass to return a positive BOOL when the passed value is exactly equal to 1, used for single selection check in bindings.
 */
@interface NPSingleSelectionValueTransformer : NSValueTransformer

@end
