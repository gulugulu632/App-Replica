//
//  WeatherPageViewController.h
//  天气预报
//
//  Created by mac on 2025/9/3.
//

#import <UIKit/UIKit.h>

@interface WeatherPageViewController : UIViewController <UIScrollViewDelegate>

@property (nonatomic, strong) NSArray *cities;
@property (nonatomic, assign) NSInteger currentIndex;

@end
