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

/*!
 Protocol for a NPTableManagedObjectsArrayController delegate
 */
@protocol NPTableManagedObjectsArrayControllerDelegate <NSObject>

@optional
// edit handling
/*!
 Optional method to query the delegate if passed objects can be edited
 
 @param controller
 A reference to the controller asking for the permission to handle an edit operation.
 
 @param objects
 The objects about to be edited
 
 @result
 A bool indicating if the operation is allowed
 
 */
- (BOOL)tableArrayController:(NPTableManagedObjectsArrayController *)controller
            canEditObject:(id)object;

// delete handling
/*!
 Optional method to query the delegate if passed objects can be deleted
 
 @param controller
 A reference to the controller asking for the permission to handle a drop operation.
 
 @param objects
 An array of objects about to be deleted
 
 @result 
 A bool indicating if the operation is allowed
 
 */
- (BOOL)tableArrayController:(NPTableManagedObjectsArrayController *)controller
            canDeleteObjects:(NSArray *)objects;

// drop handling
/*!
 Optional method to query the delegate if drop can be performed
 
 @param controller
 A reference to the controller asking for the permission to handle a drop operation.
 
 @param row
 The row where the drop occurred

 @param info
 A dictionary with useful info about the drop operation

 @result
 A bool indicating if the operation is allowed

 */
- (BOOL)tableArrayController:(NPTableManagedObjectsArrayController *)controller
          canHandleDropOnRow:(NSInteger)row
                 contextInfo:(NSDictionary *)info;

// import handling
/*!
 Optional method called to import text files into Note objects.
 
 @param controller
 A reference to the controller asking for the import.
 
 @param URLs
 An array of NSURL objects representing text files on disk.
 
 @param categories
 An array of Category objects to be assigned to the imported notes.
 
 @param completionHandler
 A block to be executed once the import has been completed.
*/
- (void)tableArrayController:(NPTableManagedObjectsArrayController *)controller
         importNotesAtURLs:(NSArray *)URLs
              intoCategories:(NSArray *)categories
           completionHandler:(void (^)(NSArray *importedNotes))completionHandler;

/*!
 Optional method called to import text files into Note objects.
 
 @param controller
 A reference to the controller asking for the import.
 
 @param URLs
 An array of Note objects.
 
 @param categories
 An array of Category objects to be assigned to the imported notes.
 
 @param completionHandler
 A block to be executed once the import has been completed.
 */
- (void)tableArrayController:(NPTableManagedObjectsArrayController *)controller
                 importNotes:(NSArray *)notes
              intoCategories:(NSArray *)categories
           completionHandler:(void (^)(NSArray *importedNotes))completionHandler;

// export handling
/*!
 Optional method called to export Note objects into text files.
 
 @param controller
 A reference to the controller asking for the import.
 
 @param notesToExport
 An array of Note objects to be written into text files on disk.
 
 @param noteURL
 The URL representing the location on disk where the text files must be written.
 
 @param exportedFilesNames
 An array of NSString objects holding the names of the files written on disk.
 */
- (void)tableArrayController:(NPTableManagedObjectsArrayController *)controller
                 exportNotes:(NSArray *)notesToExport
                       toURL:(NSURL *)noteURL
          exportedFilesNames:(NSMutableArray *)exportedFilesNames;

// data handling
/*!
 Optional method called to delete the passed Note objects from the persistent store.
*/
 - (void)deleteNotes:(NSArray *)notes;

- (void)willRemoveNotes:(NSArray *)notes;

// interface handling
// this one required since changes to note text can trigger noteTitle observation that will abort any editing to update the list sort
/*!
 Optional method called to let the delegate decide if the passed controller is allowed to abort editing.
*/
// - (BOOL)tableArrayControllerCanAbortEditing:(NPTableManagedObjectsArrayController *)controller;

/*!
 Optional method called to inform the delegate that data has changed in an object contained in the array managed by controller .
 
 @param controller
 The controller calling the delegate.
 
 @param object
 The object whose data has changed.
 */
- (void)tableArrayController:(NPTableManagedObjectsArrayController *)controller
           objectDataChanged:(id)object;

/*!
 Notification sent to inform the delegate that a column has been moved in the tableview managed by controller, the notification is a NSTableViewColumnDidMoveNotification.
*/
- (void)tableViewColumnDidMove:(NSNotification *)notification;

/*!
 Notification sent to inform the delegate that a column has been resized in the tableview managed by controller, the notification is a NSTableViewColumnDidResizeNotification.
 */
- (void)tableViewColumnDidResize:(NSNotification *)notification;

@end

/*!
 NPManagedObjectsArrayController subclass managing an NSTableView to display the contents of our managed array.
 */
@interface NPTableManagedObjectsArrayController : NPManagedObjectsArrayController <NSTableViewDataSource, NSTableViewDelegate, NPTableViewDelegate, NSTextFieldDelegate>
{
    
    /*!
     Flag to avoid redundant set up when awakeFromNib is called multiple times.
     */
    BOOL _awaken;

}

/*!
 Constant for a drop info dictionary key that contains a number representing the requested drop operation.
 */
extern NSString * const kDropOperation;

/*!
 Constant for a drop info dictionary key that contains a BOOL number indicating if drop came from outside the document.
 */
extern NSString * const kDropExternal;

/*!
 Constant for a drop info dictionary key that contains an integer number indicating how many objects are being dropped.
 */
extern NSString * const kDropCount;

/*!
 Hook to the delegate.
 */
@property (weak, nonatomic) IBOutlet id<NPTableManagedObjectsArrayControllerDelegate> delegate;

/*!
 Hook to the NSTableView used to display the contents of the managed array.
 */
@property (weak, nonatomic) IBOutlet NPTableView* tableView;

/*!
 Utility method to retrieve the NSScrollView containing the tableView.
 */
- (NSScrollView *)tableScrollView;

/*!
 Toggles the visibility of the column having the passed identifier in the tableView.
 */
- (void)toggleVisibilityColumnWithIdentifier:(NSString *)identifer;

/*!
 Return YES if the column having the passed identifier in the tableView is visible.
 */
- (BOOL)isVisibleColumnWithIdentifier:(NSString *)identifer;

/*!
 Sets the visibility of the column having the passed identifier in the tableView.
 */
- (void)setVisibleColumn:(BOOL)value withIdentifier:(NSString *)identifer;

/*!
 Returns the index of the clicked row in our table view, it can be -1 if no row has been clicked.
 */
- (NSInteger)clickedRow;

/*!
 Returns YES if user can edit a cell in the tableView.
 */
- (BOOL)canEdit;

/*!
 Returns YES if user is editing some cell in the tableView.
 */
- (BOOL)isTableEditing;

/*!
 Ends editing currently being in progress in the tableView if any, this implementation makes the tableView the first responder.
 
 @result
 YES if editing has been ended.
 */
- (BOOL)endEditing;

/*!
 Select the object with the passed index if any, and scrolls the tableView to make it visible.
 
 @result
 YES if selection has been successful.
 */
- (BOOL)selectRow:(NSUInteger)row;

/*!
 Select the object with the passed index if any, scrolls the tableView to make it visible and initiate editing on it.
 */
- (void)editRow:(NSUInteger)row;

/*!
 Select the passed objects if available in our managed array.
 
 @param objects
 An array of objects to be selected.
 
 @param scrollToSelection
 If YES attempts to scroll the tableView to make visible at least one of them.

 @result
 YES if selection has been successful.
*/
- (BOOL)selectObjects:(NSArray *)objects scrollingToSelection:(BOOL)scrollToSelection;

/*!
 Scrolls to make the selection visible.
 */
- (void)scrollToSelection;

/*!
 Returns YES if our managed array contains all the passed objects.
*/
- (BOOL)containsObjects:(NSArray *)objects;

/*!
 Removes the selected objects from our managed array.
 */
- (IBAction)deleteSelection:(id)sender;

/*!
 Removes the object at the clicked row index of our tableView (if any) from our managed array.
 */
- (IBAction)deleteClicked:(id)sender;

@end
