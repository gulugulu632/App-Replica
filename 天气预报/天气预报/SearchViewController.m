//
//  SearchViewController.m
//  天气预报
//
//  Created by mac on 2025/9/3.
//

#import "SearchViewController.h"
#import "WeatherViewController.h"

@interface SearchViewController ()<UITableViewDelegate, UITableViewDataSource, UISearchBarDelegate>

@property (nonatomic, strong) UISearchBar *searchBar;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSArray *searchResults;
@property (nonatomic, strong) NSMutableArray *resultArray;

@end

@implementation SearchViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    
    self.searchResults = @[];
    self.resultArray = [NSMutableArray array];
    
    self.searchBar = [[UISearchBar alloc] initWithFrame:CGRectMake(0, 100, self.view.bounds.size.width, 60)];
    self.searchBar.delegate = self;
    self.searchBar.placeholder = @"搜索城市或机场";
    self.searchBar.barTintColor = [UIColor whiteColor];
    [self.view addSubview:self.searchBar];
    
    self.tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 160, screenWidth, self.view.bounds.size.height - 180)];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.backgroundColor = [UIColor whiteColor];
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"searchCell"];
    [self.view addSubview:self.tableView];
    
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    backBtn.frame = CGRectMake(20, 50, 50, 50);
    [backBtn addTarget:self action:@selector(pressBack) forControlEvents:UIControlEventTouchUpInside];
    UIImage *image = [[UIImage imageNamed:@"返回.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    [backBtn setImage:image forState:UIControlStateNormal];
    [self.view addSubview:backBtn];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(handlePopToRoot) name:@"ShouldPopToRootNotification" object:nil];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissKeyboard)];
    tap.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tap];
}

-(void) pressBack {
    [self.navigationController popToRootViewControllerAnimated:YES];
}

- (void)handlePopToRoot {
    [self.navigationController popToRootViewControllerAnimated:YES];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText {
    if (searchText.length > 0) {
        [self searchCitiesWithKeyword:searchText];
    } else {
        self.searchResults = @[];
        [self.tableView reloadData];
    }
}

//点击键盘上返回时要隐藏键盘
//- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
//    [searchBar resignFirstResponder];
//}

- (void)dismissKeyboard {
    [self.view endEditing:YES];
}

- (void)searchCitiesWithKeyword:(NSString *)keyword {
    NSLog(@"网络搜索");
    NSString *encodedKeyword = [keyword stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    NSString *urlString = [NSString stringWithFormat:@"https://geoapi.qweather.com/v2/city/lookup?location=%@&key=3344bfece6c74eaa911a5f857c30df82", encodedKeyword];
    NSURL *url = [NSURL URLWithString:urlString];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    NSURLSession *session = [NSURLSession sharedSession];

    NSURLSessionDataTask *task = [session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        if (error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                self.searchResults = @[];
                [self.tableView reloadData];
            });
            return;
        }
        if (!data) {
            dispatch_async(dispatch_get_main_queue(), ^{
                self.searchResults = @[];
                [self.tableView reloadData];
            });
            return;
        }
        NSError *jsonError = nil;
        NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:&jsonError];
        if (jsonError) {
            NSLog(@"JSON解析错误: %@", jsonError.localizedDescription);
            dispatch_async(dispatch_get_main_queue(), ^{
                self.searchResults = @[];
                [self.tableView reloadData];
            });
            return;
        }
        NSArray *locations = json[@"location"];
        if (![locations isKindOfClass:[NSArray class]]) {
            dispatch_async(dispatch_get_main_queue(), ^{
                self.searchResults = @[];
                [self.tableView reloadData];
            });
            return;
        }
        NSMutableArray *array = [NSMutableArray array];
        for (NSDictionary *dict in locations) {
            NSString *cityName = dict[@"name"] ?: @"";
            NSString *province = dict[@"adm1"] ?: @"";
            NSString *displayName = [NSString stringWithFormat:@"%@-%@", cityName, province];
            NSDictionary *cityInfo = @{
                @"name": cityName,
                @"display": displayName,
                @"province": province
            };

            [array addObject:cityInfo];
        }

        dispatch_async(dispatch_get_main_queue(), ^{
            self.searchResults = [array copy];
            [self.tableView reloadData];
        });
    }];
    [task resume];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.searchResults.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"searchCell" forIndexPath:indexPath];
    
    cell.textLabel.text = @"";
    cell.backgroundColor = [UIColor whiteColor];
    
    if (indexPath.row < self.searchResults.count) {
        NSDictionary *cityInfo = self.searchResults[indexPath.row];
        cell.textLabel.text = cityInfo[@"display"];
        cell.textLabel.font = [UIFont systemFontOfSize:16];
        cell.textLabel.textColor = [UIColor blackColor];
    }
    
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 60;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    if (indexPath.row < self.searchResults.count) {
        NSDictionary *selectedCity = self.searchResults[indexPath.row];
        NSString *cityName = selectedCity[@"name"];
        WeatherViewController *weatherVC = [[WeatherViewController alloc] init];
        weatherVC.cityName = cityName;
        UINavigationController *navController = [[UINavigationController alloc] initWithRootViewController:weatherVC];
        [self presentViewController:navController animated:YES completion:nil];
    }
}

@end
