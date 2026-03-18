//
//  ViewController.m
//  天气预报
//
//  Created by mac on 2025/7/26.
//

#import "ViewController.h"
#import "SearchViewController.h"
#import "WeatherViewController.h"
#import "WeatherPageViewController.h"

@interface ViewController ()<UITableViewDelegate, UITableViewDataSource, NSURLSessionDelegate, UITextFieldDelegate, UIScrollViewDelegate, UISearchBarDelegate, SearchViewControllerDelegate>

@property(nonatomic, strong) UITableView *tableView;
@property(nonatomic, strong) UITextField *textField;
@property(nonatomic, strong) UISearchBar *searchBar;
@property(nonatomic, assign) BOOL isSearching;
//存储修改json数据
@property(nonatomic, strong) NSMutableData *data;
//存储获取到的需要用的信息
@property(nonatomic, strong) NSMutableArray *arrayNeed;//天气数组
@property(nonatomic, strong) NSMutableArray *resultArray;
@property(nonatomic, copy) NSString *currentCityName;

@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    
    self.tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 120, screenWidth, self.view.bounds.size.height - 120)];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"cell"];
    [self.view addSubview:self.tableView];
    
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(50, 70, screenWidth, 40)];
    label.text = @"天气";
    label.textColor = [UIColor blackColor];
    label.textAlignment = NSTextAlignmentLeft;
    label.font = [UIFont systemFontOfSize:30];
    [self.view addSubview:label];
    
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame = CGRectMake(screenWidth - 100, 70, 40, 40);
    [btn setImage:[UIImage imageNamed:@"更多.png"] forState:UIControlStateNormal];
    [btn addTarget:self action:@selector(pressBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:btn];
    
    self.arrayNeed = [[NSMutableArray alloc] init];
    self.resultArray = [[NSMutableArray alloc] init];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(AddCityNotification:) name:@"AddNewCityNotification" object:nil];

    [self loadWeatherForCity:@"北京"];
    [self loadWeatherForCity:@"西安"];
}

-(void)pressBtn {
    NSLog(@"479324723752758425");
    SearchViewController *searchVC = [[SearchViewController alloc] init];
    searchVC.delegate = self;
    [self.navigationController pushViewController:searchVC animated:YES];
}

- (void)didAddCity:(NSString *)cityName {
    [self loadWeatherForCity:cityName];
//    [self.navigationController popToViewController:self animated:YES];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)AddCityNotification:(NSNotification *)notification {
    NSString *cityName = notification.userInfo[@"cityName"];
    if (cityName) {
        [self loadWeatherForCity:cityName];
    }
}

-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:YES];
}

-(void)viewWillDisappear:(BOOL)animated {
    NSLog(@"消失");
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:YES];
}

- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    return YES;
}

- (NSString *)tableView:(UITableView *)tableView titleForDeleteConfirmationButtonForRowAtIndexPath:(NSIndexPath *)indexPath {
    return @"删除";
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle
 forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        if (self.resultArray.count > 0) {
            [self.resultArray removeObjectAtIndex:indexPath.row];
        } else {
            [self.arrayNeed removeObjectAtIndex:indexPath.row];
        }
        [self.tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
    }
}

// 加载指定城市的天气信息
- (void)loadWeatherForCity:(NSString *)cityName {
    NSLog(@"开始啦");
    self.currentCityName = cityName;
    //做URL编码
    NSString *location = [cityName stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    //查城市ID
    NSString *cityURLString = [NSString stringWithFormat:@"https://geoapi.qweather.com/v2/city/lookup?location=%@&key=3344bfece6c74eaa911a5f857c30df82", location];
    //创建NSURL对象
    NSURL *cityURL = [NSURL URLWithString:cityURLString];
    //创建请求对象
    NSURLRequest *cityRequest = [NSURLRequest requestWithURL:cityURL];
    //创建NSURLSession会话
    NSURLSessionConfiguration *config = [NSURLSessionConfiguration defaultSessionConfiguration];
    //协议方法在主线程中执行
    //UI更新必须在主线程
    NSURLSession *session = [NSURLSession sessionWithConfiguration:config delegate:nil delegateQueue:[NSOperationQueue mainQueue]];
    //根据会话创建请求任务
    //异步处理，不阻塞主线程，后台完成解析ch
    NSURLSessionDataTask *cityTask = [session dataTaskWithRequest:cityRequest completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        if (!error) {
            //解析JSON数据获取城市ID
            NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            NSArray *locations = json[@"location"];
            if (locations.count > 0) {
                NSString *cityId = locations[0][@"id"];
                [self requestWeatherWithCityId:cityId cityName:cityName];
            }
        }
    }];
    [cityTask resume];
}

// 根据城市ID请求天气详情
- (void)requestWeatherWithCityId:(NSString *)cityId cityName:(NSString *)cityName {
    NSString *urlString = [NSString stringWithFormat:@"https://devapi.qweather.com/v7/weather/now?location=%@&key=3344bfece6c74eaa911a5f857c30df82", cityId];
    NSURL *url = [NSURL URLWithString:urlString];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    NSURLSessionConfiguration *config = [NSURLSessionConfiguration defaultSessionConfiguration];
    NSURLSession *session = [NSURLSession sessionWithConfiguration:config delegate:nil delegateQueue:[NSOperationQueue mainQueue]];
    NSURLSessionDataTask *task = [session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        if (!error) {
            NSDictionary *dictJson = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
                    NSDictionary *nowDict = dictJson[@"now"];
                    if (nowDict) {
                        NSString *temp = nowDict[@"temp"];
                        NSString *text = nowDict[@"text"];
                        NSDictionary *cityInfo = @{@"name": cityName, @"weather": text, @"temp": [NSString stringWithFormat:@"%@℃", temp]};
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self addCity:cityInfo];
                            [self.tableView reloadData];
                });
            }
        }
    }];
    [task resume];
}

- (void)addCity:(NSDictionary *)cityInfo {
    NSString *cityName = cityInfo[@"name"];
    BOOL exists = NO;
    for (NSDictionary *info in self.arrayNeed) {
        if ([info[@"name"] isEqualToString:cityName]) {
            exists = YES;
            break;
        }
    }
    if (!exists) {
        [self.arrayNeed addObject:cityInfo];
        [self.tableView reloadData];
        [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:self.arrayNeed.count - 1 inSection:0] atScrollPosition:UITableViewScrollPositionMiddle animated:YES];
    } else {
        NSLog(@"重复");
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"提示" message:[NSString stringWithFormat:@"城市 %@ 已经存在", cityName] preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:nil];
        [alert addAction:okAction];
        [self presentViewController:alert animated:YES completion:nil];
    }
}

- (void)searchForCities:(NSString *)searchText {
    [self.resultArray removeAllObjects];
    for (NSDictionary *city in self.arrayNeed) {
        NSString *cityName = city[@"name"];
        if ([cityName containsString:searchText]) {
            [self.resultArray addObject:city];
        }
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    // 优先显示搜索结果，如果没有搜索则显示所有城市
    return (self.resultArray.count > 0) ? self.resultArray.count : self.arrayNeed.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"cell"];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"cell"];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = [UIColor clearColor];
    }
    
    for (UIView *subview in cell.contentView.subviews) {
        [subview removeFromSuperview];
    }
    
    NSDictionary *cityInfo = nil;
    if (self.resultArray.count > 0) {
        cityInfo = self.resultArray[indexPath.row];
    } else if (self.arrayNeed.count > indexPath.row) {
        cityInfo = self.arrayNeed[indexPath.row];
    } else {
        return cell;
    }
    
    UIView *container = [[UIView alloc] initWithFrame:CGRectMake(15, 10, tableView.frame.size.width - 30, 100)];
    container.layer.cornerRadius = 12;
    container.layer.masksToBounds = YES;
    container.layer.shadowColor = [UIColor blackColor].CGColor;
    container.layer.shadowOffset = CGSizeMake(0, 2);
    container.layer.shadowOpacity = 0.3;
    container.layer.shadowRadius = 3;
    
    NSString *weather = cityInfo[@"weather"];
    UIImageView *bgImage = [[UIImageView alloc] initWithFrame:container.bounds];
    
    if ([weather containsString:@"晴"]) {
        bgImage.image = [UIImage imageNamed:@"晴.jpg"];
    } else if ([weather containsString:@"雨"]) {
        bgImage.image = [UIImage imageNamed:@"雨.jpg"];
    } else if ([weather containsString:@"雪"]) {
        bgImage.image = [UIImage imageNamed:@"雪.jpg"];
    } else if ([weather containsString:@"云"] || [weather containsString:@"阴"]) {
        bgImage.image = [UIImage imageNamed:@"云.jpg"];
    } else {
        bgImage.backgroundColor = [UIColor darkGrayColor];
    }
    [container addSubview:bgImage];
    
    UILabel *cityLabel = [[UILabel alloc] initWithFrame:CGRectMake(15, 15, 120, 30)];
    cityLabel.text = cityInfo[@"name"];
    cityLabel.textColor = [UIColor whiteColor];
    cityLabel.font = [UIFont boldSystemFontOfSize:20];
    [container addSubview:cityLabel];
    
    UILabel *tempLabel = [[UILabel alloc] initWithFrame:CGRectMake(15, 50, 200, 30)];
    tempLabel.text = cityInfo[@"temp"];
    tempLabel.textColor = [UIColor whiteColor];
    tempLabel.font = [UIFont systemFontOfSize:18];
    [container addSubview:tempLabel];
    
    UIImageView *iconImage = [[UIImageView alloc] initWithFrame:CGRectMake(container.frame.size.width - 70, 25, 50, 50)];
    iconImage.contentMode = UIViewContentModeScaleAspectFit;
    
    if ([weather containsString:@"晴"]) {
        iconImage.image = [UIImage imageNamed:@"晴.png"];
    } else if ([weather containsString:@"雨"]) {
        iconImage.image = [UIImage imageNamed:@"雨.png"];
    } else if ([weather containsString:@"雪"]) {
        iconImage.image = [UIImage imageNamed:@"雪.png"];
    } else if ([weather containsString:@"云"] || [weather containsString:@"阴"]) {
        iconImage.image = [UIImage imageNamed:@"云.png"];
    }
    
    [container addSubview:iconImage];
    
    [cell.contentView addSubview:container];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 120;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSArray *dataSource = (self.resultArray.count > 0) ? self.resultArray : self.arrayNeed;
    if (indexPath.row >= dataSource.count) {
        return;
    }
    NSMutableArray *cityNames = [NSMutableArray array];
    for (NSDictionary *cityInfo in dataSource) {
        [cityNames addObject:cityInfo[@"name"]];
    }
    WeatherPageViewController *pageVC = [[WeatherPageViewController alloc] init];
    pageVC.cities = cityNames;
    pageVC.currentIndex = indexPath.row;
    [self.navigationController pushViewController:pageVC animated:YES];
}

@end
