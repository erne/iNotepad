//
//  NPNoteDataProvider.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

@class Note;

@protocol NPNoteDataProvider <NSObject>

@required
- (Note *)noteItem;
- (NSTextView *)noteText;
- (NSView *)printView;
- (BOOL)noteDirty;

@end
