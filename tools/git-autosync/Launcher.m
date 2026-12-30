// Give the worker its own macOS identity for Desktop folder permission.
#import <Foundation/Foundation.h>
int main(void) {
    @autoreleasepool {
        NSString *root = @"/Users/tin/Desktop/Dev/ProjectCupid";
        NSError *error = nil;
        NSFileManager *fm = NSFileManager.defaultManager;
        // Request access in this bundle before launching Git.
        BOOL allowed = [fm contentsOfDirectoryAtPath:root error:&error] != nil;
        NSString *dir = NSBundle.mainBundle.bundlePath.stringByDeletingLastPathComponent;
        NSTask *task = [NSTask new];
        task.executableURL = [NSURL fileURLWithPath:@"/usr/bin/python3"];
        task.arguments = @[@"-I", @"-B", [dir stringByAppendingPathComponent:@"autosync.py"]];
        if (![task launchAndReturnError:&error]) return 1;
        [task waitUntilExit];
        return allowed ? task.terminationStatus : 77;
    }
}
