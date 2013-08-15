//
//  NPCategoryObserver.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 05-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPCategoryObserver.h"

@implementation NPCategoryObserver

+ (NSSet *)keyPathsForValuesAffectingNotesChangeSignal
{
    
    return [NSSet setWithObject:@"signal"];
    
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
       
    if (context == (__bridge void *)@"SIGNAL") {
        
        NSLog(@"signal change detected");
        
    }
    
}

- (NSString *)notesChangeSignal
{
    
    return (self.signal ? @"A" : @"B");
    
}

@end
