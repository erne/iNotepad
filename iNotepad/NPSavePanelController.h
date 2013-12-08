//
//  NPSavePanelController.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 01-11-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface NPSavePanelController : NSObject

// Singleton instance
+ (NPSavePanelController *)sharedSavePanelController;

+ (NSView *)saveAccessoryView:(NSString *)selectedFormat
			  preferredFormat:(NSString *)preferredType
					   target:(id)target
		 formatsPopupSelector:(SEL)formatsPopupSelector
	   encodingsPopupSelector:(SEL)encodingsPopupSelector;

- (BOOL)isPlainTextType:(NSString *)type;

@end
