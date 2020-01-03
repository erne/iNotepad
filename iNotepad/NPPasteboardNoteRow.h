//
//  NPPasteboardNoteRow.h
//  iNotepad
//
//  Created by Erne on 30-12-19.
//  Copyright © 2019 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol NPPasteboardNoteRowDelegate <NSFilePromiseProviderDelegate>

@required
- (NSString *_Nonnull)fileType;

@end

@class NPNotesArrayController;

NS_ASSUME_NONNULL_BEGIN

@interface NPPasteboardNoteRow : NSFilePromiseProvider

@property (readwrite, copy) NSIndexSet *rowIndex;

- (instancetype)initWithRow:(NSIndexSet *_Nonnull)rowIndex andDelegate:(id<NPPasteboardNoteRowDelegate>_Nonnull)delegate;

@end

NS_ASSUME_NONNULL_END
