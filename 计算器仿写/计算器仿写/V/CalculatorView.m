//
//  CalculatorView.m
//  计算器仿写
//
//  Created by mac on 2025/9/14.
//

#import "CalculatorView.h"
#import "Masonry.h"

@implementation CalculatorView

-(instancetype) initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor blackColor];
        CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
        
        NSArray *titles = @[@"AC", @"(", @")", @"÷", @"7", @"8", @"9", @"×", @"4", @"5", @"6", @"-", @"1", @"2", @"3", @"+", @"0", @"0", @".", @"="];
        self.btnArray = [NSMutableArray array];
        
        for (int i = 0; i < 4; i++) {
            for (int j = 0; j < 5; j++) {
                
                int count = j * 4 + i;
                
                if (count >= titles.count) {
                    break;
                }
                
                UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
                [self addSubview:btn];
                
                if (i == 0 && j == 4) {
                    [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                        make.left.equalTo(self).with.offset(20 + i * ((screenWidth - 100) / 4 + 20));
                        make.top.equalTo(self).with.offset(350 + j * ((screenWidth - 100) / 4 + 20));
                        make.width.mas_equalTo((screenWidth - 60) / 2);
                        make.height.mas_equalTo((screenWidth - 100) / 4);
                    }];
                } else if (i == 1 && j == 4) {
                    
                } else {
                    [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                        make.left.equalTo(self).with.offset(20 + i * ((screenWidth - 100) / 4 + 20));
                        make.top.equalTo(self).with.offset(350 + j * ((screenWidth - 100) / 4 + 20));
                        make.width.mas_equalTo((screenWidth - 100) / 4);
                        make.height.mas_equalTo((screenWidth - 100) / 4);
                    }];
                }
                
                if (i == 3) {
                    btn.backgroundColor = [UIColor colorWithRed:0.9 green:0.58 blue:0.0 alpha:1.0];
                    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
                } else if (i != 3 && j != 0){
                    btn.backgroundColor = [UIColor colorWithWhite:0.15 alpha:1];
                    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
                } else {
                    btn.backgroundColor = [UIColor lightGrayColor];
                    [btn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
                }
                
                if (i == 0 && j == 4) {
                    btn.layer.cornerRadius = (screenWidth - 100) / 8;
                    btn.layer.masksToBounds = YES;
                    btn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
                    //btn.titleEdgeInsets = UIEdgeInsetsMake(0, (screenWidth - 100) / 8, 0, 0);
                    //按钮配置对象，文字设置全部在配置里
                    UIButtonConfiguration *config = [UIButtonConfiguration plainButtonConfiguration];
                    config.contentInsets = NSDirectionalEdgeInsetsMake(0, (screenWidth - 100) / 8, 0, 0);
                    NSDictionary *arts = @{NSFontAttributeName:[UIFont boldSystemFontOfSize:32], NSForegroundColorAttributeName:UIColor.whiteColor};
                    NSAttributedString *artsTitle = [[NSAttributedString alloc] initWithString:titles[count] attributes:arts];
                    config.attributedTitle = artsTitle;
                    btn.configuration = config;
                } else {
                    [btn setTitle:titles[count] forState:UIControlStateNormal];
                    btn.titleLabel.font = [UIFont boldSystemFontOfSize:32];
                    btn.layer.cornerRadius = (screenWidth - 100) / 8;
                    btn.layer.masksToBounds = YES;
                }
                
                [self.btnArray addObject:btn];
            }
        }
    }
    return self;
}

@end
