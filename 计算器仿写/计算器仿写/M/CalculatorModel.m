//
//  CalculatorModel.m
//  计算器仿写
//
//  Created by mac on 2025/10/4.
//

#import "CalculatorModel.h"
#import "StackModel.h"

@implementation CalculatorModel

-(int)priorityOfOperator:(NSString*)input {
    if ([input isEqualToString:@"("]) {
        return 0;
    }
    if ([input isEqualToString:@"+"] || [input isEqualToString:@"-"]) {
        return 1;
    }
    if ([input isEqualToString:@"*"] || [input isEqualToString:@"/"]) {
        return 2;
    }
    return -1;
}

-(BOOL)isTheta:(NSString*)token {
    return [@[@"+", @"-", @"*", @"/", @"(", @")"] containsObject:token];
}

-(NSArray*)tokenize:(NSString*)input {
    NSMutableArray *tokens = [NSMutableArray array];
    NSMutableString *numberBuffer = [NSMutableString string];
    for (int i = 0; i < input.length; i++) {
        unichar ch = [input characterAtIndex:i];
        NSString *chStr = [NSString stringWithFormat:@"%c", ch];
        BOOL isNegative = NO;
        if (ch == '-') {
            if (i == 0) {
                isNegative = YES;
            } else {
                unichar preChar = [input characterAtIndex:i - 1];
                if ([self isTheta:[NSString stringWithFormat:@"%c", preChar]] && preChar != ')') {
                    isNegative = YES;
                }
            }
        }
        
        if (isdigit(ch) || ch == '.' || isNegative) {
            [numberBuffer appendString:chStr];
        } else {
            if (numberBuffer.length > 0) {
                [tokens addObject:[numberBuffer copy]];
                [numberBuffer setString:@""];
            }
            if (ch != ' ' && ch != '=') {
                [tokens addObject:chStr];
            }
        }
    }
    if (numberBuffer.length > 0) {
        [tokens addObject:[numberBuffer copy]];
    }
    return tokens;
}

-(NSArray*)infixToPostfix:(NSArray*)tokens {
    NSMutableArray *output = [NSMutableArray array];
    StackModel *model = [[StackModel alloc] init];
    for (NSString *token in tokens) {
        if (token.length == 0) {
            continue;
        }
        if (![self isTheta:token]) {
            [output addObject:token];
        } else {
            if ([token isEqualToString:@"("]) {
                [model push:token];
            } else if ([token isEqualToString:@")"]) {
                while (![[model top] isEqualToString:@"("]) {
                    [output addObject:[model pop]];
                }
                [model pop];
            } else {
                while (![model isEmpty] && [self priorityOfOperator:[model top]] >= [self priorityOfOperator:token]) {
                    [output addObject:[model pop]];
                }
                [model push:token];
            }
        }
    }
    while (![model isEmpty]) {
        [output addObject:[model pop]];
    }
    return output;
}

-(double)evaluatePostfix:(NSArray*)tokens {
    StackModel *model = [[StackModel alloc] init];
    for (NSString *token in tokens) {
        if (![self isTheta:token]) {
            [model push:@(token.doubleValue)];
        } else {
            double a = [[model pop] doubleValue];
            double b = [[model pop] doubleValue];
            double result = 0;
            if ([token isEqualToString:@"+"]) {
                result = b + a;
            } else if ([token isEqualToString:@"-"]) {
                result = b - a;
            } else if ([token isEqualToString:@"*"]) {
                result = b * a;
            } else if ([token isEqualToString:@"/"]) {
                if (a == 0) {
                    return NAN;
                }
                result = b / a;
            }
            [model push:@(result)];
        }
    }
    return [[model pop] doubleValue];
}

-(BOOL)isValidInput:(NSArray*)tokens {
    NSString *preToken = nil;
    int leftBrackets = 0;
    
    for (int i = 0; i < tokens.count; i++) {
            NSString *token = tokens[i];
        if ([self isTheta:preToken] && [self isTheta:token] && ![preToken isEqualToString:@")"] && ![token isEqualToString:@"("] && ![token isEqualToString:@"-"]) {
            return NO;
        }
        //hasPrefix：以什么开头
        if ([token hasPrefix:@"-"] && ![token isEqualToString:@"-"]) {
            if (i == 0) {
                
            } else if ([preToken isEqualToString:@"("]) {
                
            } else {
                if (!(i > 1 && [tokens[i - 2] isEqualToString:@"("] && [preToken isEqualToString:@"-"])) {
                    return NO;
                }
            }
        }
        if ([token isEqualToString:@"("]) {
            leftBrackets++;
        } else if ([token isEqualToString:@")"]) {
            leftBrackets--;
            if (leftBrackets < 0) {
                return NO;
            }
        } else {
            if ([token componentsSeparatedByString:@"."].count > 2) {
                return NO;
            }
        }
        preToken = token;
    }
    if ([self isTheta:preToken] && ![preToken isEqualToString:@")"]) {
        return NO;
    }
    return leftBrackets == 0;
}

-(NSString *)evaluateResult:(NSString *)input {
    input = [input stringByReplacingOccurrencesOfString:@"=" withString:@""];
    NSArray *tokens = [self tokenize:input];
    
    if (![self isValidInput:tokens]) {
        return @"错误";
    }
    
    NSArray *postfix = [self infixToPostfix:tokens];
    double result = [self evaluatePostfix:postfix];
    if (isnan(result)) {
        return @"错误";
    } else {
        if (floor(result) == result) {
            return [NSString stringWithFormat:@"%.0f", result];
        } else {
            //四舍五入到8位
            double roundedResult = round(result * 1e8) / 1e8;
                NSString *formatted = [NSString stringWithFormat:@"%.8f", roundedResult];
                while ([formatted containsString:@"."] && [formatted hasSuffix:@"0"]) {
                    formatted = [formatted substringToIndex:formatted.length - 1];
                }
                if ([formatted hasSuffix:@"."]) {
                    formatted = [formatted substringToIndex:formatted.length - 1];
                }
                return formatted;
        }
    }
}

@end
