//
//  NPPasteboardCategoryRow.m
//  iNotepad
//
//  Created by Erne on 02-01-20.
//  Copyright © 2020 Ernesto Giannotta. All rights reserved.
//

#import "NPPasteboardCategoryRow.h"

@implementation NPPasteboardCategoryRow

- (instancetype)initWithRow:(NSIndexSet *_Nonnull)rowIndex andDelegate:(id<NPPasteboardCategoryRowDelegate>_Nonnull)delegate;
{
    return [super initWithRow:rowIndex
                  andDelegate:delegate];
}

- (nullable id)pasteboardPropertyListForType:(nonnull NSPasteboardType)type {
    if (type == kRowIndexesDataType) {
        NSError __autoreleasing *error = nil;
        NSData *data = [NSKeyedArchiver archivedDataWithRootObject:self.rowIndex
                                             requiringSecureCoding:YES
                                                             error:&error];
        
        if (error) {
            NSLog(@"failed to archive selected category: %@", error);
            return nil;
        } else {
            return data;
        }
    } else if (type == NSPasteboardTypeString) {
        return [(id<NPPasteboardCategoryRowDelegate>)self.delegate stringForRow: self.rowIndex.firstIndex];
    } else {
        return [super pasteboardPropertyListForType:type];
    }
}

- (nonnull NSArray<NSPasteboardType> *)writableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard {
    NSMutableArray<NSPasteboardType> *types = [NSMutableArray<NSPasteboardType> arrayWithArray:[super writableTypesForPasteboard:pasteboard]];
    [types addObject:kRowIndexesDataType];
    [types addObject:NSPasteboardTypeString];
    return types;
}

@end
