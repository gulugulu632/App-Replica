//
//  WeatherPageViewController.m
//  天气预报
//
//  Created by mac on 2025/9/3.
//

#import "WeatherPageViewController.h"
#import "WeatherViewController.h"

@interface WeatherPageViewController () <UIScrollViewDelegate>

@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UIPageControl *pageControl;
@property (nonatomic, strong) NSMutableArray *weatherViewControllers;
@property (nonatomic, strong) UIButton *closeButton;
@property (nonatomic, strong) UIVisualEffectView *blurEffectView;//模糊效果视图

@end

@implementation WeatherPageViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    
    self.weatherViewControllers = [NSMutableArray array];
//    self.navigationItem.hidesBackButton = YES;
    
    for (NSString *cityName in self.cities) {
        WeatherViewController *weatherVC = [[WeatherViewController alloc] init];
        weatherVC.cityName = cityName;
        [self.weatherViewControllers addObject:weatherVC];
    }
    
    [self setupScrollView];
    [self setupPageControl];
}

- (void)setupScrollView {
    CGFloat screenWidth = self.view.bounds.size.width;
    CGFloat screenHeight = self.view.bounds.size.height;
    
    self.scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, screenWidth, screenHeight)];
    self.scrollView.pagingEnabled = YES;
    self.scrollView.showsHorizontalScrollIndicator = NO;
    self.scrollView.alwaysBounceHorizontal = YES;//横向
    self.scrollView.alwaysBounceVertical = NO;//竖向
    self.scrollView.scrollEnabled = YES;
    self.scrollView.contentSize = CGSizeMake(screenWidth * self.weatherViewControllers.count, 0);
    
    for (int i = 0; i < self.weatherViewControllers.count; i++) {
        WeatherViewController *weatherVC = self.weatherViewControllers[i];
        UIView *containerView = [[UIView alloc] initWithFrame:CGRectMake(screenWidth * i, 0, screenWidth, screenHeight)];
//        [self addChildViewController:weatherVC];
        weatherVC.view.frame = containerView.bounds;
        weatherVC.addBtn.hidden = YES;
        [containerView addSubview:weatherVC.view];
//        [weatherVC didMoveToParentViewController:self];
        [self.scrollView addSubview:containerView];
    }
    
    [self.view addSubview:self.scrollView];
    
    if (self.currentIndex < self.weatherViewControllers.count) {
        [self.scrollView setContentOffset:CGPointMake(screenWidth * self.currentIndex, 0) animated:NO];
    }
}

- (void)setupPageControl {
    //模糊效果
    UIBlurEffect *blurEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterialDark];
    self.blurEffectView = [[UIVisualEffectView alloc] initWithEffect:blurEffect];
    self.blurEffectView.frame = CGRectMake(0, self.view.bounds.size.height - 50, self.view.bounds.size.width, 60);
    self.blurEffectView.alpha = 0.7;
    [self.view addSubview:self.blurEffectView];

    self.pageControl = [[UIPageControl alloc] initWithFrame:CGRectMake(0, 8, self.view.bounds.size.width, 30)];
    self.pageControl.numberOfPages = self.weatherViewControllers.count;
    self.pageControl.currentPage = self.currentIndex;
    self.pageControl.pageIndicatorTintColor = [UIColor whiteColor];
    self.pageControl.currentPageIndicatorTintColor = [UIColor systemBlueColor];
    [self.pageControl addTarget:self action:@selector(pageControlChanged:) forControlEvents:UIControlEventValueChanged];
    [self.blurEffectView.contentView addSubview:self.pageControl];

    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    backBtn.frame = CGRectMake(self.view.bounds.size.width - 50, 10, 25, 25);
    [backBtn setImage:[UIImage imageNamed:@"退出.png"] forState:UIControlStateNormal];
    [backBtn addTarget:self action:@selector(pressBack) forControlEvents:UIControlEventTouchUpInside];
    [self.blurEffectView.contentView addSubview:backBtn];
}

-(void)pressBack {
    [self.navigationController popToRootViewControllerAnimated:YES];
}

- (void)pageControlChanged:(UIPageControl *)pageControl {
    NSInteger page = pageControl.currentPage;
    CGFloat screenWidth = self.view.bounds.size.width;
    [self.scrollView setContentOffset:CGPointMake(screenWidth * page, 0) animated:YES];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    scrollView.contentOffset = CGPointMake(scrollView.contentOffset.x, 0);
    CGFloat pageWidth = scrollView.frame.size.width;
    NSInteger currentPage = floor((scrollView.contentOffset.x - pageWidth / 2) / pageWidth) + 1;
    self.pageControl.currentPage = currentPage;
}

@end
