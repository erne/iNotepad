//
//  NPCategoryObserver.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 05-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface NPCategoryObserver : NSObject

@property (weak) IBOutlet id delegate;

@property BOOL signal;
@property (readonly) NSString *notesChangeSignal;

@end
