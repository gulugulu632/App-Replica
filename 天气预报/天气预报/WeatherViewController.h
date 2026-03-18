//
//  WeatherViewController.h
//  天气预报
//
//  Created by mac on 2025/8/23.
//

#import <UIKit/UIKit.h>

@interface WeatherViewController : UIViewController<UITableViewDelegate, UITableViewDataSource>

@property(nonatomic, copy) NSString *cityName;
@property(nonatomic, strong) UIButton *addBtn;
 
@end
