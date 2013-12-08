//
//  NPTableManagedObjectsArrayController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 23-06-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPManagedObjectsArrayController.h"
#import "NPTableView.h"

@class NPTableManagedObjectsArrayController;

@protocol NPTableManagedObjectsArrayControllerDelegate <NSObject>

@optional
// import handling
- (void)tableArrayController:(NPTableManagedObjectsArrayController *)controller
         importNotesAtURLs:(NSArray *)URLs
              intoCategories:(NSArray *)categories
           completionHandler:(void (^)(NSArray *importedNotes))completionHandler;

- (void)tableArrayController:(NPTableManagedObjectsArrayController *)controller
           importCategoriesAtURLs:(NSArray *)URLs
           completionHandler:(void (^)(NSArray *importedNotes))completionHandler;

// export handling
- (void)tableArrayController:(NPTableManagedObjectsArrayController *)controller
                 exportNotes:(NSArray *)notesToExport
                       toURL:(NSURL *)noteURL
          exportedFilesNames:(NSMutableArray *)exportedFilesNames;

// data handling
- (void)deleteNotes:(NSArray *)notes;

// interface handling
// this one required since changes to note text can trigger noteTitle observation that will abort any editing to update the list sort
- (BOOL)tableArrayControllerCanAbortEditing:(NPTableManagedObjectsArrayController *)controller;
- (void)tableArrayController:(NPTableManagedObjectsArrayController *)controller
           objectDataChanged:(id)object;
- (void)tableViewColumnDidMove:(NSNotification *)notification;
- (void)tableViewColumnDidResize:(NSNotification *)notification;


@end

@interface NPTableManagedObjectsArrayController : NPManagedObjectsArrayController <NSTableViewDataSource, NSTableViewDelegate, NPTableViewDelegate, NSTextFieldDelegate>
{
    
    BOOL _awaken;

}

@property (weak, nonatomic) IBOutlet id<NPTableManagedObjectsArrayControllerDelegate> delegate;

@property (weak, nonatomic) IBOutlet NPTableView* tableView;
- (NSScrollView *)tableScrollView;

- (void)toggleVisibilityColumnWithIdentifier:(NSString *)identifer;
- (BOOL)isVisibleColumnWithIdentifier:(NSString *)identifer;
- (void)setVisibleColumn:(BOOL)value withIdentifier:(NSString *)identifer;

- (NSInteger)clickedRow;

- (BOOL)isTableEditing;
- (BOOL)endEditing;

- (void)selectRow:(NSInteger)row;
- (void)editRow:(NSInteger)row;

- (BOOL)selectObjects:(NSArray *)objects scrollingToSelection:(BOOL)scrollToSelection;
- (BOOL)containsObjects:(NSArray *)objects;

- (IBAction)deleteSelection:(id)sender;
- (IBAction)deleteClicked:(id)sender;

@end
