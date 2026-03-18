//
//  StackModel.h
//  计算器仿写
//
//  Created by mac on 2025/10/4.
//

#import <Foundation/Foundation.h>

@interface StackModel : NSObject

@property(nonatomic, strong) NSMutableArray *stack;

-(instancetype)init;
-(void)push:(id)obj;
-(id)pop;
-(id)top;
-(BOOL)isEmpty;

@end
