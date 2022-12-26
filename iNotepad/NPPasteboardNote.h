//
//  NPPasteboardNote.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 27/11/22.
//  Copyright © 2022 Ernesto Giannotta. All rights reserved.
//

#ifndef NPPasteboardNote_h
#define NPPasteboardNote_h


#endif /* NPPasteboardNote_h */

@class NPNote;
@protocol NPPasteboardNoteDelegate;

NS_ASSUME_NONNULL_BEGIN

@interface NPPasteboardNote : NSFilePromiseProvider

@property (readwrite, copy) NSURL *noteIdUri;

- (instancetype)initWithNote:(NPNote *_Nonnull)note andDelegate:(id<NPPasteboardNoteDelegate>_Nonnull)delegate;

- (nullable id)pasteboardPropertyListForType:(nonnull NSPasteboardType)type;

- (nonnull NSArray<NSPasteboardType> *)writableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard;

@end

NS_ASSUME_NONNULL_END
