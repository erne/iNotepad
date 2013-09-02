//
//  FetchedNotesCategory.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "FetchedNotesCategory.h"


@implementation FetchedNotesCategory

@dynamic predicate;
@dynamic fetchedNotes;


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
    NSArray *fetchResults = [self.managedObjectContext executeFetchRequest:request
                                                                     error:&error];
    if (!fetchResults) {
        NSLog(@"error fetching notes: %@", error.localizedDescription);
        fetchResults = [[NSArray alloc] init];  // empty array
    }
    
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
