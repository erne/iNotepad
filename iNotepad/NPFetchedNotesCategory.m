//
//  NPFetchedNotesCategory.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 25-08-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPFetchedNotesCategory.h"

@interface NPFetchedNotesCategory ()

/*!
 An NSArray used to cache the fetched notes.
 */
//@property (strong, nonatomic) NSArray *_fetchedNotes;

@end

@implementation NPFetchedNotesCategory

@dynamic predicate;
@dynamic fetchedNotes;

//@synthesize _fetchedNotes;

//- (void)didTurnIntoFault
//{
// 
//    // clear the cache thus releasing its objects
//    self._fetchedNotes = nil;
//    
//}

/* 
 Override the categoryName attribute getter, this way we're able to use localized names for our default fetched categories.
 */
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

/*
 Retrieve the related notes using the predicate attribute.
 */
- (NSArray *)fetchedNotes
{
    
//    if (!self._fetchedNotes) {
        // time to fetch
        
    // Notes is what we're after
    NSFetchRequest *request = [[NSFetchRequest alloc] initWithEntityName:@"Note"];
//    request.returnsObjectsAsFaults = NO;
//    request.fetchBatchSize = 1000;
    request.propertiesToFetch = @[@"noteCreated",
                                  @"noteModified",
                                  @"noteName",
                                  @"noteTitle",
                                  @"omitFlag",
                                  @"selFlag",
                                  @"trashFlag"];
    
    if ([self.categoryID isEqualToString:kRecentNotesCategoryIdentifier]) {
        // special case to handle recent notes
        NSDate *dateBeforeNow = nil;
        
        NSFetchRequest *maxDateRequest = [[NSFetchRequest alloc] initWithEntityName:@"Note"];
        
        // get last modification date in data store
        [maxDateRequest setResultType:NSDictionaryResultType];
        
        NSExpression *keyPathExpression = [NSExpression expressionForKeyPath:@"noteModified"];
        NSExpression *maxExpression = [NSExpression expressionForFunction:@"max:"
                                                                arguments:@[keyPathExpression]];
        
        NSExpressionDescription *expressionDescription = [[NSExpressionDescription alloc] init];
        [expressionDescription setName:@"maxDate"];
        [expressionDescription setExpression:maxExpression];
        [expressionDescription setExpressionResultType:NSDateAttributeType];
        
        [maxDateRequest setPropertiesToFetch:@[expressionDescription]];
        
        NSError * __autoreleasing error;
        NSArray *result = [self.managedObjectContext executeFetchRequest:maxDateRequest error:&error];
        
        if (!result) {
            NSLog(@"Error fetching max date: %@", error.localizedDescription);
        } else if (result.count > 0) {
            dateBeforeNow = [result[0] valueForKey:@"maxDate"];
        }
        
        if (!dateBeforeNow) {
            dateBeforeNow = [NSDate date];
        }
        
        NSCalendar *calendar = [NSCalendar currentCalendar];
        NSDateComponents *dateComponents = [[NSDateComponents alloc] init];
        // we hard code a 10 days span to allow the note into the recents list
        [dateComponents setDay:-10];
        
        dateBeforeNow = [calendar dateByAddingComponents:dateComponents toDate:dateBeforeNow options:0];
        
        // we use the substitution variable "dateBeforeNow" to find notes recently modified
        request.predicate = [self.predicate predicateWithSubstitutionVariables:@{@"dateBeforeNow": dateBeforeNow}];
        
    } else {
        
        request.predicate = self.predicate;
        
    }
    
    // let's go hunting
    NSError * __autoreleasing error;
    
    // cache the fetched notes
    NSArray *fetchedNotes = [self.managedObjectContext executeFetchRequest:request
                                                                  error:&error];
    if (!fetchedNotes) {
        // something went wrong
        if (error) {
            NSLog(@"error fetching notes: %@", error.localizedDescription);
        }
        // make sure to return an empty array
        fetchedNotes = [[NSArray alloc] init];
    }
    
//    }

    return fetchedNotes;
    
}

/*
 Override the notes attribute getter, we're not using the relashionship here but returning the notes fetched by our predicate.
 */
- (NSSet *)notes
{
    
    return [NSSet setWithArray:self.fetchedNotes];
    
}

/*
 Override the notes attribute setter, we just make sure our object is up to date.
 */
//- (void)setNotes:(NSSet *)notes
//{
//    
//    // delete the fetched notes cache, this will force computation
//    self._fetchedNotes = nil;
//    
//}

@end
