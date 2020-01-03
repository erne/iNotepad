//
//  NPCategoriesTableRowView.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 28-07-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPSourceListRowView.h"

/*!
 NSTableRowView subclass to allow the hilight of rows.
 */
@interface NPCategoriesTableRowView : NPSourceListRowView

/*!
 Flag to signal if the row should be highlited.
 */
@property (readwrite, nonatomic) BOOL hilite;

///*!
// Flag to signal if the row should appear selected even if it's not. Disabled here.
// */
//@property (readwrite, nonatomic) BOOL ghostSelect;

@end
