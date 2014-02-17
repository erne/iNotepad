//
//  NPFileWatcher.h
//  iNotepad
//
//  Created by Ernesto Giannotta on 13-10-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>
#include <CoreServices/CoreServices.h>

@protocol NPFileWatcherDelegate <NSObject>

- (void)itemChanged:(id)item;

@end

@interface NPFileWatcher : NSObject

- (void)watchURLs:(NSArray *)watchURLs;
- (void)watchedItemChanged:(id)item;

@property (weak, nonatomic) id<NPFileWatcherDelegate> delegate;

@end
