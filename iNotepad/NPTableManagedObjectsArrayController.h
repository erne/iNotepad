//
//  NPTableManagedObjectsArrayController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 23-06-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPManagedObjectsArrayController.h"
#import "NPTableView.h"

//@protocol NPTableManagedObjectsArrayControllerDelegate <NSObject>
//
//@optional
//- (void)deleteSelection;
//- (void)doubleClickAtRow:(NSInteger)row column:(NSInteger)column;
//
//@end


@interface NPTableManagedObjectsArrayController : NPManagedObjectsArrayController <NSTableViewDataSource, NSTableViewDelegate, NPTableViewDelegate, NSTextFieldDelegate>

@property (weak, nonatomic) IBOutlet NPTableView* tableView;

- (BOOL)selectObjects:(NSArray *)objects scrollingToSelection:(BOOL)scrollToSelection;

- (IBAction)deleteSelection:(id)sender;

@end
