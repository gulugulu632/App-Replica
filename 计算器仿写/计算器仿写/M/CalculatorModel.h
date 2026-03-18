//
//  CalculatorModel.h
//  计算器仿写
//
//  Created by mac on 2025/10/4.
//

#import <Foundation/Foundation.h>

@interface CalculatorModel : NSObject

-(BOOL)isTheta:(NSString*)token;
-(NSString*)evaluateResult:(NSString*)input;

@end
