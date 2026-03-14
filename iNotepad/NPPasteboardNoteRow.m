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
        NSError __autoreleasing *error = nil;
        NSData *data = [NSKeyedArchiver archivedDataWithRootObject:self.rowIndex
                                             requiringSecureCoding:YES
                                                             error:&error];
        
        if (error) {
            NSLog(@"failed to archive selected note: %@", error);
            return nil;
        } else {
            return data;
        }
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
