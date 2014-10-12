//
//  NPTagsArrayController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 15-08-14.
//  Copyright (c) 2014 Ernesto Giannotta. All rights reserved.
//

#import "NPTagsArrayController.h"
#import "NPNotesArrayController.h"

static void* const KVO_CONTEXT_NOTE_SELECTION_CHANGED = (void *)@"KVO_CONTEXT_NOTE_SELECTION_CHANGED";

@implementation NPTagsArrayController

- (void)awakeFromNib
{
    
    [super awakeFromNib];
    
//    [self setFilterPredicate:[NSPredicate predicateWithFormat:@"isPlainCategory = TRUE"]];
    
    [self.notesArrayController addObserver:self
                                forKeyPath:@"selection"
                                   options:NSKeyValueObservingOptionNew
                                   context:KVO_CONTEXT_NOTE_SELECTION_CHANGED];
    
}

- (void)dealloc
{
    
    [self.notesArrayController removeObserver:self
                                   forKeyPath:@"selection"
                                      context:KVO_CONTEXT_NOTE_SELECTION_CHANGED];
    
}

- (void)observeValueForKeyPath:(NSString *)keyPath
                      ofObject:(id)object
                        change:(NSDictionary *)change
                       context:(void *)context
{
    
    if (context == KVO_CONTEXT_NOTE_SELECTION_CHANGED) {
        
        id content = nil;
        
        NSUInteger selectedCount = self.notesArrayController.selectionIndexes.count;
        
//        // can't edit if no note is selected
//        if (selectedCount == 0) {
//            
//        }
        
        if (selectedCount > 1) {
            
            // get all linked categories (@distinctUnionOfSets is supposed to return a NSSet, but returns an array instead)
            content = [self.notesArrayController.selection valueForKeyPath:@"@distinctUnionOfSets.categories.categoryName"];
            
        } else {
            
            content = [self.notesArrayController.selection valueForKey:@"categories.categoryName"];
            
        }
        
        [self setContent:content];
        
    }
    
}

- (void)setContent:(id)content
{
    
    [super setContent:content];
    
}

- (NSArray *)arrangeObjects:(NSArray *)objects
{
    
    return [super arrangeObjects:objects];
    
}
@end
