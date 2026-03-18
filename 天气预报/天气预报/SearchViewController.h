//
//  SearchViewController.h
//  天气预报
//
//  Created by mac on 2025/9/3.
//

#import <UIKit/UIKit.h>

@protocol SearchViewControllerDelegate <NSObject>

- (void)didAddCity:(NSString *)cityName;

@end

@interface SearchViewController : UIViewController

@property (nonatomic, weak) id<SearchViewControllerDelegate> delegate;

@end
