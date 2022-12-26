//
//  NPPasteboardNote.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 27/11/22.
//  Copyright © 2022 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NPNote.h"
#import "NPPasteboardNote.h"
#import "NPPasteboardNoteRow.h"

@implementation NPPasteboardNote

- (instancetype)initWithNote:(NPNote *_Nonnull)note andDelegate:(id<NPPasteboardNoteDelegate>_Nonnull)delegate;
{
    self = [super init];
    if (self) {
        self.noteIdUri = note.objectID.URIRepresentation;
        self.delegate = delegate;
        self.fileType = [delegate fileType];
    }
    return self;
}

- (nullable id)pasteboardPropertyListForType:(nonnull NSPasteboardType)type {
    if (type == kRowIndexesDataType) {
        return [NSKeyedArchiver archivedDataWithRootObject:self.noteIdUri requiringSecureCoding:YES error:nil];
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
