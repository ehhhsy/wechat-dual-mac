#import <AppKit/AppKit.h>
#import <math.h>

// 读取本机绿色图标。红色通道代表白色图形的覆盖率，保留透明边缘。
static NSImage *tint(NSImage *source, NSString *color) {
    const int n=1024;
    NSBitmapImageRep *bitmap = [[NSBitmapImageRep alloc]
        initWithBitmapDataPlanes:NULL pixelsWide:n pixelsHigh:n bitsPerSample:8
        samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace
        bitmapFormat:0 bytesPerRow:n*4 bitsPerPixel:32];
    NSGraphicsContext *ctx = [NSGraphicsContext graphicsContextWithBitmapImageRep:bitmap];
    if (!ctx) return nil;
    [NSGraphicsContext saveGraphicsState];
    NSGraphicsContext.currentContext = ctx;
    [source drawInRect:NSMakeRect(0,0,n,n) fromRect:NSZeroRect
              operation:NSCompositingOperationCopy fraction:1];
    [NSGraphicsContext restoreGraphicsState];
    BOOL black = [color isEqualToString:@"black"];
    unsigned rgb = 0;
    if (!black && ![[NSScanner scannerWithString:[color substringFromIndex:1]] scanHexInt:&rgb]) return nil;
    unsigned char *p=bitmap.bitmapData;
    for(int y=0;y<n;y++) for(int x=0;x<n;x++,p+=4) {
        if(!p[3]) continue;
        double mask=p[0]/(double)p[3], u=1.-x/(double)n, v=1.-y/(double)n;
        double base=7+32*v*v+9*u*u;
        double offsets[]={0,1,4};
        for(int k=0;k<3;k++){
            double bg=black ? base+offsets[k] : ((rgb>>(16-8*k))&255)*(.84+.16*v);
            p[k]=lround((bg*(1-mask)+255*mask)*p[3]/255.);
        }
    }
    NSData *png=[bitmap representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
    return [[NSImage alloc] initWithData:png];
}

int main(int argc, const char **argv) {
    @autoreleasepool {
        if(argc!=4) return 2;
        NSImage *image=[[NSImage alloc] initWithContentsOfFile:@(argv[2])];
        if(!image.valid) { fprintf(stderr,"无法读取图标图片。\n"); return 1; }
        if(argv[3][0]) image=tint(image,@(argv[3]));
        if(!image || ![NSWorkspace.sharedWorkspace setIcon:image forFile:@(argv[1]) options:0]){
            fprintf(stderr,"设置图标失败。\n"); return 1;
        }
    }
    return 0;
}
