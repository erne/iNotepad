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

@protocol NPNoteDataProvider <NSObject>

@required
- (NPNote *)noteItem;
- (NSArray *)selectedNotes;
- (NPTextView *)noteTextView;
- (NSView *)printView;
- (BOOL)noteDirty;

@end
