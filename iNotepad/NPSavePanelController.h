//
//  NPSavePanelController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

/*!
 Class to handle an accessory panel for the save dialog.
 */
@interface NPSavePanelController : NSObject

/*!
 Singleton instance.
 */
+ (NPSavePanelController *)sharedSavePanelController;

/*!
 Public class method to get an accessory view for the save panel configured accorfing to the passed parameters.
 @param selectedFormat
 The file format to be selected in the formats popup.
 @param preferredType
 The preferred file format that will be used in case the user chooses the "Automatic" option.
 @param target
 The target for the actions called when popup selections are made.
 @param formatsPopupSelector
 The selector called on target when some item has been chosen in the formats popup.
 @param encodingsPopupSelector
 The selector called on target when some item has been chosen in the encodings popup.
 */
+ (NSView *)saveAccessoryView:(NSString *)selectedFormat
			  preferredFormat:(NSString *)preferredType
					   target:(id)target
		 formatsPopupSelector:(SEL)formatsPopupSelector
	   encodingsPopupSelector:(SEL)encodingsPopupSelector;

/*!
 Public method to determine if the passed file type is conforming to the plain text type.
 */
- (BOOL)isPlainTextType:(NSString *)type;

@property (strong, nonatomic) id owner;

@end
