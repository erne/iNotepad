
#import <Cocoa/Cocoa.h>
#import <string.h>

#define APP_TAG			60610087
#define TEST_TAG		10000000

@interface kCheckPreferences : NSObject {

	NSMutableString			*fakeRegistrationCode;
	NSMutableString			*diagRegistrationCode;
	
}

- (BOOL)getConvertedData:(NSString *)data tag:(int)stdTag;
- (BOOL)checkPref:(NSString *)preferences;

@end
