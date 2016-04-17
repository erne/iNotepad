//
//  NPSharedClock.h
//  iNotepad
//
//  Created by Erne on 06-04-16.
//  Copyright © 2016 Ernesto Giannotta. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface NPSharedClock : NSObject

+ (instancetype)sharedClock;
// since device boot or something. Monotonically increasing, unaffected by date and time settings
- (NSTimeInterval)absoluteTime;

- (NSTimeInterval)machAbsoluteToTimeInterval:(uint64_t)machAbsolute;

@end
