
#import <Cocoa/Cocoa.h>
#import <string.h>
#import "Paddle/Paddle.h"

#define APP_TAG			65847636 // iNotepad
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

// Paddle helper
@interface Paddle (NPPaddle)
+ (instancetype)NPSharedInstance;
+ (PADProductConfiguration *)NPPadConfiguration;
+ (PADProduct *)NPPadProduct;
@end
