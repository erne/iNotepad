//
//  NPPasteboardNoteRow.m
//  iNotepad
//
//  Created by Erne on 30-12-19.
//  Copyright © 2019 Ernesto Giannotta. All rights reserved.
//

#import "NPPasteboardNoteRow.h"
#import "NPNotesArrayController.h"

@implementation NPPasteboardNoteRow

- (instancetype)initWithRow:(NSIndexSet *_Nonnull)rowIndex andDelegate:(id<NPPasteboardNoteDelegate>_Nonnull)delegate;
{
    self = [super init];
    if (self) {
        self.rowIndex = rowIndex;
        self.delegate = delegate;
        self.fileType = [delegate fileType];
    }
    return self;
}

- (nullable id)pasteboardPropertyListForType:(nonnull NSPasteboardType)type {
    if (type == kRowIndexesDataType) {
        return [NSKeyedArchiver archivedDataWithRootObject:self.rowIndex requiringSecureCoding:YES error:nil];
//        [NSKeyedArchiver archivedDataWithRootObject:self.rowIndex];
    } else {
        return [super pasteboardPropertyListForType:type];
    }
}

- (nonnull NSArray<NSPasteboardType> *)writableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard {
    NSMutableArray<NSPasteboardType> *types = [NSMutableArray<NSPasteboardType> arrayWithArray:[super writableTypesForPasteboard:pasteboard]];
    [types addObject:kRowIndexesDataType];
    return types;
}

@end
