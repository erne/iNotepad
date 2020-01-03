//
//  NPNoteDataProvider.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

@class NPNote;
@class NPTextView;

/*!
 @protocol NPNoteDataProvider
 
 A protocol providing Note objects data.
 */
@protocol NPNoteDataProvider <NSObject>

@required
/*!
 Returns the Note object currently in use by the provider. Required by the NPNoteDataProvider protocol.
 */
- (NPNote *)noteItem;

/*!
 Returns the Note object currently in use by the provider. Required by the NPNoteDataProvider protocol.
 */
- (NPNote *)noteAtIndex:(NSInteger)index;

/*!
 Returns an array of the Note objects currently in use by the provider. Required by the NPNoteDataProvider protocol.
 */
- (NSArray *)selectedNotes;

/*!
 Returns the Note text view used by the provider to display the Note object contents. Required by the NPNoteDataProvider protocol.
 */
- (NPTextView *)noteTextView;

/*!
 Returns a view suitable for printing the Note object contents. Required by the NPNoteDataProvider protocol.
 */
- (NSView *)printView;

/*!
 Returns the dirty status of the Note object currently in use by the provider. Required by the NPNoteDataProvider protocol.
 */
- (BOOL)noteDirty;

@end
