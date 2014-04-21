//
//  NPTableView.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-02-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

@class NPTableView;

/*!
 Protocol for a NPTableViewDelegate delegate conforming to the NSTableViewDelegate.
 */
@protocol NPTableViewDelegate <NSTableViewDelegate>

@optional
/*!
 Optional call to ask the delegate to delete the selected objects.
 */
- (void)deleteSelectionInTableView:(NPTableView *)tableView;

@end

/*!
 NSTableView subclass managing our objects list.
 */
@interface NPTableView : NSTableView <NSTextFieldDelegate>

/*!
 A delegate object conforming to the NPTableViewDelegate protocol.
 */
@property (weak, nonatomic) id<NPTableViewDelegate> delegate;

/*!
 *Flag controlling the tab key behavior. 
 *
 *If NO pressing the tab key while the table is first responder and a row is selected will start the editing of the first editable cell.
 *
 *If YES the first responder status will be passed to the view stored in the nextTabView property or to the next responder.
 */
@property BOOL disableTabEditing;

/*!
 A view that will be set as first responder when the user presses the tab key and the disableTabEditing property is set to YES.
 */
@property (unsafe_unretained) IBOutlet NSView *nextTabView;

/*!
 A view that will be set as first responder when the user presses the backtab key and the disableTabEditing property is set to YES.
 */
@property (unsafe_unretained) IBOutlet NSView *previousTabView;

// Restoration methods
/*!
 Return a string representing the columns in the table and their settings.
 */
- (NSString *)saveColumnsString;

/*!
 Will set the columns in the table using the passed representation string.
 */
- (void)setColumns:(NSString *)columnsSaveString;


@end
