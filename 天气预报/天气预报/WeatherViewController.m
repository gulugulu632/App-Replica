//
//  WeatherViewController.m
//  天气预报
//
//  Created by mac on 2025/8/23.
//

#import "WeatherViewController.h"

@interface WeatherViewController ()<UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSDictionary *currentWeather;
@property (nonatomic, strong) NSArray *hourlyForecast;
@property (nonatomic, strong) NSArray *dailyForecast;
@property (nonatomic, strong) UILabel *temperatureLabel;
@property (nonatomic, strong) UILabel *weatherLabel;
@property (nonatomic, strong) UILabel *cityLabel;

@end

@implementation WeatherViewController

-(void)viewDidLoad {
    [super viewDidLoad];
    NSLog(@"详情");
    self.navigationController.navigationBarHidden = YES;
    
    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStylePlain];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.showsVerticalScrollIndicator = NO;
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"Cell"];
    [self.view addSubview:self.tableView];
    
    self.addBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    self.addBtn.frame = CGRectMake([UIScreen mainScreen].bounds.size.width - 50, 30, 30, 30);
    [self.addBtn setTitle:@"添加" forState:UIControlStateNormal];
    [self.addBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [self.addBtn addTarget:self action:@selector(pressAdd) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.addBtn];
    
    [self setupTableViewBackgroundWithWeather:nil];
    
    UIView *headerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 200)];
    self.cityLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 40, self.view.bounds.size.width, 30)];
    self.cityLabel.textAlignment = NSTextAlignmentCenter;
    self.cityLabel.font = [UIFont systemFontOfSize:32 weight:UIFontWeightMedium];
    self.cityLabel.textColor = [UIColor whiteColor];
    [headerView addSubview:self.cityLabel];
    
    self.temperatureLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 80, self.view.bounds.size.width, 60)];
    self.temperatureLabel.textAlignment = NSTextAlignmentCenter;
    self.temperatureLabel.font = [UIFont systemFontOfSize:64 weight:UIFontWeightThin];
    self.temperatureLabel.textColor = [UIColor whiteColor];
    [headerView addSubview:self.temperatureLabel];
    
    self.weatherLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 150, self.view.bounds.size.width, 24)];
    self.weatherLabel.textAlignment = NSTextAlignmentCenter;
    self.weatherLabel.font = [UIFont systemFontOfSize:20 weight:UIFontWeightMedium];
    self.weatherLabel.textColor = [UIColor whiteColor];
    [headerView addSubview:self.weatherLabel];
    
    self.tableView.tableHeaderView = headerView;
    
    [self loadWeatherDetail];
}

- (void)setupTableViewBackgroundWithWeather:(NSString *)weather {
    if (self.tableView.backgroundView) {
        [self.tableView.backgroundView removeFromSuperview];
        self.tableView.backgroundView = nil;
    }
    
    UIImageView *bgImageView = [[UIImageView alloc] initWithFrame:self.tableView.bounds];
    bgImageView.contentMode = UIViewContentModeScaleAspectFill;
    bgImageView.clipsToBounds = YES;
    
    if (weather && [weather containsString:@"晴"]) {
        bgImageView.image = [UIImage imageNamed:@"晴.jpg"];
    } else if (weather && [weather containsString:@"雨"]) {
        bgImageView.image = [UIImage imageNamed:@"雨.jpg"];
    } else if (weather && [weather containsString:@"雪"]) {
        bgImageView.image = [UIImage imageNamed:@"雪.jpg"];
    } else if (weather && ([weather containsString:@"云"] || [weather containsString:@"阴"])) {
        bgImageView.image = [UIImage imageNamed:@"云.jpg"];
    } else {
        bgImageView.backgroundColor = [UIColor colorWithRed:0.1 green:0.1 blue:0.1 alpha:1.0];
    }
    
    UIView *container = [[UIView alloc] initWithFrame:self.tableView.bounds];
    
    UIBlurEffect *blurEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleDark];
    UIVisualEffectView *blurEffectView = [[UIVisualEffectView alloc] initWithEffect:blurEffect];
    blurEffectView.frame = container.bounds;
    blurEffectView.alpha = 0.3;
    
    [container addSubview:bgImageView];
    [container addSubview:blurEffectView];
    
    self.tableView.backgroundView = container;
    self.tableView.backgroundColor = [UIColor clearColor];
}

-(void)pressAdd {
    NSLog(@"12312312847892374893275489327583");
    [[NSNotificationCenter defaultCenter] postNotificationName:@"ShouldPopToRootNotification" object:nil];
    [self dismissViewControllerAnimated:YES completion:nil];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"AddNewCityNotification" object:nil userInfo:@{@"cityName": self.cityName}];
}

- (void)loadWeatherDetail {
    self.cityLabel.text = self.cityName;
    NSString *location = [self.cityName stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    NSString *cityURLString = [NSString stringWithFormat:@"https://geoapi.qweather.com/v2/city/lookup?location=%@&key=3344bfece6c74eaa911a5f857c30df82", location];
    NSURL *cityURL = [NSURL URLWithString:cityURLString];
    NSURLRequest *cityRequest = [NSURLRequest requestWithURL:cityURL];
    NSURLSessionConfiguration *config = [NSURLSessionConfiguration defaultSessionConfiguration];
    NSURLSession *session = [NSURLSession sessionWithConfiguration:config delegate:nil delegateQueue:[NSOperationQueue mainQueue]];
    NSURLSessionDataTask *cityTask = [session dataTaskWithRequest:cityRequest completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        if (!error) {
            NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            NSArray *locations = json[@"location"];
            if (locations.count > 0) {
                NSString *cityId = locations[0][@"id"];
                [self requestWeather:cityId];
                [self requestHourly:cityId];
                [self requestDaily:cityId];
            }
        }
    }];
    [cityTask resume];
}

- (void)requestWeather:(NSString *)cityId {
    NSString *urlString = [NSString stringWithFormat:@"https://devapi.qweather.com/v7/weather/now?location=%@&key=3344bfece6c74eaa911a5f857c30df82", cityId];
    NSURL *url = [NSURL URLWithString:urlString];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    NSURLSessionConfiguration *config = [NSURLSessionConfiguration defaultSessionConfiguration];
    NSURLSession *session = [NSURLSession sessionWithConfiguration:config delegate:nil delegateQueue:[NSOperationQueue mainQueue]];
    NSURLSessionDataTask *task = [session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        if (!error) {
            NSDictionary *dictJson = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            self.currentWeather = dictJson[@"now"];
            
            dispatch_async(dispatch_get_main_queue(), ^{
                self.temperatureLabel.text = [NSString stringWithFormat:@"%@°", self.currentWeather[@"temp"]];
                self.weatherLabel.text = self.currentWeather[@"text"];
                
                [self setupTableViewBackgroundWithWeather:self.currentWeather[@"text"]];
                
                [self.tableView reloadData];
            });
        } else {
            NSLog(@"天气请求失败: %@", error.localizedDescription);
        }
    }];
    [task resume];
}

- (void)requestHourly:(NSString *)cityId {
    NSString *urlString = [NSString stringWithFormat:@"https://devapi.qweather.com/v7/weather/24h?location=%@&key=3344bfece6c74eaa911a5f857c30df82", cityId];
    NSURL *url = [NSURL URLWithString:urlString];
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *task = [session dataTaskWithURL:url completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        if (!error && data) {
            NSDictionary *dictJson = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            self.hourlyForecast = dictJson[@"hourly"];
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.tableView reloadData];
            });
        }
    }];
    [task resume];
}

- (void)requestDaily:(NSString *)cityId {
    NSString *urlString = [NSString stringWithFormat:@"https://devapi.qweather.com/v7/weather/7d?location=%@&key=3344bfece6c74eaa911a5f857c30df82", cityId];
    NSURL *url = [NSURL URLWithString:urlString];
    //单例
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *task = [session dataTaskWithURL:url completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        if (!error && data) {
            NSDictionary *dictJson = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            self.dailyForecast = dictJson[@"daily"];
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.tableView reloadData];
            });
        }
    }];
    [task resume];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 3;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) {
        return 1;
    } else if (section == 1) {
        return self.dailyForecast.count;
    } else {
        return 1;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSLog(@"%@", self.currentWeather);
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"Cell" forIndexPath:indexPath];
    cell.backgroundColor = [UIColor clearColor];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    [cell.contentView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    if (indexPath.section == 0) {
        UIScrollView *scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 120)];
        scrollView.showsHorizontalScrollIndicator = NO;
        CGFloat x = 16;
        for (NSDictionary *hour in self.hourlyForecast) {
            UIView *view = [[UIView alloc] initWithFrame:CGRectMake(x, 10, 60, 100)];
            
            UILabel *time = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 60, 20)];
            time.text = [self hour:hour[@"fxTime"]];
            time.font = [UIFont systemFontOfSize:14];
            time.textColor = UIColor.whiteColor;
            time.textAlignment = NSTextAlignmentCenter;
            [view addSubview:time];
            
            UILabel *weather = [[UILabel alloc] initWithFrame:CGRectMake(0, 30, 60, 40)];
            NSString *hourText = hour[@"text"];
            if ([hourText containsString:@"晴"]) {
                weather.text = @"☀️ ";
            } else if ([hourText containsString:@"云"] || [hourText containsString:@"阴"]) {
                weather.text = @"☁️ ";
            } else if ([hourText containsString:@"雨"]) {
                weather.text = @"🌧️ ";
            } else if ([hourText containsString:@"雷"]) {
                weather.text = @"⛈️ ";
            } else if ([hourText containsString:@"雾"] || [hourText containsString:@"霾"]) {
                weather.text = @"🌫️ ";
            } else if ([hourText containsString:@"风"]) {
                weather.text = @"💨 ";
            }
            weather.textAlignment = NSTextAlignmentCenter;
            [view addSubview:weather];
            
            UILabel *temp = [[UILabel alloc] initWithFrame:CGRectMake(0, 80, 60, 20)];
            temp.text = [NSString stringWithFormat:@"%@°", hour[@"temp"]];
            temp.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
            temp.textColor = UIColor.whiteColor;
            temp.textAlignment = NSTextAlignmentCenter;
            [scrollView addSubview:view];
            [view addSubview:temp];
            
            [scrollView addSubview:view];
            x += 76;
        }
        scrollView.contentSize = CGSizeMake(x, 120);
        [cell.contentView addSubview:scrollView];
    } else if (indexPath.section == 1) {
        NSDictionary *day = self.dailyForecast[indexPath.row];
        
        UILabel *dayLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 0, 100, 44)];
        if (indexPath.row == 0) {
            dayLabel.text = @"今天";
        } else {
            dayLabel.text = [self date:day[@"fxDate"]];
        }
        dayLabel.font = [UIFont systemFontOfSize:16];
        dayLabel.textColor = UIColor.whiteColor;
        [cell.contentView addSubview:dayLabel];
        
        UILabel *weather = [[UILabel alloc] initWithFrame:CGRectMake(150, 0, 100, 44)];
        NSString *weatherText = day[@"textDay"];
        if ([weatherText containsString:@"晴"]) {
            weather.text = @"☀️ ";
        } else if ([weatherText containsString:@"云"] || [weatherText containsString:@"阴"]) {
            weather.text = @"☁️ ";
        } else if ([weatherText containsString:@"雨"]) {
            weather.text = @"🌧️ ";
        } else if ([weatherText containsString:@"雷"]) {
            weather.text = @"⛈️ ";
        } else if ([weatherText containsString:@"雾"] || [weatherText containsString:@"霾"]) {
            weather.text = @"🌫️ ";
        } else if ([weatherText containsString:@"风"]) {
            weather.text = @"💨 ";
        }
        [cell.contentView addSubview:weather];
        
        UILabel *high = [[UILabel alloc] initWithFrame:CGRectMake(self.view.bounds.size.width - 80, 0, 40, 44)];
        high.text = [NSString stringWithFormat:@"%@°", day[@"tempMax"]];
        high.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
        high.textColor = [UIColor whiteColor];
        high.textAlignment = NSTextAlignmentRight;
        [cell.contentView addSubview:high];
        
        UILabel *low = [[UILabel alloc] initWithFrame:CGRectMake(self.view.bounds.size.width - 150, 0, 40, 44)];
        low.text = [NSString stringWithFormat:@"%@°", day[@"tempMin"]];
        low.font = [UIFont systemFontOfSize:16];
        low.textColor = [UIColor whiteColor];
        low.textAlignment = NSTextAlignmentRight;
        [cell.contentView addSubview:low];
    } else {
        UIView *cardView = [[UIView alloc] initWithFrame:CGRectMake(16, 0, self.view.bounds.size.width - 32, 320)];
        cardView.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.5];
        cardView.layer.cornerRadius = 12;
        cardView.layer.masksToBounds = YES;
        
        UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 16, cardView.bounds.size.width - 32, 24)];
        titleLabel.text = @"体感温度";
        titleLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightSemibold];
        titleLabel.textColor = [UIColor whiteColor];
        [cardView addSubview:titleLabel];
        
        UILabel *feelLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 50, cardView.bounds.size.width - 32, 40)];
        feelLabel.text = [NSString stringWithFormat:@"%@°", self.currentWeather[@"feelsLike"]];
        feelLabel.font = [UIFont systemFontOfSize:32 weight:UIFontWeightMedium];
        feelLabel.textColor = [UIColor whiteColor];
        [cardView addSubview:feelLabel];
        
        UILabel *descriptionLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 90, cardView.bounds.size.width - 32, 20)];
        if (!self.currentWeather) {
            descriptionLabel.text = @"体感温度数据暂无";
        } else {
            NSInteger feelsLike = [self.currentWeather[@"feelsLike"] integerValue];
            if (feelsLike < 0) {
                descriptionLabel.text = @"极度寒冷，注意保暖";
            } else if (feelsLike < 10) {
                descriptionLabel.text = @"寒冷，建议穿厚外套";
            } else if (feelsLike < 20) {
                descriptionLabel.text = @"凉爽，适宜外出";
            } else if (feelsLike < 28) {
                descriptionLabel.text = @"舒适，适宜户外活动";
            } else if (feelsLike < 35) {
                descriptionLabel.text = @"炎热，注意防暑";
            } else {
                descriptionLabel.text = @"极度炎热，避免户外活动";
            }
        }
        descriptionLabel.font = [UIFont systemFontOfSize:14];
        descriptionLabel.textColor = [UIColor grayColor];
        [cardView addSubview:descriptionLabel];
        
        UIView *separator = [[UIView alloc] initWithFrame:CGRectMake(16, 120, cardView.bounds.size.width - 32, 0.5)];
        separator.backgroundColor = [UIColor blackColor];
        [cardView addSubview:separator];
        
        UILabel *visTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 130, 100, 20)];
        visTitleLabel.text = @"能见度";
        visTitleLabel.font = [UIFont systemFontOfSize:14];
        visTitleLabel.textColor = [UIColor grayColor];
        [cardView addSubview:visTitleLabel];
        
        UILabel *visValueLabel = [[UILabel alloc] initWithFrame:CGRectMake(cardView.bounds.size.width - 116, 130, 100, 20)];
        visValueLabel.text = [NSString stringWithFormat:@"%@公里", self.currentWeather[@"vis"]];
        visValueLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
        visValueLabel.textColor = [UIColor whiteColor];
        visValueLabel.textAlignment = NSTextAlignmentRight;
        [cardView addSubview:visValueLabel];
        
        UILabel *precipTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 160, 100, 20)];
        precipTitleLabel.text = @"降水";
        precipTitleLabel.font = [UIFont systemFontOfSize:14];
        precipTitleLabel.textColor = [UIColor grayColor];
        [cardView addSubview:precipTitleLabel];
        
        UILabel *precipValueLabel = [[UILabel alloc] initWithFrame:CGRectMake(cardView.bounds.size.width - 116, 160, 100, 20)];
        precipValueLabel.text = [NSString stringWithFormat:@"%@毫米", self.currentWeather[@"precip"]];
        precipValueLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
        precipValueLabel.textColor = [UIColor whiteColor];
        precipValueLabel.textAlignment = NSTextAlignmentRight;
        [cardView addSubview:precipValueLabel];
        
        UILabel *precipSubtitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(120, 160, cardView.bounds.size.width - 136, 20)];
        precipSubtitleLabel.text = @"过去24小时";
        precipSubtitleLabel.font = [UIFont systemFontOfSize:12];
        precipSubtitleLabel.textColor = [UIColor grayColor];
        [cardView addSubview:precipSubtitleLabel];
        
        UILabel *humidityTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 190, 100, 20)];
        humidityTitleLabel.text = @"湿度";
        humidityTitleLabel.font = [UIFont systemFontOfSize:14];
        humidityTitleLabel.textColor = [UIColor grayColor];
        [cardView addSubview:humidityTitleLabel];
        
        UILabel *humidityValueLabel = [[UILabel alloc] initWithFrame:CGRectMake(cardView.bounds.size.width - 116, 190, 100, 20)];
        humidityValueLabel.text = [NSString stringWithFormat:@"%@%%", self.currentWeather[@"humidity"]];
        humidityValueLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
        humidityValueLabel.textColor = [UIColor whiteColor];
        humidityValueLabel.textAlignment = NSTextAlignmentRight;
        [cardView addSubview:humidityValueLabel];
        
        UILabel *windTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 220, 100, 20)];
        windTitleLabel.text = @"风速";
        windTitleLabel.font = [UIFont systemFontOfSize:14];
        windTitleLabel.textColor = [UIColor grayColor];
        [cardView addSubview:windTitleLabel];
        
        UILabel *windValueLabel = [[UILabel alloc] initWithFrame:CGRectMake(cardView.bounds.size.width - 116, 220, 100, 20)];
        windValueLabel.text = [NSString stringWithFormat:@"%@公里/小时", self.currentWeather[@"windSpeed"]];
        windValueLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
        windValueLabel.textColor = [UIColor whiteColor];
        windValueLabel.textAlignment = NSTextAlignmentRight;
        [cardView addSubview:windValueLabel];
        
        UILabel *pressureTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 250, 100, 20)];
        pressureTitleLabel.text = @"气压";
        pressureTitleLabel.font = [UIFont systemFontOfSize:14];
        pressureTitleLabel.textColor = [UIColor grayColor];
        [cardView addSubview:pressureTitleLabel];
        
        UILabel *pressureValueLabel = [[UILabel alloc] initWithFrame:CGRectMake(cardView.bounds.size.width - 116, 250, 100, 20)];
        pressureValueLabel.text = [NSString stringWithFormat:@"%@百帕", self.currentWeather[@"pressure"]];
        pressureValueLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
        pressureValueLabel.textColor = [UIColor whiteColor];
        pressureValueLabel.textAlignment = NSTextAlignmentRight;
        [cardView addSubview:pressureValueLabel];
        
        UILabel *uvTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 280, 100, 20)];
        uvTitleLabel.text = @"风力等级";
        uvTitleLabel.font = [UIFont systemFontOfSize:14];
        uvTitleLabel.textColor = [UIColor grayColor];
        [cardView addSubview:uvTitleLabel];
        
        UILabel *uvValueLabel = [[UILabel alloc] initWithFrame:CGRectMake(cardView.bounds.size.width - 116, 280, 100, 20)];
        uvValueLabel.text = self.currentWeather[@"windScale"];
        uvValueLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
        uvValueLabel.textColor = [UIColor whiteColor];
        uvValueLabel.textAlignment = NSTextAlignmentRight;
        [cardView addSubview:uvValueLabel];
        
        [cell.contentView addSubview:cardView];
    }
    return cell;
}

- (NSString *)hour:(NSString *)hourString {
    if (hourString.length >= 13) {
        NSString *hour = [hourString substringWithRange:NSMakeRange(11, 2)];
        return [NSString stringWithFormat:@"%@时", hour];
    } else {
        return hourString;
    }
}

- (NSString *)date:(NSString *)dateString {
    //NSString和NSDate转换
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd"];
    NSDate *date = [formatter dateFromString:dateString];
    [formatter setDateFormat:@"MM/dd"];
    return [formatter stringFromDate:date];
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        return 120;
    } else if (indexPath.section == 1) {
        return 44;
    } else {
        return 500;
    }
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, tableView.bounds.size.width, 30)];
    header.backgroundColor = UIColor.clearColor;
    
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(16, 0, 200, 30)];
    label.textColor = UIColor.whiteColor;
    label.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    if (section == 0) {
        label.text = @"小时预报";
    } else if (section == 1) {
        label.text = @"7日天气预报";
    }
    [header addSubview:label];
    
    return header;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 30;
}

@end

