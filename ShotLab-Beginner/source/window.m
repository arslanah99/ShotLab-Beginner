// Small AppKit window. The CLI and the opening native app use the same award().
#import <Cocoa/Cocoa.h>
#import <WebKit/WebKit.h>
extern int award(int points, int seconds);
@interface CourtDelegate : NSObject <NSApplicationDelegate>
@property(strong) NSWindow *window;
@end
@implementation CourtDelegate
- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender {return YES;}
- (void)applicationDidFinishLaunching:(NSNotification *)note {
    NSRect frame=NSMakeRect(0,0,1160,780);
    NSRect desk = NSScreen.mainScreen.visibleFrame;
    frame.size.width=MIN(frame.size.width,desk.size.width-32);
    frame.size.height=MIN(frame.size.height,desk.size.height-52);
    NSWindowStyleMask style=NSWindowStyleMaskTitled|NSWindowStyleMaskClosable|NSWindowStyleMaskResizable|NSWindowStyleMaskMiniaturizable;
    self.window=[[NSWindow alloc] initWithContentRect:frame styleMask:style backing:NSBackingStoreBuffered defer:NO];
    [self.window setReleasedWhenClosed:NO];
    [self.window setTitle:[[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleName"]];
    [self.window setMinSize:NSMakeSize(570,535)];
    [self.window center];
    WKWebView *view=[[WKWebView alloc] initWithFrame:frame configuration:[WKWebViewConfiguration new]];
    self.window.contentView=view;
    NSString *path=[[NSBundle mainBundle] pathForResource:@"Court" ofType:@"html"];
    NSString *page=path ? [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:NULL] : nil;
    if (!page) page=@"<h1>Missing court. Please rebuild ShotLab.</h1>";
    NSMutableArray *values=[NSMutableArray arrayWithCapacity:2163];
    for(int t=0;t<=720;t++)
        for(int p=1;p<=3;p++) [values addObject:[@(award(p,t)) stringValue]];
    NSString *scores=[values componentsJoinedByString:@","];
    page=[page stringByReplacingOccurrencesOfString:@"__NATIVE_POINTS__" withString:scores];
    [view loadHTMLString:page baseURL:nil];
    [self.window makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
}
@end
int open_court(void) {
    @autoreleasepool {
        NSApplication *app=[NSApplication sharedApplication];
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];
        NSMenu *menu=[[NSMenu alloc] initWithTitle:@""];
        NSMenuItem *root=[[NSMenuItem alloc] initWithTitle:@"ShotLab" action:NULL keyEquivalent:@""];
        [menu addItem:root];
        NSMenu *sub=[[NSMenu alloc] initWithTitle:@"ShotLab"];
        [sub addItemWithTitle:@"Quit ShotLab" action:@selector(terminate:) keyEquivalent:@"q"];
        root.submenu=sub;
        app.mainMenu=menu;
        __attribute__((objc_precise_lifetime)) CourtDelegate *delegate=[CourtDelegate new];
        app.delegate=delegate;
        [app run];
    }
    return 0;
}
