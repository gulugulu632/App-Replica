//
//  StackModel.m
//  计算器仿写
//
//  Created by mac on 2025/10/4.
//

#import "StackModel.h"

@implementation StackModel

-(instancetype)init {
    self = [super init];
    if (self) {
        self.stack = [NSMutableArray array];
    }
    return self;
}

-(void)push:(id)obj {
    [self.stack addObject:obj];
}

-(id)pop {
    if (![self isEmpty]) {
        id obj = [self.stack lastObject];
        [self.stack removeLastObject];
        return obj;
    }
    return nil;
}

-(id)top {
    return [self.stack lastObject];
}

-(BOOL)isEmpty {
    return self.stack.count == 0;
}

@end
