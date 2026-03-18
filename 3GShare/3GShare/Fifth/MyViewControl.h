//
//  MyViewControl.h
//  3GShare
//
//  Created by mac on 2025/7/21.
//

#import <UIKit/UIKit.h>
#import "InformationViewController.h"


@interface MyViewControl : UIViewController

@property(nonatomic, strong) InformationViewController *informationVC;
@property(nonatomic, strong) NSMutableArray<NSNumber *> *followStatus;

@end

