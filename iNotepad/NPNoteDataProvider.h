//
//  NPNoteDataProvider.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 11-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol NPNoteDataProvider <NSObject>

- (NSTextView *)noteText;
- (NSView *)printView;
- (BOOL)noteDirty;

@end
