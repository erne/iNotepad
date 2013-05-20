//
//  Note.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 13-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "Note.h"
#import "Category.h"


@implementation Note

@dynamic lastImportFlag;
@dynamic noteCreated;
@dynamic noteModified;
@dynamic noteName;
@dynamic noteStyles;
@dynamic noteText;
@dynamic noteTitle;
@dynamic omitFlag;
@dynamic selFlag;
@dynamic trashFlag;
@dynamic categories;
// erne additions - transient propery
@synthesize selectedRange;

@end
