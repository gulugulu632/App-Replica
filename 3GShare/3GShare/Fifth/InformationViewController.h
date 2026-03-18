//
//  InformationViewController.h
//  3GShare
//
//  Created by mac on 2025/7/24.
//

#import <UIKit/UIKit.h>
#import "FollowViewController.h"

@interface InformationViewController : UIViewController

@property(nonatomic, strong) FollowViewController *followVC;
@property(nonatomic, strong) NSMutableArray<NSNumber *> *followStatus;

@end
