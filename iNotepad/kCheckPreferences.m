
#import "kCheckPreferences.h"

@interface kCheckPreferences ()


+ (BOOL)getConvertedData:(NSString *)data tag:(int)stdTag;

@property (strong, nonatomic) NSString *userName;


@end

@implementation kCheckPreferences

+ (BOOL)savePref:(NSDictionary *)prefDictionary toURL:(NSURL *)URL
{

    // check data
    if ([self checkPref:prefDictionary[@"pref"]]) {
        
        NSData *data = [NSKeyedArchiver archivedDataWithRootObject:prefDictionary];
        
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
    
    NSDictionary *prefDictionary = [NSKeyedUnarchiver unarchiveObjectWithFile:URL.path];
    
    if (prefDictionary) {
        
        if ([[self class] checkPref:prefDictionary[@"pref"]]) {
            
            self.userName = prefDictionary[@"userName"];

            return YES;
            
        }
        
    }
    
    return NO;
    
}

@end
