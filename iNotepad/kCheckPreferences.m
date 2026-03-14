
#import "kCheckPreferences.h"

@interface kCheckPreferences ()


+ (BOOL)getConvertedData:(NSString *)data tag:(int)stdTag;

@property (strong, nonatomic) NSString *userName;


@end

@implementation kCheckPreferences

+ (BOOL)savePref:(NSDictionary *)prefDictionary toURL:(NSURL *)URL
{

    // check data
    if ([self checkPref:prefDictionary[kPref]]) {
        
        NSError __autoreleasing *error = nil;
        NSData *data = [NSKeyedArchiver archivedDataWithRootObject:prefDictionary
                                             requiringSecureCoding:YES
                                                             error:&error];
        if (error) {
            NSLog(@"failed saving preferences: %@", error);
            return false;
        }
        if ([data writeToURL:URL atomically:YES]) {
            
            [URL setResourceValue:@(YES)
                           forKey:NSURLIsHiddenKey
                            error:nil];
            
            return YES;
            
        }
        
    }
    
    return NO;
    
}


+ (BOOL)checkPref:(NSString *)preferences	//check if code is correct
{
    
    if (!preferences) {
        // string must not be nil
        return NO;
    }
    
	NSMutableString			*temp;
	
	temp = [NSMutableString stringWithString:preferences];

	[temp replaceOccurrencesOfString:@"-" withString:@"" options:NSLiteralSearch range:NSMakeRange(0,[temp length]-1)]; //elimino i "-"
	[temp replaceOccurrencesOfString:@" " withString:@"" options:NSLiteralSearch range:NSMakeRange(0,[temp length]-1)]; //elimino gli spazi
	
	// obfuscated string = 1234567890123
	NSMutableString *fakeRegistrationCode = [NSMutableString stringWithString:@"1"];
	[fakeRegistrationCode appendString:@"2"];
	[fakeRegistrationCode appendString:@"3"];
	[fakeRegistrationCode appendString:@"4"];
	[fakeRegistrationCode appendString:@"5"];
	[fakeRegistrationCode appendString:@"6"];
	[fakeRegistrationCode appendString:@"7"];
	[fakeRegistrationCode appendString:@"8"];
	[fakeRegistrationCode appendString:@"9"];
	[fakeRegistrationCode appendString:@"0"];
	[fakeRegistrationCode appendString:@"1"];
	[fakeRegistrationCode appendString:@"2"];
	[fakeRegistrationCode appendString:@"3"];
	
	if([self getConvertedData:fakeRegistrationCode tag:APP_TAG])
		//application cracked
		return NO;
	
	// obfuscated string = 0000109999999
	NSMutableString *diagRegistrationCode = [NSMutableString stringWithString:@"0"];
	[diagRegistrationCode appendString:@"0"];
	[diagRegistrationCode appendString:@"0"];
	[diagRegistrationCode appendString:@"0"];
	[diagRegistrationCode appendString:@"1"];
	[diagRegistrationCode appendString:@"0"];
	[diagRegistrationCode appendString:@"9"];
	[diagRegistrationCode appendString:@"9"];
	[diagRegistrationCode appendString:@"9"];
	[diagRegistrationCode appendString:@"9"];
	[diagRegistrationCode appendString:@"9"];
	[diagRegistrationCode appendString:@"9"];
	[diagRegistrationCode appendString:@"9"];
	
	
	if(![self getConvertedData:diagRegistrationCode tag:TEST_TAG])
		//application cracked
		return NO;
		
	// negative and positive tests passed
	// now try to validate the registration code provided by the user
	// but avoid to accept the diagnostic code as valid
	
	if([temp intValue] == [diagRegistrationCode intValue])
		return NO;
	
	return [self getConvertedData:temp tag:APP_TAG];
}

+ (BOOL)getConvertedData:(NSString *)data tag:(int)stdTag
{
	const char			*codeChar;
	char				*first5;
	char				*last8;
	int					i,j;
	int					calc,index;
	

	if([data length] != 13)
		return NO;
	codeChar = [data cStringUsingEncoding:4];
	
	first5 = (char *)malloc(sizeof(char)*(5+1));	
	last8 = (char *)malloc(sizeof(char)*(8+1));
	
	for(i=0;i<5;i++)						//prendo i primi 5 char
		first5[i] = codeChar[i];
	first5[i] = '\0';
	
	for(i=5,j=0;i<13;i++,j++)				//prendo i rimanenti 8 char
		last8[j] = codeChar[i];
	last8[j] = '\0';
	
	index = atoi(first5);	//traduco la stringa in int
	calc = atoi(last8);		//traduco la stringa in int
	calc += index;
	calc = index ^ calc;	//xor
	
	free(first5);
	free(last8);
	if(calc == stdTag+index)
		return YES;	//code is correct
	else
		return NO;	//code incorrect
	
}

- (BOOL)checkPrefAtURL:(NSURL *)URL
{
    
    NSDictionary *prefDictionary;
    
    if (@available(macOS 11.0, *)) {
        prefDictionary = [NSKeyedUnarchiver unarchivedDictionaryWithKeysOfClasses: [NSSet setWithObject:NSString.class]
                                                                 objectsOfClasses:[NSSet setWithObject:NSString.class]
                                                                         fromData:[[NSData alloc] initWithContentsOfURL:URL]
                                                                            error:nil];
    } else {
        // Fallback on earlier versions
        prefDictionary = [NSKeyedUnarchiver unarchivedObjectOfClasses:[NSSet setWithArray:@[NSDictionary.class, NSString.class]]
                                                             fromData:[[NSData alloc] initWithContentsOfURL:URL]
                                                                error:nil];
    }
        
        //    [NSKeyedUnarchiver unarchiveObjectWithFile:URL.path];
        
    if (prefDictionary) {
        
        if ([[self class] checkPref:prefDictionary[kPref]]) {
            
            self.userName = prefDictionary[kUserName];
            
            return YES;
            
        }
            
    }
    
    return NO;
    
}

@end

@implementation Paddle (NPPaddle)

+ (instancetype)NPSharedInstance
{
    return [self sharedInstanceWithVendorID:@"28973"
                                     apiKey:@"bb655ae0fb005f95859daad1b4a70a6d"
                                  productID:@"523760"
                              configuration:[self NPPadConfiguration]
                                   delegate:nil];
}

+ (PADProductConfiguration *)NPPadConfiguration
{
    PADProductConfiguration *padConfiguration = [[PADProductConfiguration alloc] init];
    padConfiguration.productName = @"iNotepad";
    padConfiguration.vendorName = @"Apimac";
    padConfiguration.trialType = PADProductTrialTimeLimited;
    padConfiguration.trialLength = @(0);
    
    return padConfiguration;
}

+ (PADProduct *)NPPadProduct
{
    PADProduct *product = [[PADProduct alloc] initWithProductID:@"523760"
                                                    productType:PADProductTypeSDKProduct
                                                  configuration:[self NPPadConfiguration]];
    
    product.willContinueAtTrialEnd = YES;

    return product;
}

@end
