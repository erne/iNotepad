//
//  NPNotesArrayController.m
//  iNotepad
//
//  Created by Ernesto Giannotta on 12-05-13.
//  Copyright (c) 2013 Ernesto Giannotta. All rights reserved.
//

#import "NPNotesArrayController.h"
#import "Note+Additions.h"
#import "NPCategoriesArrayController.h"
#import "NPProgressPanelController.h"
#import "NSAlert+Blocks.h"

@interface NPNotesArrayController ()

// data handling
- (void)removeNotesFromAllNotesCategory:(NSArray *)notes;
- (void)addNotesToAllNotesCategory:(NSArray *)notes;
- (void)deleteNotes:(NSArray *)notes;
- (void)removeNotes:(NSArray *)notes
     fromCategories:(NSArray *)categories;

// notes handling
- (Note *)noteWithNote:(Note *)note;
//- (void)addNotes:(NSArray *)notesToAdd withProgressPanel:(ProgressPanelController *)progressPanel;

// interface handling
- (void)updateDateFormatter:(NSDateFormatter *)dateFormatter
                   forWidth:(double)width;

// import handling
- (void)importNotesAtURLs:(NSArray *)URLs;
- (void)importNotesAtFlattenedURLs:(NSArray *)URLs;
- (void)importNotesAtURLS:(NSArray *)URLs withProgressPanel:(NPProgressPanelController *)progressPanel;
- (Note *)noteFromFileURL:(NSURL *)noteURL;

// export handling
- (BOOL)exportString:(NSAttributedString *)stringToExport
               toURL:(NSURL *)noteURL
              asType:(NSString *)type;

- (NSString *)exportNote:(Note *)note
                   toURL:(NSURL *)noteURL
                  asType:(NSString *)typeUTI;

- (void)exportNotes:(NSArray *)notesToExport
			  toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames
  withProgressPanel:(NPProgressPanelController *)progressPanel;

// Token properties
@property (strong, nonatomic) NSMutableArray *notesToIncludeInFilter;

@end

@implementation NPNotesArrayController

// text types
NSString * const kSimpleTextType = @"com.apple.traditional-mac-plain-text";
NSString * const kWord97Type = @"com.microsoft.word.doc";
NSString * const kWord2007Type = @"org.openxmlformats.wordprocessingml.document";
NSString * const kWord2003XMLType = @"com.microsoft.word.wordml";
NSString * const kOpenDocumentTextType = @"org.oasis-open.opendocument.text";

- (id)initWithCoder:(NSCoder *)aDecoder
{
    
    self = [super initWithCoder:aDecoder];
    if (self) {
        // the preferences for type & encoding
        self.formatForExport = [[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey];
        self.encodingForExport = [[NSUserDefaults standardUserDefaults] integerForKey:kExportFileEncodingKey];
        self.notesToIncludeInFilter = [[NSMutableArray alloc] initWithCapacity:0];
    }
    
    return self;
    
}

//- (id)initWithContent:(id)content
//{
//    
//    self = [super initWithContent:content];
//    if (self) {
//        // the preferences for type & encoding
//        self.formatForExport = [[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey];
//        self.encodingForExport = [[NSUserDefaults standardUserDefaults] integerForKey:kExportFileEncodingKey];
//    }
//    
//    return self;
//    
//}

- (void)awakeFromNib
{
    
    [super awakeFromNib];
    
	// init drag operation mask
	[self.tableView setDraggingSourceOperationMask:NSDragOperationEvery forLocal:NO];
	// register to notice row indexes drags, needed for option drag duplication + notes drag + files drag
    [self.tableView registerForDraggedTypes:@[kRowIndexesDataType, NSFilenamesPboardType]];
//	// register to notice row indexes drags, needed for option drag duplication
//	[self.tableView registerForDraggedTypes:[NSArray arrayWithObject:kRowIndexesDataType]];
//	// register for files drag
//	[self.tableView registerForDraggedTypes:[NSArray arrayWithObject:NSFilenamesPboardType]];
	// leave vertical motion to multiple selection
	[self.tableView setVerticalMotionCanBeginDrag:NO];
    
}

- (void)dealloc
{
    
    self.createdDateFormatter = nil;
    self.modifiedDateFormatter = nil;
    self.formatForExport = nil;
    
}

//- (void)objectDidEndEditing:(id)editor
//{
//    
//    NSLog(@"editing with editor %@", editor);
//    
//}

//- (BOOL)setSelectionIndexes:(NSIndexSet *)indexes
//{
//    
//    return [super setSelectionIndexes:indexes];
//    
//}

#pragma mark - data handling

- (void)removeNotesFromAllNotesCategory:(NSArray *)notes
{
    
    [self.managedObjectContext.undoManager registerUndoWithTarget:self
                                                         selector:@selector(addNotesToAllNotesCategory:)
                                                           object:notes];
    [self.categoriesController.allNotesCategory removeNotes:[NSSet setWithArray:notes]];
    
}

- (void)addNotesToAllNotesCategory:(NSArray *)notes
{
    
    [self.managedObjectContext.undoManager registerUndoWithTarget:self
                                                         selector:@selector(removeNotesFromAllNotesCategory:)
                                                           object:notes];
    [self.categoriesController.allNotesCategory addNotes:[NSSet setWithArray:notes]];
    
}

- (void)deleteNotes:(NSArray *)notes
{
    
//    [self.managedObjectContext.undoManager beginUndoGrouping];

    NSString *actionName;
    if (self.selectedObjects.count == 1) {
        actionName = NSLocalizedString(@"Delete Note", @"Delete Note Undo");
    } else {
        actionName = NSLocalizedString(@"Delete Notes", @"Delete Notes Undo");
    }
    [self.managedObjectContext.undoManager setActionName:actionName];
    
    // kill relationships
//    [self removeNotesFromAllNotesCategory:notes];

    if ([self.categoriesController categorySelected]) {
        [self removeObjects:notes];
    } else {
        [self.categoriesController.allNotesCategory removeNotes:[NSSet setWithArray:notes]];
    }
    
    // talk to the MOC
    for (NSManagedObject *object in notes) {
        [self.managedObjectContext deleteObject:object];
    }
    
    NSError *error;
    if (![self.managedObjectContext save:&error]) {
        NSLog(@"Error saving data: %@", error.localizedDescription);
    }

    if ([self.categoriesController.selectionIndexes containsIndex:0]) {
        [self.categoriesController updateAllNotesCategory];
    }


//    [self.managedObjectContext.undoManager endUndoGrouping];

}

- (void)removeNotes:(NSArray *)notes
     fromCategories:(NSArray *)categories
{

    [self.managedObjectContext.undoManager beginUndoGrouping];

    NSString *actionName;
    if (self.selectedObjects.count == 1) {
        actionName = NSLocalizedString(@"Remove note from Category", @"Remove note from Category Undo");
    } else {
        actionName = NSLocalizedString(@"Remove notes from Category", @"Remove notes from Category Undo");
    }
    [self.managedObjectContext.undoManager setActionName:actionName];

    for (Category *category in categories) {
        [category removeNotes:[NSSet setWithArray:notes]];
    }

    [self.managedObjectContext.undoManager endUndoGrouping];

}

#pragma mark - Interface handling

- (void)updateDateFormatter:(NSDateFormatter *)dateFormatter
                   forWidth:(double)width
{
    
    if (width < 125.0) {
        dateFormatter.dateStyle = NSDateFormatterShortStyle;
    } else if (width < 140.0) {
        dateFormatter.dateStyle = NSDateFormatterMediumStyle;
    } else if (width < 195.0) {
        dateFormatter.dateStyle = NSDateFormatterLongStyle;
    } else {
        dateFormatter.dateStyle = NSDateFormatterFullStyle;
    }
    
}

#pragma mark - notes handling
- (Note *)newEmptyNote:(BOOL)selectRow editNoteName:(BOOL)editName;
{
        
    NSMutableArray *selectedCategories = [self.categoriesController.selectedObjects mutableCopy];
    // make sure to remove virtual all notes category from the array passed to the Note creator
    [selectedCategories removeObject:self.categoriesController.allNotesCategory];
    // Undo
    [self.managedObjectContext.undoManager setActionName:NSLocalizedString(@"Add Note", @"Add Note Undo")];
    // create the new note
    Note *newNote = [Note newNoteInManagedObjectContext:self.managedObjectContext
                                               withName:nil
                                          forCategories:[NSSet setWithArray:self.categoriesController.selectedObjects]];
    
    if (self.filterPredicate) {
        [self.notesToIncludeInFilter addObject:newNote];
    }
    
//    // add it also to our virtual all notes category
    [self.categoriesController.allNotesCategory addNotesObject:newNote];
    
    // add it to the controller
    [self addObject:newNote];
    
    if (editName) {
        [self.tableView editColumn:0
                               row:self.selectionIndex
                         withEvent:nil
                            select:YES];
    }
    
    return  newNote;
    
}

// private

- (Note *)noteWithNote:(Note *)note;
{
    
	// this method returns a dictionary with note item's custom name and data
	// called by the duplicate note method
	
	if (!note) {
		return nil;
	}
    
    Note *newNote = [Note newNoteInManagedObjectContext:self.managedObjectContext
                                               withName:note.noteName
                                          forCategories:[NSSet setWithArray:self.categoriesController.selectedObjects]];
    
    // make sure to add it also to our virtual all notes category
//    [self.categoriesController.allNotesCategory addNotesObject:newNote];
    
    newNote.noteTitle = note.noteTitle;
    newNote.noteStyles = note.noteStyles;
    newNote.noteText = note.noteText;
    
	return newNote;
	
}

//- (void)addNotes:(NSArray *)notesToAdd withProgressPanel:(ProgressPanelController *)progressPanel
//{
//	
//	// vars needed to handle the progress panel
//	NSUInteger notesCount = [notesToAdd count];
//	NSUInteger count = 1;
//	
//	if (notesCount == 0) {
//		// no notes to add
//		return;
//	}
//	
//	if (progressPanel) {
//		// we have a progress panel to handle
//		//[progressPanel setWindowTitle:NSLocalizedString(@"Import", @"Import")];
//		[progressPanel setMessage:NSLocalizedString(@"Importing note:", @"Importing note:")];
//	}
//	
////#ifndef XSTORE
////    
////	if ([self checkAddNoteRegistrationLimit:[notesToAdd count]]) {
////		// max notes limit for unregistered app
////		return;
////		
////	}
////	
////#endif
//	
//	// check if there's an empty note around
////	[self clearEmptyNewNote];
//	
//	NSArray *linkedCategories = self.categoriesController.selectedObjects;
////	if ([tableCategoriesController categorySelected]) {
////		linkedCategories = [NSArray arrayWithObject:[NSNumber numberWithInteger:[tableCategoriesController selectedCategoryID]]];
////	}
//    
//	// init an array ready to hold the added note items
////	NSMutableArray *addedNotes = [[[NSMutableArray alloc] initWithCapacity:[notesToAdd count]] autorelease];
//	
//	for (Note *note in notesToAdd) {
//		
//		// create the note item from the dictionary
//		NSMutableDictionary *noteItem = [self addNoteWithDictionaryData:noteDictionary linkToCategories:linkedCategories];
//		if (noteItem) {
//			// add it to the array
//			[addedNotes addObject:noteItem];
//		}
//        
//		if (progressPanel) {
//			// handle the progress panel
//			double delta = (count++ * 100)/notesCount;
//			if (delta > [progressPanel progressBarValue]) {
//				[progressPanel setProgressBarValue:delta];
//			}
//			[progressPanel setDetails:[noteItem objectForKey:@"noteName"]];
//			if ([progressPanel stopped]) {
//				// user stopped the import
//				//					NSLog(@"Stop executed");
//				break;
//			}
//		}
//	}
//    
//	if (progressPanel) {
//		// show the barber pole while finalizing the import
//		[progressPanel setProgressBarValue:-1];
//	}
//	
//	// time to save on disk
//	[mDB flush];
//	
//	// handle the undo
//	ignoreAction = YES;
//	NSUndoManager *undoManager = [self undoManager];
//	[[undoManager prepareWithInvocationTarget:self] deleteNotes:addedNotes];
//	//	NSLog(@"Adding undo for Import");
//	if (![undoManager isUndoing]) {
//		// using this function only to import to date so use the import tag for undo menu
//		NSString *actionName;
//		if ([addedNotes count] == 1) {
//			actionName = NSLocalizedString(@"Add Note", @"Add Note Undo");
//		} else {
//			actionName = NSLocalizedString(@"Add Notes", @"Add Notes Undo");
//		}
//		[undoManager setActionName:actionName];
//	}
//	
//	// make sure the adding will be noticed by the binding system
//	NSRange range = NSMakeRange([notesArray count],[addedNotes count]);
//	NSIndexSet *indexes = [NSIndexSet indexSetWithIndexesInRange:range];
//	[self willChange:NSKeyValueChangeInsertion valuesAtIndexes:indexes forKey:@"notesArray"];
//	[notesArray addObjectsFromArray:addedNotes];
//	[self didChange:NSKeyValueChangeInsertion valuesAtIndexes:indexes forKey:@"notesArray"];
//	
//	if (progressPanel) {
//		// close the progress panel
//		[progressPanel endProgress];
//		[tableNotesController performSelectorOnMainThread:@selector(rearrangeObjects)
//                                               withObject:nil
//                                            waitUntilDone:NO];
//	} else {
//		[tableNotesController rearrangeObjects];
//	}
//    
//	// force change
//	NSInteger selectedRow = [tableNotesController selectedRow];
//	if (selectedRow < 0) {
//		if ([[tableNotesController arrangedObjects] count] > 0) {
//			// make sure to select something
//			[tableNotesController selectRow:0];
//		}
//	} else {
//		[self noteSelected:selectedRow];
//	}
//	
//}

#pragma mark - Filter handling

- (void)filterNotes:(NSString *)findString searchMode:(searchMode)searchMode keepSelection:(BOOL)keepSelection;
{
    
    // clear the new notes array
    [self.notesToIncludeInFilter removeAllObjects];
    
    // reset the filter
    NSPredicate *filterPredicate = nil;
    
    if (findString.length > 0) {
        if (searchMode == searchModeEasy) {
        
            filterPredicate = [NSPredicate predicateWithFormat:@"(noteText CONTAINS[cd] %@) OR (self IN %@)", findString, self.notesToIncludeInFilter];

        } else {
            
            NSError *regexError = nil;
            if (![NPGlobalConstants regexValid:findString error:&regexError]) {
                NSLog(@"Regex Error: %@", regexError.localizedDescription);
                NSBeep();
                return;
            }
            
            filterPredicate = [NSPredicate predicateWithFormat:@"(noteText MATCHES[cd] %@) OR (self IN %@)", findString, self.notesToIncludeInFilter];
            
        }
    }
    
    // needed to remember current selection (one would think NSArrayController takes care of this, but seems it does not when filtering, only when changing contents - which really seems odd)
    NSArray *selectedNotes = self.selectedObjects;
    
    // set the new filter
    self.filterPredicate = filterPredicate;
    
    if ([self.arrangedObjects count] > 0) {
        // something found
        
        if (keepSelection) {
            // try to keep selection
            self.selectedObjects = selectedNotes;
            
//            double delayInSeconds = 0.1;
//            dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
//            dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
//                [self findStringInNotes];
//            });
            
            //            [self performSelector:@selector(findStringInNotes) withObject:nil afterDelay:0.1];
        }
        
        if (self.selectionIndex == NSNotFound) {
            // try to avoid empty selection
            self.selectionIndex = 0;
        }
        
    }
    
}

#pragma mark - import handling

- (void)importNotesAtURLs:(NSArray *)URLs
{
	
	NSFileManager *fileManager = [[NSFileManager alloc] init];
	// init the array to contain the flattened URLs
	NSMutableArray *flattenedURLS = [[NSMutableArray alloc] initWithCapacity:[URLs count]];
	
	for (NSURL __strong *noteURL in URLs) {
		
		// start assuming it's not a folder
		BOOL isDirectory = NO;
		
		NSString *notePath = [noteURL path];
		
		if ([fileManager fileExistsAtPath:notePath isDirectory:&isDirectory]) {
			// make sure the file exists
			// this file manager method will tell if it's a folder even if it's actually an alias pointing to ao folder
			NSError *error = nil;
			
			// get the file's attributes
			NSDictionary *fileAttributes = [fileManager attributesOfItemAtPath:notePath error:&error];
			if (error) {
				// an error occurred, so skip this item
				continue;
			}
			
			if ([fileAttributes fileType] == NSFileTypeSymbolicLink) {
				// got some alias so let's get the original item
				notePath = [fileManager destinationOfSymbolicLinkAtPath:notePath error:&error];
				if (error) {
					// an error occurred, so skip this item
					continue;
				}
				// set the URL to original item
				noteURL = [NSURL URLWithString:[notePath stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding]];
			}
			
			if (isDirectory && ![[NSWorkspace sharedWorkspace] isFilePackageAtPath:notePath]) {
				// scan a directory but not a file package
				NSArray *directoryContents = [fileManager contentsOfDirectoryAtPath:notePath error:&error];
				if (error) {
					// an error occurred, so skip this item
					continue;
				}
				for (NSString __strong *containedNote in directoryContents) {
					error = nil;
					isDirectory = NO;
					containedNote = [notePath stringByAppendingPathComponent:containedNote];
					if ([fileManager fileExistsAtPath:containedNote isDirectory:&isDirectory]) {
						if ([NPGlobalConstants fileIsInvisibleAtPath:containedNote]) {
							continue;
						}
						if (!isDirectory
							|| [[NSWorkspace sharedWorkspace] isFilePackageAtPath:containedNote]) {  // don't go too deep into folders but try to work with packages
							fileAttributes = [fileManager attributesOfItemAtPath:containedNote error:&error];
							if (error) {
								// an error occurred, so skip this item
								continue;
							}
							if ([fileAttributes fileType] == NSFileTypeSymbolicLink) {
								containedNote = [fileManager destinationOfSymbolicLinkAtPath:containedNote error:&error];
								if (error) {
									// an error occurred, so skip this item
									continue;
								}
							}
							
							// at last add the file to the array to process
							[flattenedURLS addObject:[NSURL fileURLWithPath:containedNote]];
                            
						}
					}
				}
				
			} else {
				
				// at last add the file to the array to process
				[flattenedURLS addObject:noteURL];
				
			}
			
		}
		
	}
	
	// call the designated method
	[self importNotesAtFlattenedURLs:flattenedURLS];
	
}

- (void)importNotesAtFlattenedURLs:(NSArray *)URLs
{
	
	// URLs passed by importNotesAtURLs are already flattened, i.e. referring to single files or packages
	
	if ([URLs count] > 15) {
		// if URLs to process are more than 15 , use a progress panel thread
		NPProgressPanelController *progressPanel = [[NPProgressPanelController alloc] init];
		
		[progressPanel runWithWindow:[NSApp mainWindow]
							  target:self
							selector:@selector(importNotesWithDictionary:)
					  userDictionary:[NSDictionary dictionaryWithObject:URLs forKey:@"URLs"]];
		
	} else {
		// process them straight away in main thread
		[self importNotesAtURLS:URLs
			  withProgressPanel:nil];
	}
    
}

- (void)importNotesAtURLS:(NSArray *)URLs withProgressPanel:(NPProgressPanelController *)progressPanel
{
	
	if (progressPanel) {
		// we have a progress panel to handle
		[progressPanel setWindowTitle:NSLocalizedString(@"Import", @"Import")];
		// show the barber pole while reading the files
		[progressPanel setProgressBarValue:-1];
		[progressPanel setMessage:NSLocalizedString(@"Importing file:", @"Importing file:")];
	}

	// vars needed to handle the progress panel
    NSInteger URLsCount = [URLs count];
    NSInteger count = 1;

    if (URLsCount > 0) {
		// reset last import flags
        NSManagedObjectContext *managedObjectContext = self.managedObjectContext;
        NSFetchRequest *fetchRequest = [NSFetchRequest fetchRequestWithEntityName:[Note entityName]];
        NSPredicate *predicate = [NSPredicate predicateWithFormat:@"lastImportFlag = YES"];
        [fetchRequest setPredicate:predicate];
        
        NSError *error;
        NSArray *lastImportedNotes = [managedObjectContext executeFetchRequest:fetchRequest
                                                                         error:&error];
        if (lastImportedNotes) {
            for (Note *note in lastImportedNotes) {
                note.lastImportFlag = @(NO);
            }
        } else {
            NSLog(@"Error fetching last imported notes: %@", error.localizedDescription);
        }        
	}
	
    NSMutableArray *importNotesArray = [[NSMutableArray alloc] initWithCapacity:[URLs count]];
	
	for (NSURL *noteURL in URLs) {
		
		if (progressPanel) {
			// handle the progress panel
			double delta = (count++ * 100)/URLsCount;
			if (delta > [progressPanel progressBarValue]) {
				[progressPanel setProgressBarValue:delta];
			}

			[progressPanel setDetails:[[noteURL path] lastPathComponent]];
			if ([progressPanel stopped]) {
				// user stopped the import
				//					NSLog(@"Stop executed");
				break;
			}
		}
		
		// get the note info into a dictionary
		Note *newNote = [self noteFromFileURL:noteURL];
		if (newNote) {
			// valid note dictionary, add it to the array to process,
			[importNotesArray addObject:newNote];
		}
        
	}
	
	if ([importNotesArray count] > 0) {
        
		// add the notes to our array (not sure if actually needed)
		[self addObjects:importNotesArray];
        
	}
    
	if (progressPanel) {
		// close the progress panel
		[progressPanel endProgress];
	}
	
}

- (Note *)noteFromFileURL:(NSURL *)noteURL
{
	
	if (!noteURL) {
		// no URL, no party
		return nil;
	}
	
	// get the URL into an attributed string
	NSAttributedString *importedString = [[NSAttributedString alloc] initWithURL:noteURL documentAttributes:NULL];
	
	if (!importedString) {
		// no valid string, bail out
		return nil;
	}
	
	// get the name for the note from the file name
	NSString *fileName = [[[noteURL path] lastPathComponent] stringByDeletingPathExtension];
//	NSRange allRange = NSMakeRange(0, [importedString length]);
	
//	// get the style data to be stored into the DB
//	NSData *styleData = ([importedString containsAttachments] ?
//						 [importedString RTFDFromRange:allRange documentAttributes:NULL] :
//						 [importedString RTFFromRange:allRange documentAttributes:NULL]);
	
	// set up a note with the imported data
    Note *newNote = [self newEmptyNote:NO editNoteName:NO];
    newNote.noteName = fileName;
    [newNote updateAttributedString:importedString];
    newNote.lastImportFlag = @(YES);
    
//	NSDictionary *noteDictionary = [NSDictionary dictionaryWithObjectsAndKeys:
//									fileName, @"noteName",
//									[importedString string], @"note",
//									styleData, @"noteStyles",
//									[NSNumber numberWithBool:YES], @"lastImportFlag", nil];
	
	// pass it up
	return newNote;
	
}


#pragma mark - export handling

- (BOOL)exportString:(NSAttributedString *)stringToExport toURL:(NSURL *)noteURL asType:(NSString *)type
{
	
	// set up a dictionary for document attributes
	NSMutableDictionary *attributes = [[NSMutableDictionary alloc] initWithCapacity:2];
	// set up the document type key
    attributes[NSDocumentTypeDocumentAttribute] = type;
	
	if ([type isEqualToString:NSPlainTextDocumentType]) {
		// for plain text add the encoding key
        attributes[NSCharacterEncodingDocumentAttribute] = [NSNumber numberWithUnsignedLong:self.encodingForExport];
	}
    
	if ([stringToExport containsAttachments] &&
		([type isEqualToString:NSHTMLTextDocumentType] ||
		 [type isEqualToString:NSMacSimpleTextDocumentType])) {
			// strip the attachments from the string or the html exporter will add the attachment files into the file wrapper folder
			NSData *RTFData = [stringToExport RTFFromRange:NSMakeRange(0, [stringToExport length])
										documentAttributes:attributes];
			stringToExport = [[NSAttributedString alloc] initWithRTF:RTFData documentAttributes:NULL];
		}
	
	// set up the file wrapper
	NSFileWrapper *noteFile = [stringToExport fileWrapperFromRange:NSMakeRange(0, [stringToExport length])
												documentAttributes:attributes
															 error:NULL];
	
	if ([type isEqualToString:NSHTMLTextDocumentType] && [noteFile isDirectory]) {
		// html exporter will create a folder wrapper with all eventual attachments files in it
		// this loop should not be necessary as we already have stripped all attachments
		for (NSFileWrapper *theFile in [[noteFile fileWrappers] allValues]) {
			if ([[[noteFile keyForFileWrapper:theFile] pathExtension] isEqualToString:@"html"]) {
				// pick the html file
				noteFile = theFile;
				break;
			}
		}
		
		// this could be enough, but just for safety we use the above loop to retrieve the html
		//noteFile = [[[noteFile fileWrappers] allValues] objectAtIndex:0];
		
	}
    
	NSNumber *extensionHidden = [[NSUserDefaults standardUserDefaults] objectForKey:@"NSNavLastUserSetHideExtensionButtonState"];
	if (extensionHidden) {
		// if we want to hide the extension we must set up a file attributes dictionary
		NSMutableDictionary *fileAttributes = [NSMutableDictionary dictionaryWithDictionary:[noteFile fileAttributes]];
		[fileAttributes setObject:extensionHidden forKey:NSFileExtensionHidden];
		[noteFile setFileAttributes:fileAttributes];
	}
    
	return [noteFile writeToURL:noteURL
						options:NSFileWrapperWritingAtomic
			originalContentsURL:nil
						  error:NULL];
	
}

- (NSString *)exportNote:(Note *)note toURL:(NSURL *)noteURL asType:(NSString *)typeUTI
{
	
	// set up needed vars
	NSString *type = nil, *ext = nil, *noteName = nil;
	NSWorkspace *workSpace = [NSWorkspace sharedWorkspace];
	
	if (typeUTI  && ![typeUTI isEqualToString:@"Auto"]) {
		
		// find the proper type and extension to pass for export
		if ([workSpace type:typeUTI conformsToType:(NSString *)kUTTypeRTFD]) {
			type = NSRTFDTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:(NSString *)kUTTypeRTF]) {
			type = NSRTFTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:(NSString *)kUTTypeHTML]) {
			type = NSHTMLTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:(NSString *)kUTTypeWebArchive]) {
			type = NSWebArchiveTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:kSimpleTextType]) {
			type = NSMacSimpleTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:kWord97Type]) {
			type = NSDocFormatTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:kWord2007Type]) {
			type = NSOfficeOpenXMLTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:kWord2003XMLType]) {
			type = NSWordMLTextDocumentType;
		} else if ([workSpace type:typeUTI conformsToType:kOpenDocumentTextType]) {
			type = NSOpenDocumentTextDocumentType;
		} else {
			type = NSPlainTextDocumentType;
		}
		
		ext = [[NSWorkspace sharedWorkspace] preferredFilenameExtensionForType:typeUTI];
		
	}
    
	// set up var for data
	NSAttributedString *attributedString = nil;
	
	if (type && [type isEqualToString:NSPlainTextDocumentType]) {
		// get the plain text data into an attributed string
        NSString *noteText = note.noteText;
        if (!noteText) {
            noteText = @"";
        }
		NSData *data = [noteText dataUsingEncoding:self.encodingForExport allowLossyConversion:YES];
        
		if (!data) {
			return nil;
		}
        
		NSMutableDictionary *attributes = [[NSMutableDictionary alloc] initWithCapacity:2];
        attributes[NSDocumentTypeDocumentAttribute] = type;
        attributes[NSCharacterEncodingDocumentAttribute] = [NSNumber numberWithUnsignedLong:self.encodingForExport];
		
		attributedString = [[NSAttributedString alloc] initWithData:data
                                                             options:attributes
                                                  documentAttributes:NULL
                                                               error:NULL];
		
	}
    
	if (!attributedString) {
		// we got no attributed string yet
		// try to get one

		id textData = [note noteTextData];
		
		if ([textData isKindOfClass:[NSAttributedString class]]) {
			// we got one!
			attributedString = (NSAttributedString *)textData;
			if (!type) {
				// we don't have a type explicitly set, so use RTF or RFTD as appropriate
				if ([attributedString containsAttachments]) {
					type = NSRTFDTextDocumentType;
					ext = [workSpace preferredFilenameExtensionForType:(NSString *)kUTTypeRTFD];
				} else {
					type = NSRTFTextDocumentType;
					ext = [workSpace preferredFilenameExtensionForType:(NSString *)kUTTypeRTF];
				}
			}
			
		} else {
			// we got only plain text, let's build it into an attributed string
			attributedString = [[NSAttributedString alloc]
								 initWithString:(NSString *)textData];
			if (!type) {
				// we don't have a type explicitly set, so use TXT
				type = NSPlainTextDocumentType;
				ext = [workSpace preferredFilenameExtensionForType:(NSString *)kUTTypePlainText];
			}
			
		}
		
	}
	
	if (attributedString) {
		// OK we got something to export
		
		NSURL *exportedNoteURL = nil;
		NSFileManager *fileManager = [[NSFileManager alloc] init];
		BOOL isDirectory = NO;
		
		if ([fileManager fileExistsAtPath:[noteURL path] isDirectory:&isDirectory] && isDirectory) {
			
			// get a name for the file
			noteName = note.noteTitle;
			
			// try to avoid overwrite existing files
			if ([fileManager fileExistsAtPath:[[noteURL path] stringByAppendingPathComponent:(ext ? [noteName stringByAppendingPathExtension:ext] : noteName)]]) {
				NSString *tempName;
				NSInteger i = 0;
				do {
					i++;
					tempName = [NSString stringWithFormat:@"%@ %ld", noteName, (long)i];
				} while ([fileManager fileExistsAtPath:[[noteURL path] stringByAppendingPathComponent:(ext ? [tempName stringByAppendingPathExtension:ext] : tempName)]]);
				noteName = tempName;
			}
            
			if (ext) {
				// add the extension if we got one
				noteName = [noteName stringByAppendingPathExtension:ext];
			}
			
			// build an URL for the file
			// replace question mark, why cannnot be done by stringByAddingPercentEscapesUsingEncoding function?
            CFStringRef escapedURL = CFURLCreateStringByAddingPercentEscapes(kCFAllocatorDefault,
                                                                             (CFStringRef)noteName,
                                                                             NULL,
                                                                             CFSTR("?"),
                                                                             kCFStringEncodingUTF8);
            
			exportedNoteURL = [NSURL URLWithString:(__bridge NSString *)escapedURL
                                     relativeToURL:noteURL];
            
            // release the escapedURL
            CFRelease(escapedURL);
            
		} else {
			
			// we already have a valid URL for the file
			noteName = [[noteURL path] lastPathComponent];
			exportedNoteURL = noteURL;
			
		}
		
		if (![self exportString:attributedString
						toURL:exportedNoteURL
					   asType:type]) {
			// some better error handling due here
			NSLog(@"Failed to export note:'%@' to URL: %@", noteName, noteURL);
		}
		
	}
	
	return noteName;
	
}

- (void)exportNotes:(NSArray *)notesToExport toURL:(NSURL *)noteURL exportedFilesNames:(NSMutableArray *)exportedFilesNames
{
	
//	if ([self isDocumentEdited]) {
//		[self saveNote];
//	}

	[self.managedObjectContext save:nil];
    
	if ([notesToExport count] > 15) {
		// use a progress panel thread if exporting more than 15 notes
		NPProgressPanelController *progressPanel = [[NPProgressPanelController alloc] init];
		
		NSDictionary *userDictionary;
		if (exportedFilesNames) {
			userDictionary = [NSDictionary dictionaryWithObjects:[NSArray arrayWithObjects:notesToExport, noteURL, exportedFilesNames, nil]
														 forKeys:[NSArray arrayWithObjects:@"notesToExport", @"noteURL", @"exportedFilesNames", nil]];
		} else {
			userDictionary = [NSDictionary dictionaryWithObjects:[NSArray arrayWithObjects:notesToExport, noteURL, nil]
                                                         forKeys:[NSArray arrayWithObjects:@"notesToExport", @"noteURL", nil]];
		}
		
		[progressPanel runWithWindow:[NSApp mainWindow]
							  target:self
							selector:@selector(exportNotesWithDictionary:)
					  userDictionary:userDictionary];
		
	} else {
		// call the designated method right away on the main thread
		[self exportNotes:notesToExport
					toURL:noteURL
	   exportedFilesNames:exportedFilesNames
		withProgressPanel:nil];
	}
	
}

- (void)exportNotesWithDictionary:(NSDictionary *)exportDictionary
{
	
	// this method is called by the Progress Panel controller thread with a dictionary containing necessary info
	
	NPProgressPanelController *progressPanel = exportDictionary[@"progressPanel"];  // [exportDictionary objectForKey:@"progressPanel"];
	NSArray *notesToExport = exportDictionary[@"notesToExport"];  // [exportDictionary objectForKey:@"notesToExport"];
	NSURL *noteURL = exportDictionary[@"noteURL"];  // [exportDictionary objectForKey:@"noteURL"];
	NSMutableArray *exportedFilesNames = exportDictionary[@"exportedFilesNames"];  // [exportDictionary objectForKey:@"exportedFilesNames"];
	
	// call the designated method
	[self exportNotes:notesToExport
				toURL:noteURL
   exportedFilesNames:exportedFilesNames
	withProgressPanel:progressPanel];
	
}

- (void)exportNotes:(NSArray *)notesToExport
			  toURL:(NSURL *)noteURL
 exportedFilesNames:(NSMutableArray *)exportedFilesNames
  withProgressPanel:(NPProgressPanelController *)progressPanel
{
    
	if (progressPanel) {
		// we have a progress panel to handle
		[progressPanel setWindowTitle:NSLocalizedString(@"Export", @"Export")];
		[progressPanel setMessage:NSLocalizedString(@"Exporting to file:", @"Exporting to file:")];
	}
	
	// vars needed to handle the progress panel
	NSUInteger notesCount = [notesToExport count];
	NSUInteger count = 1;
	
	for (Note *note in notesToExport) {
		
		// call the designated method that will return the name of exported file if successful
		NSString *noteName = [self exportNote:note
                                        toURL:noteURL
                                       asType:self.formatForExport];
		
		if (noteName) {
			// export succeeded
			if (progressPanel) {
				// handle the progress panel
				double delta = (count++*100)/notesCount;
				if (delta > [progressPanel progressBarValue]) {
					// progress bar needs update
					[progressPanel setProgressBarValue:delta];
				}
				[progressPanel setDetails:noteName];
				if ([progressPanel stopped]) {
					// user stopped the export
					//					NSLog(@"Stop executed");
					break;
				}
				
			}
			
			if (exportedFilesNames) {
				// we have an array to fill with file names
				[exportedFilesNames addObject:noteName];
			}
			
		}
		
	}
	
	if (progressPanel) {
		// handle the progress panel
		[progressPanel endProgress];
	}
	
	// reset props that may have been changed in the save panel to default
	self.formatForExport = [[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey];
	self.encodingForExport = [[NSUserDefaults standardUserDefaults] integerForKey:kExportFileEncodingKey];
	
}

#pragma mark - Table View Datasource

// Drag & drop
- (NSDragOperation)tableView:(NSTableView *)aTableView
				validateDrop:(id < NSDraggingInfo >)info
				 proposedRow:(NSInteger)row
	   proposedDropOperation:(NSTableViewDropOperation)operation
{
    
    // get the dragging source
    id dragSource = [info draggingSource];
    if ([dragSource isKindOfClass:[NSTableView class]]) {
        // dragging source is one of our application tables, cast it properly and get its controller
        NPTableManagedObjectsArrayController *sourceController = (NPTableManagedObjectsArrayController *)[(NSTableView *)dragSource dataSource];
        if (sourceController != self) {
            // source comes from another document
  			// accept the drop on a whole table level
			[aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
            return NSDragOperationCopy;
        } else {
            // source is our own table
            // accept row indexes only for duplication
            if ([info draggingSourceOperationMask] != NSDragOperationCopy) {
                return NSDragOperationNone;
            } else {
                // accept the drop on a whole table level
                [aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
                return [info draggingSourceOperationMask];
            }
        }
    } else {
        // must be files, accept the drop on a whole table level
        [aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
        return NSDragOperationCopy;
        
    }

//	NSData *data = [[info draggingPasteboard] dataForType:kRowIndexesDataType];
//	if (data) {
//		
//		// accept row indexes only for duplication
//		if ([info draggingSourceOperationMask] != NSDragOperationCopy) {
//			return NSDragOperationNone;
//		} else {
//			// accept the drop on a whole table level
//			[aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
//			return [info draggingSourceOperationMask];
//		}
//		
//	} else {
//		// must be files, accept the drop on a whole table level
//		[aTableView setDropRow:-1 dropOperation:NSTableViewDropOn];
//		return NSDragOperationCopy;
//        
//	}

}

// Invoked by aTableView when the mouse button is released over a table view that previously decided to allow a drop.
- (BOOL)tableView:(NSTableView *)aTableView acceptDrop:(id < NSDraggingInfo >)info row:(NSInteger)row dropOperation:(NSTableViewDropOperation)operation
{
    
	NSData *data = [[info draggingPasteboard] dataForType:kRowIndexesDataType];
	if (data) {
        
        // get dragged notes indexes
		NSIndexSet *rowIndexes = [NSKeyedUnarchiver unarchiveObjectWithData:data];
        
        // get the dragging source
        id dragSource = [info draggingSource];
        if ([dragSource isKindOfClass:[NSTableView class]]) {
            // dragging source is one of our application tables, cast it properly and get its controller
            NPTableManagedObjectsArrayController *sourceController = (NPTableManagedObjectsArrayController *)[(NSTableView *)dragSource dataSource];
//            if (sourceController != self) {
//                // source comes from another document
            
            // get the dragged notes in an array
            NSArray *draggedNotes = [[sourceController arrangedObjects] objectsAtIndexes:rowIndexes];
            
            // create an array of notes holding the note's name and data
            NSMutableArray *notesArray = [NSMutableArray arrayWithCapacity:[draggedNotes count]];
            for (Note *note in draggedNotes) {
                
                // make a copy of the item
                Note *noteToAdd = [self noteWithNote:note];
                if (noteToAdd) {
                    // add it to the array
                    [notesArray addObject:noteToAdd];
                }
                
            }
            
            // add notes to the controller
            [self addObjects:notesArray];
            
//            } else {
//
//                // duplicate our notes
//                [owner duplicateNotesAtIndexes:rowIndexes];
//                
//            }
            
            return YES;
            
        }
        
	}
    
	NSArray *filePaths = [[info draggingPasteboard] propertyListForType:NSFilenamesPboardType];
	if (filePaths) {
		
		// need to pass an URLs array
		NSMutableArray *URLs = [[NSMutableArray alloc] initWithCapacity:[filePaths count]];
		for (NSString *filePath in filePaths) {
			[URLs addObject:[NSURL fileURLWithPath:filePath]];
		}
		
		[self importNotesAtURLs:URLs];
		
		return YES;
		
	}
	
	return NO;
	
}

// Returns a Boolean value that indicates whether a drag operation is allowed.
- (BOOL)tableView:(NSTableView *)aTableView writeRowsWithIndexes:(NSIndexSet *)rowIndexes toPasteboard:(NSPasteboard *)pboard
{
	
    // declare valid types for our drag
	[pboard declareTypes:@[kRowIndexesDataType, kNotesDataType, NSFilesPromisePboardType] owner:nil];
//	[pboard declareTypes:[NSArray arrayWithObjects:kRowIndexesDataType, NSFilesPromisePboardType, nil] owner:nil];
    
	// we drag the indexes for internal use and the file promises for external
	NSData *data = [NSKeyedArchiver archivedDataWithRootObject:rowIndexes];
	[pboard setData:data forType:kRowIndexesDataType];
    
//    // drag notes objects !!NSMANAGEDOBJECT IS NOT NSCODING CONFORMANT !!
//    data = [NSKeyedArchiver archivedDataWithRootObject:[self.arrangedObjects objectsAtIndexes:rowIndexes]];
//    [pboard setData:data forType:kNotesDataType];
	
	[pboard setPropertyList:[NSArray arrayWithObject:[[NSUserDefaults standardUserDefaults] stringForKey:kExportFileTypeKey]]
					forType:NSFilesPromisePboardType];
	
	return YES;
}

// Returns an array of filenames that represent theindexSet rows for a drag to dropDestination.
- (NSArray *)tableView:(NSTableView *)aTableView namesOfPromisedFilesDroppedAtDestination:(NSURL *)dropDestination forDraggedRowsWithIndexes:(NSIndexSet *)indexSet
{
	
	NSMutableArray *exportedFilesNames = [[NSMutableArray alloc] initWithCapacity:[indexSet count]];
	
	[self exportNotes:[[self arrangedObjects] objectsAtIndexes:indexSet]
                toURL:dropDestination
   exportedFilesNames:exportedFilesNames];
	
	return exportedFilesNames;
	
}

#pragma mark - Table View Delegate

- (void)tableViewColumnDidResize:(NSNotification *)aNotification
{
    
    NSTableView *theTable = aNotification.object;
    NSAssert([theTable isEqualTo:self.tableView], @"The ColumnDidResize notification comes not from our tableView");
    
    NSTableColumn *theColumn = aNotification.userInfo[@"NSTableColumn"];
    NSNumber *oldWidth = aNotification.userInfo[@"NSOldWidth"];
    NSNumber *newWidth = @(theColumn.width);
    
    NSLog(@"Tableview %@ resized column %@. Old size was %@, new size is %@", theTable, theColumn, oldWidth, newWidth);
    
    if ([oldWidth isEqualToNumber:newWidth]) {
        return;
    }
    
    if ([theColumn.identifier isEqual: @"noteCreated"]) {
        [self updateDateFormatter:self.createdDateFormatter forWidth:newWidth.doubleValue];
    }
    if ([theColumn.identifier isEqual: @"noteModified"]) {
        [self updateDateFormatter:self.modifiedDateFormatter forWidth:newWidth.doubleValue];
    }
    
    [self.tableView reloadDataForRowIndexes:[NSIndexSet indexSetWithIndexesInRange:[self.tableView rowsInRect:self.tableView.superview.bounds]]
                              columnIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(1, 2)]];
    
}

- (void)tableView:(NSTableView *)tableView didAddRowView:(NSTableRowView *)rowView forRow:(NSInteger)row
{
    
    NSAssert([tableView isEqualTo:self.tableView], @"The didAddRowView call comes not from our tableView");

    NSInteger index = [tableView columnWithIdentifier:@"noteCreated"];
    NSTableCellView *createdCell = [rowView viewAtColumn:index];
    createdCell.textField.formatter = self.createdDateFormatter;
    index = [tableView columnWithIdentifier:@"noteModified"];
    createdCell = [rowView viewAtColumn:index];
    createdCell.textField.formatter = self.modifiedDateFormatter;
    
}

// NPTableview delegate methods
- (void)deleteSelection
{
    
    if (![self canRemove]) {

        NSBeep();
        if ([self.categoriesController.selection valueForKeyPath:@"categoryName"] == NSMultipleValuesMarker) {
            [NSAlert showSheetModalForWindow:self.tableView.window
                                     message:NSLocalizedString(@"Can't remove notes when more than one category is selected", @"Can't remove notes when more than one category is selected")
                             informativeText:NSLocalizedString(@"Select only one category and try again", @"Select only one category and try again")
                                  alertStyle:NSInformationalAlertStyle
                           cancelButtonTitle:nil
                           otherButtonTitles:@[NSLocalizedString(@"Ok", @"Ok")]
                                   onDismiss:nil
//                                   onDismiss:^(NSInteger buttonIndex) {
//                                       NSLog(@"button pressed %li", (long)buttonIndex);
//                                   }
                                    onCancel:nil];
        }
        return;
        
    }
    
    if ([self.categoriesController categorySelected]) {

		// if a category is selected user have to decide if remove notes from category or delete them from the database
        NSString *selectedCategories = [NSString stringWithFormat:NSLocalizedString(@"Selected categories are: %@", @"Selected categories are"), [self.categoriesController selectedcategoryNames]];
        [NSAlert showSheetModalForWindow:self.tableView.window
                                 message:NSLocalizedString(@"Do you want to delete the selected notes or remove them from the selected categories?", @"Remove Selected from Category Message")
                         informativeText:selectedCategories
                              alertStyle:NSWarningAlertStyle
                       cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
                       otherButtonTitles:@[NSLocalizedString(@"Remove from Category", @"Remove Notes from Category"), NSLocalizedString(@"Delete", @"Delete Notes")]
                               onDismiss:^(NSInteger buttonIndex) {
                                   NSLog(@"button pressed %li", (long)buttonIndex);
                                   
                                   if (buttonIndex == 0) {
 
                                       // remove selected notes from selected categories
                                       
                                       // Undo
                                       NSString *actionName;
                                       if (self.selectedObjects.count == 1) {
                                           actionName = NSLocalizedString(@"Remove note from Category", @"Remove note from Category Undo");
                                       } else {
                                           actionName = NSLocalizedString(@"Remove notes from Category", @"Remove notes from Category Undo");
                                       }
                                       [self.managedObjectContext.undoManager setActionName:actionName];
                                       
                                       // just tell super
                                       [super deleteSelection];
                                       

                                   } else {
                                       
                                       // delete notes from the store
                                       [self deleteNotes:self.selectedObjects];

                                  }
                                   
                               }
                                onCancel:^{
                                    NSLog(@"cancelled");
                                    // do nothing
                                    
                                }];
        
    } else if (!([[NSApp currentEvent] modifierFlags] & NSAlternateKeyMask)) {

        // no category is selected and no option key pressed, so user have to decide if really wants to delete them from the database
        [NSAlert showSheetModalForWindow:self.tableView.window
                                 message:NSLocalizedString(@"Do you want to delete the selected notes?", @"Delete Selected Notes Message")
                         informativeText:nil
                              alertStyle:NSWarningAlertStyle
                       cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel")
                       otherButtonTitles:@[NSLocalizedString(@"Delete", @"Delete Notes")]
                               onDismiss:^(NSInteger buttonIndex) {
                                   NSLog(@"button pressed %li", (long)buttonIndex);
                                   
                                   // delete notes from the store
                                   [self deleteNotes:self.selectedObjects];
                                   
                               }
                                onCancel:^{
                                    NSLog(@"cancelled");
                                    // do nothing
                                    
                                }];

	} else {
		
		// no category is selected and option key pressed, so delete notes without asking
        [self deleteNotes:self.selectedObjects];
		
	}
    
}


@end
