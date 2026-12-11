//
//  AccentVariants.hpp
//  AppealingCompose
//
//  Letters shown in the press and hold popup. Same variants macOS offers on the U.S. layout,
//  the uppercase versions are derived from the lowercase ones.
//

#ifndef AccentVariants_hpp
#define AccentVariants_hpp

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

inline NSDictionary<NSString *, NSArray<NSString *> *> *AccentVariants(void) {
    static NSDictionary<NSString *, NSArray<NSString *> *> *variants;
    static dispatch_once_t once;

    dispatch_once(&once, ^{
        NSDictionary<NSString *, NSArray<NSString *> *> *lower = @{
            @"a": @[@"à", @"á", @"â", @"ä", @"ǎ", @"æ", @"ã", @"å", @"ā"],
            @"c": @[@"ç", @"ć", @"č"],
            @"e": @[@"è", @"é", @"ê", @"ë", @"ē", @"ė", @"ę"],
            @"i": @[@"î", @"ï", @"í", @"ī", @"į", @"ì"],
            @"l": @[@"ł"],
            @"n": @[@"ñ", @"ń"],
            @"o": @[@"ô", @"ö", @"ò", @"ó", @"œ", @"ø", @"ō", @"õ"],
            @"s": @[@"ß", @"ś", @"š"],
            @"u": @[@"û", @"ü", @"ù", @"ú", @"ū"],
            @"y": @[@"ÿ"],
            @"z": @[@"ž", @"ź", @"ż"],
        };

        NSMutableDictionary<NSString *, NSArray<NSString *> *> *all = [lower mutableCopy];
        for (NSString *letter in lower) {
            NSMutableArray<NSString *> *upper = [NSMutableArray array];
            for (NSString *variant in lower[letter]) {
                // skips the ones without a single character uppercase (ß -> SS)
                NSString *upperVariant = variant.uppercaseString;
                if (upperVariant.length == 1 && ![upperVariant isEqualToString:variant]) {
                    [upper addObject:upperVariant];
                }
            }
            if (upper.count > 0) {
                all[letter.uppercaseString] = upper;
            }
        }
        variants = all;
    });

    return variants;
}

NS_ASSUME_NONNULL_END

#endif /* AccentVariants_hpp */
