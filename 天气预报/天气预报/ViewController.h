//
//  ViewController.h
//  天气预报
//
//  Created by mac on 2025/7/26.
//

#import <UIKit/UIKit.h>

@interface ViewController : UIViewController

@end

//这里区分一下代码中两种网络请求的方法:
//自定义NSURLSession的所有回调在主线程进行，不需要额外回到主线程
//- (void)loadWeatherForCity:(NSString *)cityName {
//    NSLog(@"开始啦");
//    self.currentCityName = cityName;
//    //做URL编码
//    NSString *location = [cityName stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
//    //查城市ID
//    NSString *cityURLString = [NSString stringWithFormat:@"https://geoapi.qweather.com/v2/city/lookup?location=%@&key=3344bfece6c74eaa911a5f857c30df82", location];
//    //创建NSURL对象
//    NSURL *cityURL = [NSURL URLWithString:cityURLString];
//    //创建请求对象
//    NSURLRequest *cityRequest = [NSURLRequest requestWithURL:cityURL];
//    //创建NSURLSession会话
//    NSURLSessionConfiguration *config = [NSURLSessionConfiguration defaultSessionConfiguration];
//    //协议方法在主线程中执行
//    //UI更新必须在主线程
//    NSURLSession *session = [NSURLSession sessionWithConfiguration:config delegate:nil delegateQueue:[NSOperationQueue mainQueue]];
//    //根据会话创建请求任务
//    NSURLSessionDataTask *cityTask = [session dataTaskWithRequest:cityRequest completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
//        if (!error) {
//            //解析JSON数据获取城市ID
//            NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
//            NSArray *locations = json[@"location"];
//            if (locations.count > 0) {
//                NSString *cityId = locations[0][@"id"];
//                [self requestWeatherWithCityId:cityId cityName:cityName];
//            }
//        }
//    }];
//    [cityTask resume];
//}

//使用共享会话，也就是NSURLSession的单例，回调不在主线程，必须手动回到主线程
//- (void)requestDaily:(NSString *)cityId {
//    NSString *urlString = [NSString stringWithFormat:@"https://devapi.qweather.com/v7/weather/7d?location=%@&key=3344bfece6c74eaa911a5f857c30df82", cityId];
//    NSURL *url = [NSURL URLWithString:urlString];
//    //单例
//    NSURLSession *session = [NSURLSession sharedSession];
//    NSURLSessionDataTask *task = [session dataTaskWithURL:url completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
//        if (!error && data) {
//            NSDictionary *dictJson = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
//            self.dailyForecast = dictJson[@"daily"];
//            dispatch_async(dispatch_get_main_queue(), ^{
//                [self.tableView reloadData];
//            });
//        }
//    }];
//    [task resume];
//}
