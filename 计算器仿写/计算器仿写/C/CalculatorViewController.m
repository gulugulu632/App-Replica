//
//  CalculatorViewController.m
//  计算器仿写
//
//  Created by mac on 2025/9/15.
//

#import "CalculatorViewController.h"
#import "CalculatorView.h"
#import "CalculatorModel.h"
#import "Masonry.h"

@interface CalculatorViewController ()

@property(nonatomic, strong) CalculatorView *calcView;
@property(nonatomic, strong) UILabel *label;
@property(nonatomic, strong) CalculatorModel *model;
@property(nonatomic, strong) NSMutableString *input;
@property(nonatomic, assign) BOOL isResult;

@end

@implementation CalculatorViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.calcView = [[CalculatorView alloc] initWithFrame:self.view.bounds];
    [self.view addSubview:self.calcView];
    
    self.model = [[CalculatorModel alloc] init];
    self.input = [NSMutableString string];
    
    self.label = [[UILabel alloc] init];
    self.label.textColor = [UIColor whiteColor];
    self.label.font = [UIFont systemFontOfSize:90];
    self.label.textAlignment = NSTextAlignmentRight;
    self.label.text = @"0";
    
    self.label.adjustsFontSizeToFitWidth = YES;
    self.label.minimumScaleFactor = 0.3;//最小缩放比例（默认0）
    self.label.numberOfLines = 1;
    self.label.lineBreakMode = NSLineBreakByClipping;
    
    [self.view addSubview:self.label];
    [self.label mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.view).offset(250);
            make.left.equalTo(self.view).offset(32);
            make.right.equalTo(self.view).offset(-32);
            make.height.mas_equalTo(90);
    }];
    
    for (UIButton *btn in self.calcView.btnArray) {
        [btn addTarget:self action:@selector(pressBtn:) forControlEvents:UIControlEventTouchUpInside];
    }
}

-(void)pressBtn:(UIButton*)btn {
    NSString *title = btn.titleLabel.text;
    
    if ([self.label.text isEqualToString:@"错误"]) {
        if (![title isEqualToString:@"AC"]) {
            [self.input setString:@""];
            self.label.text = @"0";
            self.isResult = NO;
        }
    }
    if (self.input.length == 0) {
        NSCharacterSet *digitSet = [NSCharacterSet decimalDigitCharacterSet];
        if (![title isEqualToString:@"("] && ![title isEqualToString:@"-"] && ![digitSet characterIsMember:[title characterAtIndex:0]]) {
            return;
        }
    }
    if ([title isEqualToString:@"AC"]) {
        [self.input setString:@""];
        self.label.text = @"0";
        self.isResult = NO;
        return;
    }
    if ([title isEqualToString:@"="]) {
        NSString *str = [self.input copy];
        NSString *result = [self.model evaluateResult:str];
        [self.input setString:result];
        self.label.text = result;
        self.isResult = YES;
        return;
    }
    //if (self.input.length < 9) {
        if (self.isResult) {
            if (![title isEqualToString:@"+"] && ![title isEqualToString:@"_"] && ![title isEqualToString:@"×"] &&![title isEqualToString:@"÷"]) {
                [self.input setString:@""];
            }
            self.isResult = NO;
        }
        if ([title isEqualToString:@"."]) {
            NSCharacterSet *operators = [NSCharacterSet characterSetWithCharactersInString:@"+-*/"];
            NSRange lastRange = [self.input rangeOfCharacterFromSet:operators options:NSBackwardsSearch];//从后往前倒着查
            NSString *number;
            if (lastRange.location != NSNotFound) {
                number = [self.input substringFromIndex:lastRange.location];
            } else {
                number =  self.input;
            }
            if ([number containsString:@"."]) {
                return;
            }
            [self.input appendString:@"."];
            self.label.text = self.input;
            return;
        }
        if ([title isEqualToString:@"×"]) {
            title = @"*";
            [self.input appendString:title];
            self.label.text = self.input;
        } else if ([title isEqualToString:@"÷"]) {
            title = @"/";
            [self.input appendString:title];
            self.label.text = self.input;
        } else {
            [self.input appendString:title];
            self.label.text = self.input;
        }
//    }
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
