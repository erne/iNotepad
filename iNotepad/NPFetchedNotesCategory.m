//
//  NPFetchedNotesCategory.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPFetchedNotesCategory.h"


@implementation NPFetchedNotesCategory

@dynamic predicate;
@dynamic fetchedNotes;

- (NSString *)categoryName
{
    
    [self willAccessValueForKey:@"categoryName"];
    NSString *tmpValue;
    if ([self.categoryID isEqualToString:kAllNotesCategoryIdentifier]) {
        tmpValue = NSLocalizedString(@"All Notes", @"All Notes");
    } else if ([self.categoryID isEqualToString:kRecentNotesCategoryIdentifier]) {
        tmpValue = NSLocalizedString(@"Recent Notes", @"Recent Notes");
    } else if ([self.categoryID isEqualToString:kNoCategoryIdentifier]) {
        tmpValue = NSLocalizedString(@"No Category", @"No Category");
    } else {
        tmpValue = [self primitiveValueForKey:@"categoryName"];
    }
    [self didAccessValueForKey:@"categoryName"];
    
    return tmpValue;
    
}

- (NSArray *)fetchedNotes
{
    
    NSFetchRequest *request = [[NSFetchRequest alloc] initWithEntityName:@"Note"];
    
    if ([self.categoryID isEqualToString:kRecentNotesCategoryIdentifier]) {
        NSDate *dateBeforeNow = [NSDate date];
        NSCalendar *calendar = [NSCalendar currentCalendar];
        NSDateComponents *dateComponents = [[NSDateComponents alloc] init];
        [dateComponents setDay:-10];
        
        dateBeforeNow = [calendar dateByAddingComponents:dateComponents toDate:dateBeforeNow options:0];
        
        request.predicate = [self.predicate predicateWithSubstitutionVariables:@{@"dateBeforeNow": dateBeforeNow}];
        
    } else {
        
        request.predicate = self.predicate;
        
    }
    
    NSError * __autoreleasing error;
    
    // we're about to query the store, so make sure it's up to date
    static BOOL saving = NO;
    if (!saving && [self.managedObjectContext hasChanges]) {
        saving = YES;  // avoid recursive calling
        [self.managedObjectContext processPendingChanges];
        if (![self.managedObjectContext save:&error]) {
            NSLog(@"save failed in fetched notes: %@", error.localizedDescription);
            
        }
        saving = NO;
    }

    NSArray *fetchResults = [self.managedObjectContext executeFetchRequest:request
                                                                     error:&error];
    if (!fetchResults) {
        NSLog(@"error fetching notes: %@", error.localizedDescription);
        fetchResults = [[NSArray alloc] init];  // empty array
    }
    
//    if ([self.categoryID isEqualToString:kNoCategoryIdentifier]) {
//        // couldn't find a way to do this in one step, so we have here all notes that have some category
//        // just fetch all notes that are not in this array
//        request.predicate = [NSPredicate predicateWithFormat:@"NOT (SELF IN %@)", fetchResults];
//        
////        fetchResults = [self.managedObjectContext executeFetchRequest:request
////                                                                error:&error];
////        if (!fetchResults) {
////            NSLog(@"error fetching notes: %@", error.localizedDescription);
////            fetchResults = [[NSArray alloc] init];  // empty array
////        }
//        
//    }
    
    return fetchResults;
    
}

- (NSSet *)notes
{
    
    return [NSSet setWithArray:self.fetchedNotes];
    
}

- (void)setNotes:(NSSet *)notes
{
    
    [self.managedObjectContext refreshObject:self mergeChanges:YES];
    
}

@end
