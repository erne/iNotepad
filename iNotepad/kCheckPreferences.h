
#import <Cocoa/Cocoa.h>
#import <string.h>

#define APP_TAG			65847626 // iNotepad
#define TEST_TAG		10000000

@interface kCheckPreferences : NSObject {

//	NSMutableString			*fakeRegistrationCode;
//	NSMutableString			*diagRegistrationCode;
	
}

+ (BOOL)checkPref:(NSString *)preferences;
+ (BOOL)savePref:(NSDictionary *)prefDictionary toURL:(NSURL *)URL;

- (BOOL)checkPrefAtURL:(NSURL *)URL;

@property (readonly) NSString *userName;

@end
