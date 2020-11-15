//
//  NPPasteboardCategoryRow.h
//  iNotepad
//
//  Created by Erne on 02-01-20.
//  Copyright © 2020 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NPPasteboardNoteRow.h"

@protocol NPPasteboardCategoryRowDelegate <NPPasteboardNoteRowDelegate>

@required
- (NSString *_Nullable)stringForRow:(NSUInteger)row;

@end

NS_ASSUME_NONNULL_BEGIN

@interface NPPasteboardCategoryRow : NPPasteboardNoteRow

@property (readwrite, copy) NSString *categoryName;

- (instancetype)initWithRow:(NSIndexSet *_Nonnull)rowIndex andDelegate:(id<NPPasteboardCategoryRowDelegate>_Nonnull)delegate;

@end

NS_ASSUME_NONNULL_END
