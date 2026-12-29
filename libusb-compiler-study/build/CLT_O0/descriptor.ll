; ModuleID = '/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/source/libusb-1.0.9/libusb/descriptor.c'
source_filename = "/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/source/libusb-1.0.9/libusb/descriptor.c"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-apple-macosx10.13.0"

%struct.usbi_os_backend = type { ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, i64, i64, i64, i64 }
%struct.libusb_device_descriptor = type { i8, i8, i16, i8, i8, i8, i8, i16, i16, i16, i8, i8, i8, i8 }
%union.anon = type { i16 }
%struct.libusb_config_descriptor = type { i8, i8, i16, i8, i8, i8, i8, i8, ptr, ptr, i32 }
%struct.libusb_device = type { %struct._opaque_pthread_mutex_t, i32, ptr, i8, i8, i8, i32, %struct.list_head, i64, [0 x i8] }
%struct._opaque_pthread_mutex_t = type { i64, [56 x i8] }
%struct.list_head = type { ptr, ptr }
%struct.usb_descriptor_header = type { i8, i8 }
%struct.libusb_interface = type { ptr, i32 }
%struct.libusb_interface_descriptor = type { i8, i8, i8, i8, i8, i8, i8, i8, i8, ptr, ptr, i32 }
%struct.libusb_endpoint_descriptor = type { i8, i8, i8, i8, i16, i8, i8, i8, ptr, i32 }

@usbi_backend = external constant ptr, align 8
@.str = private unnamed_addr constant [4 x i8] c"bbw\00", align 1
@__FUNCTION__.libusb_get_active_config_descriptor = private unnamed_addr constant [36 x i8] c"libusb_get_active_config_descriptor\00", align 1
@.str.1 = private unnamed_addr constant [41 x i8] c"parse_configuration failed with error %d\00", align 1
@.str.2 = private unnamed_addr constant [27 x i8] c"descriptor data still left\00", align 1
@__FUNCTION__.libusb_get_config_descriptor = private unnamed_addr constant [29 x i8] c"libusb_get_config_descriptor\00", align 1
@.str.3 = private unnamed_addr constant [9 x i8] c"bbwbbbbb\00", align 1
@__FUNCTION__.parse_configuration = private unnamed_addr constant [20 x i8] c"parse_configuration\00", align 1
@.str.4 = private unnamed_addr constant [25 x i8] c"too many interfaces (%d)\00", align 1
@.str.5 = private unnamed_addr constant [3 x i8] c"bb\00", align 1
@.str.6 = private unnamed_addr constant [32 x i8] c"invalid descriptor length of %d\00", align 1
@.str.7 = private unnamed_addr constant [10 x i8] c"bbbbbbbbb\00", align 1
@__FUNCTION__.parse_interface = private unnamed_addr constant [16 x i8] c"parse_interface\00", align 1
@.str.8 = private unnamed_addr constant [32 x i8] c"invalid descriptor of length %d\00", align 1
@.str.9 = private unnamed_addr constant [24 x i8] c"too many endpoints (%d)\00", align 1
@.str.10 = private unnamed_addr constant [31 x i8] c"ran out of descriptors parsing\00", align 1
@__FUNCTION__.parse_endpoint = private unnamed_addr constant [15 x i8] c"parse_endpoint\00", align 1
@.str.11 = private unnamed_addr constant [39 x i8] c"unexpected descriptor %x (expected %x)\00", align 1
@.str.12 = private unnamed_addr constant [9 x i8] c"bbbbwbbb\00", align 1
@.str.13 = private unnamed_addr constant [7 x i8] c"bbbbwb\00", align 1
@.str.14 = private unnamed_addr constant [29 x i8] c"invalid descriptor length %d\00", align 1

; Function Attrs: noinline nounwind optnone uwtable
define hidden i32 @usbi_parse_descriptor(ptr noundef %0, ptr noundef %1, ptr noundef %2, i32 noundef %3) #0 {
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  %11 = alloca i16, align 2
  %12 = alloca ptr, align 8
  store ptr %0, ptr %5, align 8
  store ptr %1, ptr %6, align 8
  store ptr %2, ptr %7, align 8
  store i32 %3, ptr %8, align 4
  %13 = load ptr, ptr %5, align 8
  store ptr %13, ptr %9, align 8
  %14 = load ptr, ptr %7, align 8
  store ptr %14, ptr %10, align 8
  %15 = load ptr, ptr %6, align 8
  store ptr %15, ptr %12, align 8
  br label %16

16:                                               ; preds = %64, %4
  %17 = load ptr, ptr %12, align 8
  %18 = load i8, ptr %17, align 1
  %19 = icmp ne i8 %18, 0
  br i1 %19, label %20, label %67

20:                                               ; preds = %16
  %21 = load ptr, ptr %12, align 8
  %22 = load i8, ptr %21, align 1
  %23 = sext i8 %22 to i32
  switch i32 %23, label %63 [
    i32 98, label %24
    i32 119, label %30
  ]

24:                                               ; preds = %20
  %25 = load ptr, ptr %9, align 8
  %26 = getelementptr inbounds i8, ptr %25, i32 1
  store ptr %26, ptr %9, align 8
  %27 = load i8, ptr %25, align 1
  %28 = load ptr, ptr %10, align 8
  %29 = getelementptr inbounds i8, ptr %28, i32 1
  store ptr %29, ptr %10, align 8
  store i8 %27, ptr %28, align 1
  br label %63

30:                                               ; preds = %20
  %31 = load ptr, ptr %10, align 8
  %32 = ptrtoint ptr %31 to i64
  %33 = and i64 %32, 1
  %34 = load ptr, ptr %10, align 8
  %35 = getelementptr inbounds i8, ptr %34, i64 %33
  store ptr %35, ptr %10, align 8
  %36 = load i32, ptr %8, align 4
  %37 = icmp ne i32 %36, 0
  br i1 %37, label %38, label %44

38:                                               ; preds = %30
  %39 = load ptr, ptr %10, align 8
  %40 = load ptr, ptr %9, align 8
  %41 = load ptr, ptr %10, align 8
  %42 = call i64 @llvm.objectsize.i64.p0(ptr %41, i1 false, i1 true, i1 false)
  %43 = call ptr @__memcpy_chk(ptr noundef %39, ptr noundef %40, i64 noundef 2, i64 noundef %42) #6
  br label %58

44:                                               ; preds = %30
  %45 = load ptr, ptr %9, align 8
  %46 = getelementptr inbounds i8, ptr %45, i64 1
  %47 = load i8, ptr %46, align 1
  %48 = zext i8 %47 to i32
  %49 = shl i32 %48, 8
  %50 = load ptr, ptr %9, align 8
  %51 = getelementptr inbounds i8, ptr %50, i64 0
  %52 = load i8, ptr %51, align 1
  %53 = zext i8 %52 to i32
  %54 = or i32 %49, %53
  %55 = trunc i32 %54 to i16
  store i16 %55, ptr %11, align 2
  %56 = load i16, ptr %11, align 2
  %57 = load ptr, ptr %10, align 8
  store i16 %56, ptr %57, align 2
  br label %58

58:                                               ; preds = %44, %38
  %59 = load ptr, ptr %9, align 8
  %60 = getelementptr inbounds i8, ptr %59, i64 2
  store ptr %60, ptr %9, align 8
  %61 = load ptr, ptr %10, align 8
  %62 = getelementptr inbounds i8, ptr %61, i64 2
  store ptr %62, ptr %10, align 8
  br label %63

63:                                               ; preds = %20, %58, %24
  br label %64

64:                                               ; preds = %63
  %65 = load ptr, ptr %12, align 8
  %66 = getelementptr inbounds i8, ptr %65, i32 1
  store ptr %66, ptr %12, align 8
  br label %16, !llvm.loop !6

67:                                               ; preds = %16
  %68 = load ptr, ptr %9, align 8
  %69 = load ptr, ptr %5, align 8
  %70 = ptrtoint ptr %68 to i64
  %71 = ptrtoint ptr %69 to i64
  %72 = sub i64 %70, %71
  %73 = trunc i64 %72 to i32
  ret i32 %73
}

; Function Attrs: nounwind
declare ptr @__memcpy_chk(ptr noundef, ptr noundef, i64 noundef, i64 noundef) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.objectsize.i64.p0(ptr, i1 immarg, i1 immarg, i1 immarg) #2

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_get_device_descriptor(ptr noundef %0, ptr noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca [18 x i8], align 16
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
  store ptr %1, ptr %5, align 8
  store i32 0, ptr %7, align 4
  br label %9

9:                                                ; preds = %2
  br label %10

10:                                               ; preds = %9
  %11 = load ptr, ptr @usbi_backend, align 8
  %12 = getelementptr inbounds %struct.usbi_os_backend, ptr %11, i32 0, i32 6
  %13 = load ptr, ptr %12, align 8
  %14 = load ptr, ptr %4, align 8
  %15 = getelementptr inbounds [18 x i8], ptr %6, i64 0, i64 0
  %16 = call i32 %13(ptr noundef %14, ptr noundef %15, ptr noundef %7)
  store i32 %16, ptr %8, align 4
  %17 = load i32, ptr %8, align 4
  %18 = icmp slt i32 %17, 0
  br i1 %18, label %19, label %21

19:                                               ; preds = %10
  %20 = load i32, ptr %8, align 4
  store i32 %20, ptr %3, align 4
  br label %55

21:                                               ; preds = %10
  %22 = load ptr, ptr %5, align 8
  %23 = getelementptr inbounds [18 x i8], ptr %6, i64 0, i64 0
  %24 = load ptr, ptr %5, align 8
  %25 = call i64 @llvm.objectsize.i64.p0(ptr %24, i1 false, i1 true, i1 false)
  %26 = call ptr @__memcpy_chk(ptr noundef %22, ptr noundef %23, i64 noundef 18, i64 noundef %25) #6
  %27 = load i32, ptr %7, align 4
  %28 = icmp ne i32 %27, 0
  br i1 %28, label %54, label %29

29:                                               ; preds = %21
  %30 = load ptr, ptr %5, align 8
  %31 = getelementptr inbounds %struct.libusb_device_descriptor, ptr %30, i32 0, i32 2
  %32 = load i16, ptr %31, align 2
  %33 = call zeroext i16 @libusb_cpu_to_le16(i16 noundef zeroext %32)
  %34 = load ptr, ptr %5, align 8
  %35 = getelementptr inbounds %struct.libusb_device_descriptor, ptr %34, i32 0, i32 2
  store i16 %33, ptr %35, align 2
  %36 = load ptr, ptr %5, align 8
  %37 = getelementptr inbounds %struct.libusb_device_descriptor, ptr %36, i32 0, i32 7
  %38 = load i16, ptr %37, align 2
  %39 = call zeroext i16 @libusb_cpu_to_le16(i16 noundef zeroext %38)
  %40 = load ptr, ptr %5, align 8
  %41 = getelementptr inbounds %struct.libusb_device_descriptor, ptr %40, i32 0, i32 7
  store i16 %39, ptr %41, align 2
  %42 = load ptr, ptr %5, align 8
  %43 = getelementptr inbounds %struct.libusb_device_descriptor, ptr %42, i32 0, i32 8
  %44 = load i16, ptr %43, align 2
  %45 = call zeroext i16 @libusb_cpu_to_le16(i16 noundef zeroext %44)
  %46 = load ptr, ptr %5, align 8
  %47 = getelementptr inbounds %struct.libusb_device_descriptor, ptr %46, i32 0, i32 8
  store i16 %45, ptr %47, align 2
  %48 = load ptr, ptr %5, align 8
  %49 = getelementptr inbounds %struct.libusb_device_descriptor, ptr %48, i32 0, i32 9
  %50 = load i16, ptr %49, align 2
  %51 = call zeroext i16 @libusb_cpu_to_le16(i16 noundef zeroext %50)
  %52 = load ptr, ptr %5, align 8
  %53 = getelementptr inbounds %struct.libusb_device_descriptor, ptr %52, i32 0, i32 9
  store i16 %51, ptr %53, align 2
  br label %54

54:                                               ; preds = %29, %21
  store i32 0, ptr %3, align 4
  br label %55

55:                                               ; preds = %54, %19
  %56 = load i32, ptr %3, align 4
  ret i32 %56
}

; Function Attrs: noinline nounwind optnone uwtable
define internal zeroext i16 @libusb_cpu_to_le16(i16 noundef zeroext %0) #0 {
  %2 = alloca i16, align 2
  %3 = alloca %union.anon, align 2
  store i16 %0, ptr %2, align 2
  %4 = load i16, ptr %2, align 2
  %5 = zext i16 %4 to i32
  %6 = ashr i32 %5, 8
  %7 = trunc i32 %6 to i8
  %8 = getelementptr inbounds [2 x i8], ptr %3, i64 0, i64 1
  store i8 %7, ptr %8, align 1
  %9 = load i16, ptr %2, align 2
  %10 = zext i16 %9 to i32
  %11 = and i32 %10, 255
  %12 = trunc i32 %11 to i8
  %13 = getelementptr inbounds [2 x i8], ptr %3, i64 0, i64 0
  store i8 %12, ptr %13, align 2
  %14 = load i16, ptr %3, align 2
  ret i16 %14
}

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_get_active_config_descriptor(ptr noundef %0, ptr noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca [8 x i8], align 1
  %8 = alloca ptr, align 8
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
  store ptr %1, ptr %5, align 8
  %11 = call ptr @malloc(i64 noundef 40) #7
  store ptr %11, ptr %6, align 8
  store ptr null, ptr %8, align 8
  store i32 0, ptr %9, align 4
  br label %12

12:                                               ; preds = %2
  br label %13

13:                                               ; preds = %12
  %14 = load ptr, ptr %6, align 8
  %15 = icmp ne ptr %14, null
  br i1 %15, label %17, label %16

16:                                               ; preds = %13
  store i32 -11, ptr %3, align 4
  br label %89

17:                                               ; preds = %13
  %18 = load ptr, ptr @usbi_backend, align 8
  %19 = getelementptr inbounds %struct.usbi_os_backend, ptr %18, i32 0, i32 7
  %20 = load ptr, ptr %19, align 8
  %21 = load ptr, ptr %4, align 8
  %22 = getelementptr inbounds [8 x i8], ptr %7, i64 0, i64 0
  %23 = call i32 %20(ptr noundef %21, ptr noundef %22, i64 noundef 8, ptr noundef %9)
  store i32 %23, ptr %10, align 4
  %24 = load i32, ptr %10, align 4
  %25 = icmp slt i32 %24, 0
  br i1 %25, label %26, label %27

26:                                               ; preds = %17
  br label %81

27:                                               ; preds = %17
  %28 = getelementptr inbounds [8 x i8], ptr %7, i64 0, i64 0
  %29 = load ptr, ptr %6, align 8
  %30 = load i32, ptr %9, align 4
  %31 = call i32 @usbi_parse_descriptor(ptr noundef %28, ptr noundef @.str, ptr noundef %29, i32 noundef %30)
  %32 = load ptr, ptr %6, align 8
  %33 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %32, i32 0, i32 2
  %34 = load i16, ptr %33, align 2
  %35 = zext i16 %34 to i64
  %36 = call ptr @malloc(i64 noundef %35) #7
  store ptr %36, ptr %8, align 8
  %37 = load ptr, ptr %8, align 8
  %38 = icmp ne ptr %37, null
  br i1 %38, label %40, label %39

39:                                               ; preds = %27
  store i32 -11, ptr %10, align 4
  br label %81

40:                                               ; preds = %27
  %41 = load ptr, ptr @usbi_backend, align 8
  %42 = getelementptr inbounds %struct.usbi_os_backend, ptr %41, i32 0, i32 7
  %43 = load ptr, ptr %42, align 8
  %44 = load ptr, ptr %4, align 8
  %45 = load ptr, ptr %8, align 8
  %46 = load ptr, ptr %6, align 8
  %47 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %46, i32 0, i32 2
  %48 = load i16, ptr %47, align 2
  %49 = zext i16 %48 to i64
  %50 = call i32 %43(ptr noundef %44, ptr noundef %45, i64 noundef %49, ptr noundef %9)
  store i32 %50, ptr %10, align 4
  %51 = load i32, ptr %10, align 4
  %52 = icmp slt i32 %51, 0
  br i1 %52, label %53, label %54

53:                                               ; preds = %40
  br label %81

54:                                               ; preds = %40
  %55 = load ptr, ptr %4, align 8
  %56 = getelementptr inbounds %struct.libusb_device, ptr %55, i32 0, i32 2
  %57 = load ptr, ptr %56, align 8
  %58 = load ptr, ptr %6, align 8
  %59 = load ptr, ptr %8, align 8
  %60 = load i32, ptr %9, align 4
  %61 = call i32 @parse_configuration(ptr noundef %57, ptr noundef %58, ptr noundef %59, i32 noundef %60)
  store i32 %61, ptr %10, align 4
  %62 = load i32, ptr %10, align 4
  %63 = icmp slt i32 %62, 0
  br i1 %63, label %64, label %69

64:                                               ; preds = %54
  %65 = load ptr, ptr %4, align 8
  %66 = getelementptr inbounds %struct.libusb_device, ptr %65, i32 0, i32 2
  %67 = load ptr, ptr %66, align 8
  %68 = load i32, ptr %10, align 4
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %67, i32 noundef 3, ptr noundef @__FUNCTION__.libusb_get_active_config_descriptor, ptr noundef @.str.1, i32 noundef %68)
  br label %81

69:                                               ; preds = %54
  %70 = load i32, ptr %10, align 4
  %71 = icmp sgt i32 %70, 0
  br i1 %71, label %72, label %76

72:                                               ; preds = %69
  %73 = load ptr, ptr %4, align 8
  %74 = getelementptr inbounds %struct.libusb_device, ptr %73, i32 0, i32 2
  %75 = load ptr, ptr %74, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %75, i32 noundef 2, ptr noundef @__FUNCTION__.libusb_get_active_config_descriptor, ptr noundef @.str.2)
  br label %76

76:                                               ; preds = %72, %69
  br label %77

77:                                               ; preds = %76
  %78 = load ptr, ptr %8, align 8
  call void @free(ptr noundef %78)
  %79 = load ptr, ptr %6, align 8
  %80 = load ptr, ptr %5, align 8
  store ptr %79, ptr %80, align 8
  store i32 0, ptr %3, align 4
  br label %89

81:                                               ; preds = %64, %53, %39, %26
  %82 = load ptr, ptr %6, align 8
  call void @free(ptr noundef %82)
  %83 = load ptr, ptr %8, align 8
  %84 = icmp ne ptr %83, null
  br i1 %84, label %85, label %87

85:                                               ; preds = %81
  %86 = load ptr, ptr %8, align 8
  call void @free(ptr noundef %86)
  br label %87

87:                                               ; preds = %85, %81
  %88 = load i32, ptr %10, align 4
  store i32 %88, ptr %3, align 4
  br label %89

89:                                               ; preds = %87, %77, %16
  %90 = load i32, ptr %3, align 4
  ret i32 %90
}

; Function Attrs: allocsize(0)
declare ptr @malloc(i64 noundef) #3

; Function Attrs: noinline nounwind optnone uwtable
define internal i32 @parse_configuration(ptr noundef %0, ptr noundef %1, ptr noundef %2, i32 noundef %3) #0 {
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i64, align 8
  %14 = alloca %struct.usb_descriptor_header, align 1
  %15 = alloca ptr, align 8
  %16 = alloca i32, align 4
  %17 = alloca ptr, align 8
  store ptr %0, ptr %6, align 8
  store ptr %1, ptr %7, align 8
  store ptr %2, ptr %8, align 8
  store i32 %3, ptr %9, align 4
  %18 = load ptr, ptr %8, align 8
  %19 = load ptr, ptr %7, align 8
  %20 = load i32, ptr %9, align 4
  %21 = call i32 @usbi_parse_descriptor(ptr noundef %18, ptr noundef @.str.3, ptr noundef %19, i32 noundef %20)
  %22 = load ptr, ptr %7, align 8
  %23 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %22, i32 0, i32 2
  %24 = load i16, ptr %23, align 2
  %25 = zext i16 %24 to i32
  store i32 %25, ptr %12, align 4
  %26 = load ptr, ptr %7, align 8
  %27 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %26, i32 0, i32 3
  %28 = load i8, ptr %27, align 4
  %29 = zext i8 %28 to i32
  %30 = icmp sgt i32 %29, 32
  br i1 %30, label %31, label %37

31:                                               ; preds = %4
  %32 = load ptr, ptr %6, align 8
  %33 = load ptr, ptr %7, align 8
  %34 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %33, i32 0, i32 3
  %35 = load i8, ptr %34, align 4
  %36 = zext i8 %35 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %32, i32 noundef 3, ptr noundef @__FUNCTION__.parse_configuration, ptr noundef @.str.4, i32 noundef %36)
  store i32 -1, ptr %5, align 4
  br label %211

37:                                               ; preds = %4
  %38 = load ptr, ptr %7, align 8
  %39 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %38, i32 0, i32 3
  %40 = load i8, ptr %39, align 4
  %41 = zext i8 %40 to i64
  %42 = mul i64 %41, 16
  store i64 %42, ptr %13, align 8
  %43 = load i64, ptr %13, align 8
  %44 = call ptr @malloc(i64 noundef %43) #7
  store ptr %44, ptr %15, align 8
  %45 = load ptr, ptr %15, align 8
  %46 = load ptr, ptr %7, align 8
  %47 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %46, i32 0, i32 8
  store ptr %45, ptr %47, align 8
  %48 = load ptr, ptr %7, align 8
  %49 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %48, i32 0, i32 8
  %50 = load ptr, ptr %49, align 8
  %51 = icmp ne ptr %50, null
  br i1 %51, label %53, label %52

52:                                               ; preds = %37
  store i32 -11, ptr %5, align 4
  br label %211

53:                                               ; preds = %37
  %54 = load ptr, ptr %15, align 8
  %55 = load i64, ptr %13, align 8
  %56 = load ptr, ptr %15, align 8
  %57 = call i64 @llvm.objectsize.i64.p0(ptr %56, i1 false, i1 true, i1 false)
  %58 = call ptr @__memset_chk(ptr noundef %54, i32 noundef 0, i64 noundef %55, i64 noundef %57) #6
  %59 = load ptr, ptr %7, align 8
  %60 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %59, i32 0, i32 0
  %61 = load i8, ptr %60, align 8
  %62 = zext i8 %61 to i32
  %63 = load ptr, ptr %8, align 8
  %64 = sext i32 %62 to i64
  %65 = getelementptr inbounds i8, ptr %63, i64 %64
  store ptr %65, ptr %8, align 8
  %66 = load ptr, ptr %7, align 8
  %67 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %66, i32 0, i32 0
  %68 = load i8, ptr %67, align 8
  %69 = zext i8 %68 to i32
  %70 = load i32, ptr %12, align 4
  %71 = sub nsw i32 %70, %69
  store i32 %71, ptr %12, align 4
  %72 = load ptr, ptr %7, align 8
  %73 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %72, i32 0, i32 9
  store ptr null, ptr %73, align 8
  %74 = load ptr, ptr %7, align 8
  %75 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %74, i32 0, i32 10
  store i32 0, ptr %75, align 8
  store i32 0, ptr %10, align 4
  br label %76

76:                                               ; preds = %203, %53
  %77 = load i32, ptr %10, align 4
  %78 = load ptr, ptr %7, align 8
  %79 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %78, i32 0, i32 3
  %80 = load i8, ptr %79, align 4
  %81 = zext i8 %80 to i32
  %82 = icmp slt i32 %77, %81
  br i1 %82, label %83, label %206

83:                                               ; preds = %76
  %84 = load ptr, ptr %8, align 8
  store ptr %84, ptr %17, align 8
  br label %85

85:                                               ; preds = %129, %83
  %86 = load i32, ptr %12, align 4
  %87 = icmp sge i32 %86, 2
  br i1 %87, label %88, label %141

88:                                               ; preds = %85
  %89 = load ptr, ptr %8, align 8
  %90 = call i32 @usbi_parse_descriptor(ptr noundef %89, ptr noundef @.str.5, ptr noundef %14, i32 noundef 0)
  %91 = getelementptr inbounds %struct.usb_descriptor_header, ptr %14, i32 0, i32 0
  %92 = load i8, ptr %91, align 1
  %93 = zext i8 %92 to i32
  %94 = load i32, ptr %12, align 4
  %95 = icmp sgt i32 %93, %94
  br i1 %95, label %101, label %96

96:                                               ; preds = %88
  %97 = getelementptr inbounds %struct.usb_descriptor_header, ptr %14, i32 0, i32 0
  %98 = load i8, ptr %97, align 1
  %99 = zext i8 %98 to i32
  %100 = icmp slt i32 %99, 2
  br i1 %100, label %101, label %106

101:                                              ; preds = %96, %88
  %102 = load ptr, ptr %6, align 8
  %103 = getelementptr inbounds %struct.usb_descriptor_header, ptr %14, i32 0, i32 0
  %104 = load i8, ptr %103, align 1
  %105 = zext i8 %104 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %102, i32 noundef 3, ptr noundef @__FUNCTION__.parse_configuration, ptr noundef @.str.6, i32 noundef %105)
  store i32 -1, ptr %11, align 4
  br label %208

106:                                              ; preds = %96
  %107 = getelementptr inbounds %struct.usb_descriptor_header, ptr %14, i32 0, i32 1
  %108 = load i8, ptr %107, align 1
  %109 = zext i8 %108 to i32
  %110 = icmp eq i32 %109, 5
  br i1 %110, label %126, label %111

111:                                              ; preds = %106
  %112 = getelementptr inbounds %struct.usb_descriptor_header, ptr %14, i32 0, i32 1
  %113 = load i8, ptr %112, align 1
  %114 = zext i8 %113 to i32
  %115 = icmp eq i32 %114, 4
  br i1 %115, label %126, label %116

116:                                              ; preds = %111
  %117 = getelementptr inbounds %struct.usb_descriptor_header, ptr %14, i32 0, i32 1
  %118 = load i8, ptr %117, align 1
  %119 = zext i8 %118 to i32
  %120 = icmp eq i32 %119, 2
  br i1 %120, label %126, label %121

121:                                              ; preds = %116
  %122 = getelementptr inbounds %struct.usb_descriptor_header, ptr %14, i32 0, i32 1
  %123 = load i8, ptr %122, align 1
  %124 = zext i8 %123 to i32
  %125 = icmp eq i32 %124, 1
  br i1 %125, label %126, label %127

126:                                              ; preds = %121, %116, %111, %106
  br label %141

127:                                              ; preds = %121
  br label %128

128:                                              ; preds = %127
  br label %129

129:                                              ; preds = %128
  %130 = getelementptr inbounds %struct.usb_descriptor_header, ptr %14, i32 0, i32 0
  %131 = load i8, ptr %130, align 1
  %132 = zext i8 %131 to i32
  %133 = load ptr, ptr %8, align 8
  %134 = sext i32 %132 to i64
  %135 = getelementptr inbounds i8, ptr %133, i64 %134
  store ptr %135, ptr %8, align 8
  %136 = getelementptr inbounds %struct.usb_descriptor_header, ptr %14, i32 0, i32 0
  %137 = load i8, ptr %136, align 1
  %138 = zext i8 %137 to i32
  %139 = load i32, ptr %12, align 4
  %140 = sub nsw i32 %139, %138
  store i32 %140, ptr %12, align 4
  br label %85, !llvm.loop !8

141:                                              ; preds = %126, %85
  %142 = load ptr, ptr %8, align 8
  %143 = load ptr, ptr %17, align 8
  %144 = ptrtoint ptr %142 to i64
  %145 = ptrtoint ptr %143 to i64
  %146 = sub i64 %144, %145
  %147 = trunc i64 %146 to i32
  store i32 %147, ptr %16, align 4
  %148 = load i32, ptr %16, align 4
  %149 = icmp ne i32 %148, 0
  br i1 %149, label %150, label %182

150:                                              ; preds = %141
  %151 = load ptr, ptr %7, align 8
  %152 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %151, i32 0, i32 10
  %153 = load i32, ptr %152, align 8
  %154 = icmp ne i32 %153, 0
  br i1 %154, label %181, label %155

155:                                              ; preds = %150
  %156 = load i32, ptr %16, align 4
  %157 = sext i32 %156 to i64
  %158 = call ptr @malloc(i64 noundef %157) #7
  %159 = load ptr, ptr %7, align 8
  %160 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %159, i32 0, i32 9
  store ptr %158, ptr %160, align 8
  %161 = load ptr, ptr %7, align 8
  %162 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %161, i32 0, i32 9
  %163 = load ptr, ptr %162, align 8
  %164 = icmp ne ptr %163, null
  br i1 %164, label %166, label %165

165:                                              ; preds = %155
  store i32 -11, ptr %11, align 4
  br label %208

166:                                              ; preds = %155
  %167 = load ptr, ptr %7, align 8
  %168 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %167, i32 0, i32 9
  %169 = load ptr, ptr %168, align 8
  %170 = load ptr, ptr %17, align 8
  %171 = load i32, ptr %16, align 4
  %172 = sext i32 %171 to i64
  %173 = load ptr, ptr %7, align 8
  %174 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %173, i32 0, i32 9
  %175 = load ptr, ptr %174, align 8
  %176 = call i64 @llvm.objectsize.i64.p0(ptr %175, i1 false, i1 true, i1 false)
  %177 = call ptr @__memcpy_chk(ptr noundef %169, ptr noundef %170, i64 noundef %172, i64 noundef %176) #6
  %178 = load i32, ptr %16, align 4
  %179 = load ptr, ptr %7, align 8
  %180 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %179, i32 0, i32 10
  store i32 %178, ptr %180, align 8
  br label %181

181:                                              ; preds = %166, %150
  br label %182

182:                                              ; preds = %181, %141
  %183 = load ptr, ptr %6, align 8
  %184 = load ptr, ptr %15, align 8
  %185 = load i32, ptr %10, align 4
  %186 = sext i32 %185 to i64
  %187 = getelementptr inbounds %struct.libusb_interface, ptr %184, i64 %186
  %188 = load ptr, ptr %8, align 8
  %189 = load i32, ptr %12, align 4
  %190 = load i32, ptr %9, align 4
  %191 = call i32 @parse_interface(ptr noundef %183, ptr noundef %187, ptr noundef %188, i32 noundef %189, i32 noundef %190)
  store i32 %191, ptr %11, align 4
  %192 = load i32, ptr %11, align 4
  %193 = icmp slt i32 %192, 0
  br i1 %193, label %194, label %195

194:                                              ; preds = %182
  br label %208

195:                                              ; preds = %182
  %196 = load i32, ptr %11, align 4
  %197 = load ptr, ptr %8, align 8
  %198 = sext i32 %196 to i64
  %199 = getelementptr inbounds i8, ptr %197, i64 %198
  store ptr %199, ptr %8, align 8
  %200 = load i32, ptr %11, align 4
  %201 = load i32, ptr %12, align 4
  %202 = sub nsw i32 %201, %200
  store i32 %202, ptr %12, align 4
  br label %203

203:                                              ; preds = %195
  %204 = load i32, ptr %10, align 4
  %205 = add nsw i32 %204, 1
  store i32 %205, ptr %10, align 4
  br label %76, !llvm.loop !9

206:                                              ; preds = %76
  %207 = load i32, ptr %12, align 4
  store i32 %207, ptr %5, align 4
  br label %211

208:                                              ; preds = %194, %165, %101
  %209 = load ptr, ptr %7, align 8
  call void @clear_configuration(ptr noundef %209)
  %210 = load i32, ptr %11, align 4
  store i32 %210, ptr %5, align 4
  br label %211

211:                                              ; preds = %208, %206, %52, %31
  %212 = load i32, ptr %5, align 4
  ret i32 %212
}

declare void @usbi_log(ptr noundef, i32 noundef, ptr noundef, ptr noundef, ...) #4

declare void @free(ptr noundef) #4

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_get_config_descriptor(ptr noundef %0, i8 noundef zeroext %1, ptr noundef %2) #0 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i8, align 1
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  %9 = alloca [8 x i8], align 1
  %10 = alloca ptr, align 8
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  store ptr %0, ptr %5, align 8
  store i8 %1, ptr %6, align 1
  store ptr %2, ptr %7, align 8
  store ptr null, ptr %10, align 8
  store i32 0, ptr %11, align 4
  br label %13

13:                                               ; preds = %3
  br label %14

14:                                               ; preds = %13
  %15 = load i8, ptr %6, align 1
  %16 = zext i8 %15 to i32
  %17 = load ptr, ptr %5, align 8
  %18 = getelementptr inbounds %struct.libusb_device, ptr %17, i32 0, i32 5
  %19 = load i8, ptr %18, align 2
  %20 = zext i8 %19 to i32
  %21 = icmp sge i32 %16, %20
  br i1 %21, label %22, label %23

22:                                               ; preds = %14
  store i32 -5, ptr %4, align 4
  br label %102

23:                                               ; preds = %14
  %24 = call ptr @malloc(i64 noundef 40) #7
  store ptr %24, ptr %8, align 8
  %25 = load ptr, ptr %8, align 8
  %26 = icmp ne ptr %25, null
  br i1 %26, label %28, label %27

27:                                               ; preds = %23
  store i32 -11, ptr %4, align 4
  br label %102

28:                                               ; preds = %23
  %29 = load ptr, ptr @usbi_backend, align 8
  %30 = getelementptr inbounds %struct.usbi_os_backend, ptr %29, i32 0, i32 8
  %31 = load ptr, ptr %30, align 8
  %32 = load ptr, ptr %5, align 8
  %33 = load i8, ptr %6, align 1
  %34 = getelementptr inbounds [8 x i8], ptr %9, i64 0, i64 0
  %35 = call i32 %31(ptr noundef %32, i8 noundef zeroext %33, ptr noundef %34, i64 noundef 8, ptr noundef %11)
  store i32 %35, ptr %12, align 4
  %36 = load i32, ptr %12, align 4
  %37 = icmp slt i32 %36, 0
  br i1 %37, label %38, label %39

38:                                               ; preds = %28
  br label %94

39:                                               ; preds = %28
  %40 = getelementptr inbounds [8 x i8], ptr %9, i64 0, i64 0
  %41 = load ptr, ptr %8, align 8
  %42 = load i32, ptr %11, align 4
  %43 = call i32 @usbi_parse_descriptor(ptr noundef %40, ptr noundef @.str, ptr noundef %41, i32 noundef %42)
  %44 = load ptr, ptr %8, align 8
  %45 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %44, i32 0, i32 2
  %46 = load i16, ptr %45, align 2
  %47 = zext i16 %46 to i64
  %48 = call ptr @malloc(i64 noundef %47) #7
  store ptr %48, ptr %10, align 8
  %49 = load ptr, ptr %10, align 8
  %50 = icmp ne ptr %49, null
  br i1 %50, label %52, label %51

51:                                               ; preds = %39
  store i32 -11, ptr %12, align 4
  br label %94

52:                                               ; preds = %39
  store i32 0, ptr %11, align 4
  %53 = load ptr, ptr @usbi_backend, align 8
  %54 = getelementptr inbounds %struct.usbi_os_backend, ptr %53, i32 0, i32 8
  %55 = load ptr, ptr %54, align 8
  %56 = load ptr, ptr %5, align 8
  %57 = load i8, ptr %6, align 1
  %58 = load ptr, ptr %10, align 8
  %59 = load ptr, ptr %8, align 8
  %60 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %59, i32 0, i32 2
  %61 = load i16, ptr %60, align 2
  %62 = zext i16 %61 to i64
  %63 = call i32 %55(ptr noundef %56, i8 noundef zeroext %57, ptr noundef %58, i64 noundef %62, ptr noundef %11)
  store i32 %63, ptr %12, align 4
  %64 = load i32, ptr %12, align 4
  %65 = icmp slt i32 %64, 0
  br i1 %65, label %66, label %67

66:                                               ; preds = %52
  br label %94

67:                                               ; preds = %52
  %68 = load ptr, ptr %5, align 8
  %69 = getelementptr inbounds %struct.libusb_device, ptr %68, i32 0, i32 2
  %70 = load ptr, ptr %69, align 8
  %71 = load ptr, ptr %8, align 8
  %72 = load ptr, ptr %10, align 8
  %73 = load i32, ptr %11, align 4
  %74 = call i32 @parse_configuration(ptr noundef %70, ptr noundef %71, ptr noundef %72, i32 noundef %73)
  store i32 %74, ptr %12, align 4
  %75 = load i32, ptr %12, align 4
  %76 = icmp slt i32 %75, 0
  br i1 %76, label %77, label %82

77:                                               ; preds = %67
  %78 = load ptr, ptr %5, align 8
  %79 = getelementptr inbounds %struct.libusb_device, ptr %78, i32 0, i32 2
  %80 = load ptr, ptr %79, align 8
  %81 = load i32, ptr %12, align 4
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %80, i32 noundef 3, ptr noundef @__FUNCTION__.libusb_get_config_descriptor, ptr noundef @.str.1, i32 noundef %81)
  br label %94

82:                                               ; preds = %67
  %83 = load i32, ptr %12, align 4
  %84 = icmp sgt i32 %83, 0
  br i1 %84, label %85, label %89

85:                                               ; preds = %82
  %86 = load ptr, ptr %5, align 8
  %87 = getelementptr inbounds %struct.libusb_device, ptr %86, i32 0, i32 2
  %88 = load ptr, ptr %87, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %88, i32 noundef 2, ptr noundef @__FUNCTION__.libusb_get_config_descriptor, ptr noundef @.str.2)
  br label %89

89:                                               ; preds = %85, %82
  br label %90

90:                                               ; preds = %89
  %91 = load ptr, ptr %10, align 8
  call void @free(ptr noundef %91)
  %92 = load ptr, ptr %8, align 8
  %93 = load ptr, ptr %7, align 8
  store ptr %92, ptr %93, align 8
  store i32 0, ptr %4, align 4
  br label %102

94:                                               ; preds = %77, %66, %51, %38
  %95 = load ptr, ptr %8, align 8
  call void @free(ptr noundef %95)
  %96 = load ptr, ptr %10, align 8
  %97 = icmp ne ptr %96, null
  br i1 %97, label %98, label %100

98:                                               ; preds = %94
  %99 = load ptr, ptr %10, align 8
  call void @free(ptr noundef %99)
  br label %100

100:                                              ; preds = %98, %94
  %101 = load i32, ptr %12, align 4
  store i32 %101, ptr %4, align 4
  br label %102

102:                                              ; preds = %100, %90, %27, %22
  %103 = load i32, ptr %4, align 4
  ret i32 %103
}

; Function Attrs: noinline nounwind optnone uwtable
define hidden i32 @usbi_get_config_index_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr noundef %2) #0 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i8, align 1
  %7 = alloca ptr, align 8
  %8 = alloca i8, align 1
  %9 = alloca [6 x i8], align 1
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  store ptr %0, ptr %5, align 8
  store i8 %1, ptr %6, align 1
  store ptr %2, ptr %7, align 8
  br label %12

12:                                               ; preds = %3
  br label %13

13:                                               ; preds = %12
  store i8 0, ptr %8, align 1
  br label %14

14:                                               ; preds = %46, %13
  %15 = load i8, ptr %8, align 1
  %16 = zext i8 %15 to i32
  %17 = load ptr, ptr %5, align 8
  %18 = getelementptr inbounds %struct.libusb_device, ptr %17, i32 0, i32 5
  %19 = load i8, ptr %18, align 2
  %20 = zext i8 %19 to i32
  %21 = icmp slt i32 %16, %20
  br i1 %21, label %22, label %49

22:                                               ; preds = %14
  %23 = load ptr, ptr @usbi_backend, align 8
  %24 = getelementptr inbounds %struct.usbi_os_backend, ptr %23, i32 0, i32 8
  %25 = load ptr, ptr %24, align 8
  %26 = load ptr, ptr %5, align 8
  %27 = load i8, ptr %8, align 1
  %28 = getelementptr inbounds [6 x i8], ptr %9, i64 0, i64 0
  %29 = call i32 %25(ptr noundef %26, i8 noundef zeroext %27, ptr noundef %28, i64 noundef 6, ptr noundef %10)
  store i32 %29, ptr %11, align 4
  %30 = load i32, ptr %11, align 4
  %31 = icmp slt i32 %30, 0
  br i1 %31, label %32, label %34

32:                                               ; preds = %22
  %33 = load i32, ptr %11, align 4
  store i32 %33, ptr %4, align 4
  br label %51

34:                                               ; preds = %22
  %35 = getelementptr inbounds [6 x i8], ptr %9, i64 0, i64 5
  %36 = load i8, ptr %35, align 1
  %37 = zext i8 %36 to i32
  %38 = load i8, ptr %6, align 1
  %39 = zext i8 %38 to i32
  %40 = icmp eq i32 %37, %39
  br i1 %40, label %41, label %45

41:                                               ; preds = %34
  %42 = load i8, ptr %8, align 1
  %43 = zext i8 %42 to i32
  %44 = load ptr, ptr %7, align 8
  store i32 %43, ptr %44, align 4
  store i32 0, ptr %4, align 4
  br label %51

45:                                               ; preds = %34
  br label %46

46:                                               ; preds = %45
  %47 = load i8, ptr %8, align 1
  %48 = add i8 %47, 1
  store i8 %48, ptr %8, align 1
  br label %14, !llvm.loop !10

49:                                               ; preds = %14
  %50 = load ptr, ptr %7, align 8
  store i32 -1, ptr %50, align 4
  store i32 0, ptr %4, align 4
  br label %51

51:                                               ; preds = %49, %41, %32
  %52 = load i32, ptr %4, align 4
  ret i32 %52
}

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_get_config_descriptor_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr noundef %2) #0 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i8, align 1
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  store ptr %0, ptr %5, align 8
  store i8 %1, ptr %6, align 1
  store ptr %2, ptr %7, align 8
  %10 = load ptr, ptr %5, align 8
  %11 = load i8, ptr %6, align 1
  %12 = call i32 @usbi_get_config_index_by_value(ptr noundef %10, i8 noundef zeroext %11, ptr noundef %8)
  store i32 %12, ptr %9, align 4
  %13 = load i32, ptr %9, align 4
  %14 = icmp slt i32 %13, 0
  br i1 %14, label %15, label %17

15:                                               ; preds = %3
  %16 = load i32, ptr %9, align 4
  store i32 %16, ptr %4, align 4
  br label %27

17:                                               ; preds = %3
  %18 = load i32, ptr %8, align 4
  %19 = icmp eq i32 %18, -1
  br i1 %19, label %20, label %21

20:                                               ; preds = %17
  store i32 -5, ptr %4, align 4
  br label %27

21:                                               ; preds = %17
  %22 = load ptr, ptr %5, align 8
  %23 = load i32, ptr %8, align 4
  %24 = trunc i32 %23 to i8
  %25 = load ptr, ptr %7, align 8
  %26 = call i32 @libusb_get_config_descriptor(ptr noundef %22, i8 noundef zeroext %24, ptr noundef %25)
  store i32 %26, ptr %4, align 4
  br label %27

27:                                               ; preds = %21, %20, %15
  %28 = load i32, ptr %4, align 4
  ret i32 %28
}

; Function Attrs: noinline nounwind optnone uwtable
define void @libusb_free_config_descriptor(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  %3 = load ptr, ptr %2, align 8
  %4 = icmp ne ptr %3, null
  br i1 %4, label %6, label %5

5:                                                ; preds = %1
  br label %9

6:                                                ; preds = %1
  %7 = load ptr, ptr %2, align 8
  call void @clear_configuration(ptr noundef %7)
  %8 = load ptr, ptr %2, align 8
  call void @free(ptr noundef %8)
  br label %9

9:                                                ; preds = %6, %5
  ret void
}

; Function Attrs: noinline nounwind optnone uwtable
define internal void @clear_configuration(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  store ptr %0, ptr %2, align 8
  %4 = load ptr, ptr %2, align 8
  %5 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %4, i32 0, i32 8
  %6 = load ptr, ptr %5, align 8
  %7 = icmp ne ptr %6, null
  br i1 %7, label %8, label %30

8:                                                ; preds = %1
  store i32 0, ptr %3, align 4
  br label %9

9:                                                ; preds = %23, %8
  %10 = load i32, ptr %3, align 4
  %11 = load ptr, ptr %2, align 8
  %12 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %11, i32 0, i32 3
  %13 = load i8, ptr %12, align 4
  %14 = zext i8 %13 to i32
  %15 = icmp slt i32 %10, %14
  br i1 %15, label %16, label %26

16:                                               ; preds = %9
  %17 = load ptr, ptr %2, align 8
  %18 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %17, i32 0, i32 8
  %19 = load ptr, ptr %18, align 8
  %20 = load i32, ptr %3, align 4
  %21 = sext i32 %20 to i64
  %22 = getelementptr inbounds %struct.libusb_interface, ptr %19, i64 %21
  call void @clear_interface(ptr noundef %22)
  br label %23

23:                                               ; preds = %16
  %24 = load i32, ptr %3, align 4
  %25 = add nsw i32 %24, 1
  store i32 %25, ptr %3, align 4
  br label %9, !llvm.loop !11

26:                                               ; preds = %9
  %27 = load ptr, ptr %2, align 8
  %28 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %27, i32 0, i32 8
  %29 = load ptr, ptr %28, align 8
  call void @free(ptr noundef %29)
  br label %30

30:                                               ; preds = %26, %1
  %31 = load ptr, ptr %2, align 8
  %32 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %31, i32 0, i32 9
  %33 = load ptr, ptr %32, align 8
  %34 = icmp ne ptr %33, null
  br i1 %34, label %35, label %39

35:                                               ; preds = %30
  %36 = load ptr, ptr %2, align 8
  %37 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %36, i32 0, i32 9
  %38 = load ptr, ptr %37, align 8
  call void @free(ptr noundef %38)
  br label %39

39:                                               ; preds = %35, %30
  ret void
}

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_get_string_descriptor_ascii(ptr noundef %0, i8 noundef zeroext %1, ptr noundef %2, i32 noundef %3) #0 {
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca i8, align 1
  %8 = alloca ptr, align 8
  %9 = alloca i32, align 4
  %10 = alloca [255 x i8], align 16
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  %14 = alloca i16, align 2
  store ptr %0, ptr %6, align 8
  store i8 %1, ptr %7, align 1
  store ptr %2, ptr %8, align 8
  store i32 %3, ptr %9, align 4
  %15 = load i8, ptr %7, align 1
  %16 = zext i8 %15 to i32
  %17 = icmp eq i32 %16, 0
  br i1 %17, label %18, label %19

18:                                               ; preds = %4
  store i32 -2, ptr %5, align 4
  br label %109

19:                                               ; preds = %4
  %20 = load ptr, ptr %6, align 8
  %21 = getelementptr inbounds [255 x i8], ptr %10, i64 0, i64 0
  %22 = call i32 @libusb_get_string_descriptor(ptr noundef %20, i8 noundef zeroext 0, i16 noundef zeroext 0, ptr noundef %21, i32 noundef 255)
  store i32 %22, ptr %11, align 4
  %23 = load i32, ptr %11, align 4
  %24 = icmp slt i32 %23, 0
  br i1 %24, label %25, label %27

25:                                               ; preds = %19
  %26 = load i32, ptr %11, align 4
  store i32 %26, ptr %5, align 4
  br label %109

27:                                               ; preds = %19
  %28 = load i32, ptr %11, align 4
  %29 = icmp slt i32 %28, 4
  br i1 %29, label %30, label %31

30:                                               ; preds = %27
  store i32 -1, ptr %5, align 4
  br label %109

31:                                               ; preds = %27
  %32 = getelementptr inbounds [255 x i8], ptr %10, i64 0, i64 2
  %33 = load i8, ptr %32, align 2
  %34 = zext i8 %33 to i32
  %35 = getelementptr inbounds [255 x i8], ptr %10, i64 0, i64 3
  %36 = load i8, ptr %35, align 1
  %37 = zext i8 %36 to i32
  %38 = shl i32 %37, 8
  %39 = or i32 %34, %38
  %40 = trunc i32 %39 to i16
  store i16 %40, ptr %14, align 2
  %41 = load ptr, ptr %6, align 8
  %42 = load i8, ptr %7, align 1
  %43 = load i16, ptr %14, align 2
  %44 = getelementptr inbounds [255 x i8], ptr %10, i64 0, i64 0
  %45 = call i32 @libusb_get_string_descriptor(ptr noundef %41, i8 noundef zeroext %42, i16 noundef zeroext %43, ptr noundef %44, i32 noundef 255)
  store i32 %45, ptr %11, align 4
  %46 = load i32, ptr %11, align 4
  %47 = icmp slt i32 %46, 0
  br i1 %47, label %48, label %50

48:                                               ; preds = %31
  %49 = load i32, ptr %11, align 4
  store i32 %49, ptr %5, align 4
  br label %109

50:                                               ; preds = %31
  %51 = getelementptr inbounds [255 x i8], ptr %10, i64 0, i64 1
  %52 = load i8, ptr %51, align 1
  %53 = zext i8 %52 to i32
  %54 = icmp ne i32 %53, 3
  br i1 %54, label %55, label %56

55:                                               ; preds = %50
  store i32 -1, ptr %5, align 4
  br label %109

56:                                               ; preds = %50
  %57 = getelementptr inbounds [255 x i8], ptr %10, i64 0, i64 0
  %58 = load i8, ptr %57, align 16
  %59 = zext i8 %58 to i32
  %60 = load i32, ptr %11, align 4
  %61 = icmp sgt i32 %59, %60
  br i1 %61, label %62, label %63

62:                                               ; preds = %56
  store i32 -1, ptr %5, align 4
  br label %109

63:                                               ; preds = %56
  store i32 0, ptr %13, align 4
  store i32 2, ptr %12, align 4
  br label %64

64:                                               ; preds = %100, %63
  %65 = load i32, ptr %12, align 4
  %66 = getelementptr inbounds [255 x i8], ptr %10, i64 0, i64 0
  %67 = load i8, ptr %66, align 16
  %68 = zext i8 %67 to i32
  %69 = icmp slt i32 %65, %68
  br i1 %69, label %70, label %103

70:                                               ; preds = %64
  %71 = load i32, ptr %13, align 4
  %72 = load i32, ptr %9, align 4
  %73 = sub nsw i32 %72, 1
  %74 = icmp sge i32 %71, %73
  br i1 %74, label %75, label %76

75:                                               ; preds = %70
  br label %103

76:                                               ; preds = %70
  %77 = load i32, ptr %12, align 4
  %78 = add nsw i32 %77, 1
  %79 = sext i32 %78 to i64
  %80 = getelementptr inbounds [255 x i8], ptr %10, i64 0, i64 %79
  %81 = load i8, ptr %80, align 1
  %82 = icmp ne i8 %81, 0
  br i1 %82, label %83, label %89

83:                                               ; preds = %76
  %84 = load ptr, ptr %8, align 8
  %85 = load i32, ptr %13, align 4
  %86 = add nsw i32 %85, 1
  store i32 %86, ptr %13, align 4
  %87 = sext i32 %85 to i64
  %88 = getelementptr inbounds i8, ptr %84, i64 %87
  store i8 63, ptr %88, align 1
  br label %99

89:                                               ; preds = %76
  %90 = load i32, ptr %12, align 4
  %91 = sext i32 %90 to i64
  %92 = getelementptr inbounds [255 x i8], ptr %10, i64 0, i64 %91
  %93 = load i8, ptr %92, align 1
  %94 = load ptr, ptr %8, align 8
  %95 = load i32, ptr %13, align 4
  %96 = add nsw i32 %95, 1
  store i32 %96, ptr %13, align 4
  %97 = sext i32 %95 to i64
  %98 = getelementptr inbounds i8, ptr %94, i64 %97
  store i8 %93, ptr %98, align 1
  br label %99

99:                                               ; preds = %89, %83
  br label %100

100:                                              ; preds = %99
  %101 = load i32, ptr %12, align 4
  %102 = add nsw i32 %101, 2
  store i32 %102, ptr %12, align 4
  br label %64, !llvm.loop !12

103:                                              ; preds = %75, %64
  %104 = load ptr, ptr %8, align 8
  %105 = load i32, ptr %13, align 4
  %106 = sext i32 %105 to i64
  %107 = getelementptr inbounds i8, ptr %104, i64 %106
  store i8 0, ptr %107, align 1
  %108 = load i32, ptr %13, align 4
  store i32 %108, ptr %5, align 4
  br label %109

109:                                              ; preds = %103, %62, %55, %48, %30, %25, %18
  %110 = load i32, ptr %5, align 4
  ret i32 %110
}

; Function Attrs: noinline nounwind optnone uwtable
define internal i32 @libusb_get_string_descriptor(ptr noundef %0, i8 noundef zeroext %1, i16 noundef zeroext %2, ptr noundef %3, i32 noundef %4) #0 {
  %6 = alloca ptr, align 8
  %7 = alloca i8, align 1
  %8 = alloca i16, align 2
  %9 = alloca ptr, align 8
  %10 = alloca i32, align 4
  store ptr %0, ptr %6, align 8
  store i8 %1, ptr %7, align 1
  store i16 %2, ptr %8, align 2
  store ptr %3, ptr %9, align 8
  store i32 %4, ptr %10, align 4
  %11 = load ptr, ptr %6, align 8
  %12 = load i8, ptr %7, align 1
  %13 = zext i8 %12 to i32
  %14 = or i32 768, %13
  %15 = trunc i32 %14 to i16
  %16 = load i16, ptr %8, align 2
  %17 = load ptr, ptr %9, align 8
  %18 = load i32, ptr %10, align 4
  %19 = trunc i32 %18 to i16
  %20 = call i32 @libusb_control_transfer(ptr noundef %11, i8 noundef zeroext -128, i8 noundef zeroext 6, i16 noundef zeroext %15, i16 noundef zeroext %16, ptr noundef %17, i16 noundef zeroext %19, i32 noundef 1000)
  ret i32 %20
}

; Function Attrs: nounwind
declare ptr @__memset_chk(ptr noundef, i32 noundef, i64 noundef, i64 noundef) #1

; Function Attrs: noinline nounwind optnone uwtable
define internal i32 @parse_interface(ptr noundef %0, ptr noundef %1, ptr noundef %2, i32 noundef %3, i32 noundef %4) #0 {
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  %9 = alloca ptr, align 8
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  %14 = alloca i32, align 4
  %15 = alloca i32, align 4
  %16 = alloca i64, align 8
  %17 = alloca %struct.usb_descriptor_header, align 1
  %18 = alloca ptr, align 8
  %19 = alloca ptr, align 8
  %20 = alloca ptr, align 8
  %21 = alloca ptr, align 8
  store ptr %0, ptr %7, align 8
  store ptr %1, ptr %8, align 8
  store ptr %2, ptr %9, align 8
  store i32 %3, ptr %10, align 4
  store i32 %4, ptr %11, align 4
  store i32 0, ptr %15, align 4
  %22 = load ptr, ptr %8, align 8
  %23 = getelementptr inbounds %struct.libusb_interface, ptr %22, i32 0, i32 1
  store i32 0, ptr %23, align 8
  br label %24

24:                                               ; preds = %291, %5
  %25 = load i32, ptr %10, align 4
  %26 = icmp sge i32 %25, 9
  br i1 %26, label %27, label %292

27:                                               ; preds = %24
  %28 = load ptr, ptr %8, align 8
  %29 = getelementptr inbounds %struct.libusb_interface, ptr %28, i32 0, i32 0
  %30 = load ptr, ptr %29, align 8
  store ptr %30, ptr %20, align 8
  %31 = load ptr, ptr %20, align 8
  %32 = load ptr, ptr %8, align 8
  %33 = getelementptr inbounds %struct.libusb_interface, ptr %32, i32 0, i32 1
  %34 = load i32, ptr %33, align 8
  %35 = add nsw i32 %34, 1
  %36 = sext i32 %35 to i64
  %37 = mul i64 40, %36
  %38 = call ptr @realloc(ptr noundef %31, i64 noundef %37) #8
  store ptr %38, ptr %20, align 8
  %39 = load ptr, ptr %20, align 8
  %40 = icmp ne ptr %39, null
  br i1 %40, label %42, label %41

41:                                               ; preds = %27
  store i32 -11, ptr %14, align 4
  br label %294

42:                                               ; preds = %27
  %43 = load ptr, ptr %20, align 8
  %44 = load ptr, ptr %8, align 8
  %45 = getelementptr inbounds %struct.libusb_interface, ptr %44, i32 0, i32 0
  store ptr %43, ptr %45, align 8
  %46 = load ptr, ptr %20, align 8
  %47 = load ptr, ptr %8, align 8
  %48 = getelementptr inbounds %struct.libusb_interface, ptr %47, i32 0, i32 1
  %49 = load i32, ptr %48, align 8
  %50 = sext i32 %49 to i64
  %51 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %46, i64 %50
  store ptr %51, ptr %18, align 8
  %52 = load ptr, ptr %8, align 8
  %53 = getelementptr inbounds %struct.libusb_interface, ptr %52, i32 0, i32 1
  %54 = load i32, ptr %53, align 8
  %55 = add nsw i32 %54, 1
  store i32 %55, ptr %53, align 8
  %56 = load ptr, ptr %9, align 8
  %57 = load ptr, ptr %18, align 8
  %58 = call i32 @usbi_parse_descriptor(ptr noundef %56, ptr noundef @.str.7, ptr noundef %57, i32 noundef 0)
  %59 = load ptr, ptr %18, align 8
  %60 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %59, i32 0, i32 10
  store ptr null, ptr %60, align 8
  %61 = load ptr, ptr %18, align 8
  %62 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %61, i32 0, i32 11
  store i32 0, ptr %62, align 8
  %63 = load ptr, ptr %18, align 8
  %64 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %63, i32 0, i32 9
  store ptr null, ptr %64, align 8
  %65 = load ptr, ptr %18, align 8
  %66 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %65, i32 0, i32 0
  %67 = load i8, ptr %66, align 8
  %68 = zext i8 %67 to i32
  %69 = load ptr, ptr %9, align 8
  %70 = sext i32 %68 to i64
  %71 = getelementptr inbounds i8, ptr %69, i64 %70
  store ptr %71, ptr %9, align 8
  %72 = load ptr, ptr %18, align 8
  %73 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %72, i32 0, i32 0
  %74 = load i8, ptr %73, align 8
  %75 = zext i8 %74 to i32
  %76 = load i32, ptr %15, align 4
  %77 = add nsw i32 %76, %75
  store i32 %77, ptr %15, align 4
  %78 = load ptr, ptr %18, align 8
  %79 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %78, i32 0, i32 0
  %80 = load i8, ptr %79, align 8
  %81 = zext i8 %80 to i32
  %82 = load i32, ptr %10, align 4
  %83 = sub nsw i32 %82, %81
  store i32 %83, ptr %10, align 4
  %84 = load ptr, ptr %9, align 8
  store ptr %84, ptr %19, align 8
  br label %85

85:                                               ; preds = %121, %42
  %86 = load i32, ptr %10, align 4
  %87 = icmp sge i32 %86, 2
  br i1 %87, label %88, label %138

88:                                               ; preds = %85
  %89 = load ptr, ptr %9, align 8
  %90 = call i32 @usbi_parse_descriptor(ptr noundef %89, ptr noundef @.str.5, ptr noundef %17, i32 noundef 0)
  %91 = getelementptr inbounds %struct.usb_descriptor_header, ptr %17, i32 0, i32 0
  %92 = load i8, ptr %91, align 1
  %93 = zext i8 %92 to i32
  %94 = icmp slt i32 %93, 2
  br i1 %94, label %95, label %100

95:                                               ; preds = %88
  %96 = load ptr, ptr %7, align 8
  %97 = getelementptr inbounds %struct.usb_descriptor_header, ptr %17, i32 0, i32 0
  %98 = load i8, ptr %97, align 1
  %99 = zext i8 %98 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %96, i32 noundef 3, ptr noundef @__FUNCTION__.parse_interface, ptr noundef @.str.8, i32 noundef %99)
  store i32 -1, ptr %14, align 4
  br label %294

100:                                              ; preds = %88
  %101 = getelementptr inbounds %struct.usb_descriptor_header, ptr %17, i32 0, i32 1
  %102 = load i8, ptr %101, align 1
  %103 = zext i8 %102 to i32
  %104 = icmp eq i32 %103, 4
  br i1 %104, label %120, label %105

105:                                              ; preds = %100
  %106 = getelementptr inbounds %struct.usb_descriptor_header, ptr %17, i32 0, i32 1
  %107 = load i8, ptr %106, align 1
  %108 = zext i8 %107 to i32
  %109 = icmp eq i32 %108, 5
  br i1 %109, label %120, label %110

110:                                              ; preds = %105
  %111 = getelementptr inbounds %struct.usb_descriptor_header, ptr %17, i32 0, i32 1
  %112 = load i8, ptr %111, align 1
  %113 = zext i8 %112 to i32
  %114 = icmp eq i32 %113, 2
  br i1 %114, label %120, label %115

115:                                              ; preds = %110
  %116 = getelementptr inbounds %struct.usb_descriptor_header, ptr %17, i32 0, i32 1
  %117 = load i8, ptr %116, align 1
  %118 = zext i8 %117 to i32
  %119 = icmp eq i32 %118, 1
  br i1 %119, label %120, label %121

120:                                              ; preds = %115, %110, %105, %100
  br label %138

121:                                              ; preds = %115
  %122 = getelementptr inbounds %struct.usb_descriptor_header, ptr %17, i32 0, i32 0
  %123 = load i8, ptr %122, align 1
  %124 = zext i8 %123 to i32
  %125 = load ptr, ptr %9, align 8
  %126 = sext i32 %124 to i64
  %127 = getelementptr inbounds i8, ptr %125, i64 %126
  store ptr %127, ptr %9, align 8
  %128 = getelementptr inbounds %struct.usb_descriptor_header, ptr %17, i32 0, i32 0
  %129 = load i8, ptr %128, align 1
  %130 = zext i8 %129 to i32
  %131 = load i32, ptr %15, align 4
  %132 = add nsw i32 %131, %130
  store i32 %132, ptr %15, align 4
  %133 = getelementptr inbounds %struct.usb_descriptor_header, ptr %17, i32 0, i32 0
  %134 = load i8, ptr %133, align 1
  %135 = zext i8 %134 to i32
  %136 = load i32, ptr %10, align 4
  %137 = sub nsw i32 %136, %135
  store i32 %137, ptr %10, align 4
  br label %85, !llvm.loop !13

138:                                              ; preds = %120, %85
  %139 = load ptr, ptr %9, align 8
  %140 = load ptr, ptr %19, align 8
  %141 = ptrtoint ptr %139 to i64
  %142 = ptrtoint ptr %140 to i64
  %143 = sub i64 %141, %142
  %144 = trunc i64 %143 to i32
  store i32 %144, ptr %13, align 4
  %145 = load i32, ptr %13, align 4
  %146 = icmp ne i32 %145, 0
  br i1 %146, label %147, label %173

147:                                              ; preds = %138
  %148 = load i32, ptr %13, align 4
  %149 = sext i32 %148 to i64
  %150 = call ptr @malloc(i64 noundef %149) #7
  %151 = load ptr, ptr %18, align 8
  %152 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %151, i32 0, i32 10
  store ptr %150, ptr %152, align 8
  %153 = load ptr, ptr %18, align 8
  %154 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %153, i32 0, i32 10
  %155 = load ptr, ptr %154, align 8
  %156 = icmp ne ptr %155, null
  br i1 %156, label %158, label %157

157:                                              ; preds = %147
  store i32 -11, ptr %14, align 4
  br label %294

158:                                              ; preds = %147
  %159 = load ptr, ptr %18, align 8
  %160 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %159, i32 0, i32 10
  %161 = load ptr, ptr %160, align 8
  %162 = load ptr, ptr %19, align 8
  %163 = load i32, ptr %13, align 4
  %164 = sext i32 %163 to i64
  %165 = load ptr, ptr %18, align 8
  %166 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %165, i32 0, i32 10
  %167 = load ptr, ptr %166, align 8
  %168 = call i64 @llvm.objectsize.i64.p0(ptr %167, i1 false, i1 true, i1 false)
  %169 = call ptr @__memcpy_chk(ptr noundef %161, ptr noundef %162, i64 noundef %164, i64 noundef %168) #6
  %170 = load i32, ptr %13, align 4
  %171 = load ptr, ptr %18, align 8
  %172 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %171, i32 0, i32 11
  store i32 %170, ptr %172, align 8
  br label %173

173:                                              ; preds = %158, %138
  %174 = load i32, ptr %10, align 4
  %175 = icmp sge i32 %174, 2
  br i1 %175, label %176, label %191

176:                                              ; preds = %173
  %177 = load ptr, ptr %9, align 8
  %178 = call i32 @usbi_parse_descriptor(ptr noundef %177, ptr noundef @.str.5, ptr noundef %17, i32 noundef 0)
  %179 = getelementptr inbounds %struct.usb_descriptor_header, ptr %17, i32 0, i32 1
  %180 = load i8, ptr %179, align 1
  %181 = zext i8 %180 to i32
  %182 = icmp eq i32 %181, 2
  br i1 %182, label %188, label %183

183:                                              ; preds = %176
  %184 = getelementptr inbounds %struct.usb_descriptor_header, ptr %17, i32 0, i32 1
  %185 = load i8, ptr %184, align 1
  %186 = zext i8 %185 to i32
  %187 = icmp eq i32 %186, 1
  br i1 %187, label %188, label %190

188:                                              ; preds = %183, %176
  %189 = load i32, ptr %15, align 4
  store i32 %189, ptr %6, align 4
  br label %297

190:                                              ; preds = %183
  br label %191

191:                                              ; preds = %190, %173
  %192 = load ptr, ptr %18, align 8
  %193 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %192, i32 0, i32 4
  %194 = load i8, ptr %193, align 4
  %195 = zext i8 %194 to i32
  %196 = icmp sgt i32 %195, 32
  br i1 %196, label %197, label %203

197:                                              ; preds = %191
  %198 = load ptr, ptr %7, align 8
  %199 = load ptr, ptr %18, align 8
  %200 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %199, i32 0, i32 4
  %201 = load i8, ptr %200, align 4
  %202 = zext i8 %201 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %198, i32 noundef 3, ptr noundef @__FUNCTION__.parse_interface, ptr noundef @.str.9, i32 noundef %202)
  store i32 -1, ptr %14, align 4
  br label %294

203:                                              ; preds = %191
  %204 = load ptr, ptr %18, align 8
  %205 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %204, i32 0, i32 4
  %206 = load i8, ptr %205, align 4
  %207 = zext i8 %206 to i32
  %208 = icmp sgt i32 %207, 0
  br i1 %208, label %209, label %274

209:                                              ; preds = %203
  %210 = load ptr, ptr %18, align 8
  %211 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %210, i32 0, i32 4
  %212 = load i8, ptr %211, align 4
  %213 = zext i8 %212 to i64
  %214 = mul i64 %213, 32
  store i64 %214, ptr %16, align 8
  %215 = load i64, ptr %16, align 8
  %216 = call ptr @malloc(i64 noundef %215) #7
  store ptr %216, ptr %21, align 8
  %217 = load ptr, ptr %21, align 8
  %218 = load ptr, ptr %18, align 8
  %219 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %218, i32 0, i32 9
  store ptr %217, ptr %219, align 8
  %220 = load ptr, ptr %21, align 8
  %221 = icmp ne ptr %220, null
  br i1 %221, label %223, label %222

222:                                              ; preds = %209
  store i32 -11, ptr %14, align 4
  br label %294

223:                                              ; preds = %209
  %224 = load ptr, ptr %21, align 8
  %225 = load i64, ptr %16, align 8
  %226 = load ptr, ptr %21, align 8
  %227 = call i64 @llvm.objectsize.i64.p0(ptr %226, i1 false, i1 true, i1 false)
  %228 = call ptr @__memset_chk(ptr noundef %224, i32 noundef 0, i64 noundef %225, i64 noundef %227) #6
  store i32 0, ptr %12, align 4
  br label %229

229:                                              ; preds = %270, %223
  %230 = load i32, ptr %12, align 4
  %231 = load ptr, ptr %18, align 8
  %232 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %231, i32 0, i32 4
  %233 = load i8, ptr %232, align 4
  %234 = zext i8 %233 to i32
  %235 = icmp slt i32 %230, %234
  br i1 %235, label %236, label %273

236:                                              ; preds = %229
  %237 = load ptr, ptr %9, align 8
  %238 = call i32 @usbi_parse_descriptor(ptr noundef %237, ptr noundef @.str.5, ptr noundef %17, i32 noundef 0)
  %239 = getelementptr inbounds %struct.usb_descriptor_header, ptr %17, i32 0, i32 0
  %240 = load i8, ptr %239, align 1
  %241 = zext i8 %240 to i32
  %242 = load i32, ptr %10, align 4
  %243 = icmp sgt i32 %241, %242
  br i1 %243, label %244, label %246

244:                                              ; preds = %236
  %245 = load ptr, ptr %7, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %245, i32 noundef 3, ptr noundef @__FUNCTION__.parse_interface, ptr noundef @.str.10)
  store i32 -1, ptr %14, align 4
  br label %294

246:                                              ; preds = %236
  %247 = load ptr, ptr %7, align 8
  %248 = load ptr, ptr %21, align 8
  %249 = load i32, ptr %12, align 4
  %250 = sext i32 %249 to i64
  %251 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %248, i64 %250
  %252 = load ptr, ptr %9, align 8
  %253 = load i32, ptr %10, align 4
  %254 = load i32, ptr %11, align 4
  %255 = call i32 @parse_endpoint(ptr noundef %247, ptr noundef %251, ptr noundef %252, i32 noundef %253, i32 noundef %254)
  store i32 %255, ptr %14, align 4
  %256 = load i32, ptr %14, align 4
  %257 = icmp slt i32 %256, 0
  br i1 %257, label %258, label %259

258:                                              ; preds = %246
  br label %294

259:                                              ; preds = %246
  %260 = load i32, ptr %14, align 4
  %261 = load ptr, ptr %9, align 8
  %262 = sext i32 %260 to i64
  %263 = getelementptr inbounds i8, ptr %261, i64 %262
  store ptr %263, ptr %9, align 8
  %264 = load i32, ptr %14, align 4
  %265 = load i32, ptr %15, align 4
  %266 = add nsw i32 %265, %264
  store i32 %266, ptr %15, align 4
  %267 = load i32, ptr %14, align 4
  %268 = load i32, ptr %10, align 4
  %269 = sub nsw i32 %268, %267
  store i32 %269, ptr %10, align 4
  br label %270

270:                                              ; preds = %259
  %271 = load i32, ptr %12, align 4
  %272 = add nsw i32 %271, 1
  store i32 %272, ptr %12, align 4
  br label %229, !llvm.loop !14

273:                                              ; preds = %229
  br label %274

274:                                              ; preds = %273, %203
  %275 = load ptr, ptr %9, align 8
  store ptr %275, ptr %18, align 8
  %276 = load i32, ptr %10, align 4
  %277 = icmp slt i32 %276, 9
  br i1 %277, label %289, label %278

278:                                              ; preds = %274
  %279 = load ptr, ptr %18, align 8
  %280 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %279, i32 0, i32 1
  %281 = load i8, ptr %280, align 1
  %282 = zext i8 %281 to i32
  %283 = icmp ne i32 %282, 4
  br i1 %283, label %289, label %284

284:                                              ; preds = %278
  %285 = load ptr, ptr %18, align 8
  %286 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %285, i32 0, i32 3
  %287 = load i8, ptr %286, align 1
  %288 = icmp ne i8 %287, 0
  br i1 %288, label %291, label %289

289:                                              ; preds = %284, %278, %274
  %290 = load i32, ptr %15, align 4
  store i32 %290, ptr %6, align 4
  br label %297

291:                                              ; preds = %284
  br label %24, !llvm.loop !15

292:                                              ; preds = %24
  %293 = load i32, ptr %15, align 4
  store i32 %293, ptr %6, align 4
  br label %297

294:                                              ; preds = %258, %244, %222, %197, %157, %95, %41
  %295 = load ptr, ptr %8, align 8
  call void @clear_interface(ptr noundef %295)
  %296 = load i32, ptr %14, align 4
  store i32 %296, ptr %6, align 4
  br label %297

297:                                              ; preds = %294, %292, %289, %188
  %298 = load i32, ptr %6, align 4
  ret i32 %298
}

; Function Attrs: allocsize(1)
declare ptr @realloc(ptr noundef, i64 noundef) #5

; Function Attrs: noinline nounwind optnone uwtable
define internal i32 @parse_endpoint(ptr noundef %0, ptr noundef %1, ptr noundef %2, i32 noundef %3, i32 noundef %4) #0 {
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  %9 = alloca ptr, align 8
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca %struct.usb_descriptor_header, align 1
  %13 = alloca ptr, align 8
  %14 = alloca ptr, align 8
  %15 = alloca i32, align 4
  %16 = alloca i32, align 4
  store ptr %0, ptr %7, align 8
  store ptr %1, ptr %8, align 8
  store ptr %2, ptr %9, align 8
  store i32 %3, ptr %10, align 4
  store i32 %4, ptr %11, align 4
  store i32 0, ptr %15, align 4
  %17 = load ptr, ptr %9, align 8
  %18 = call i32 @usbi_parse_descriptor(ptr noundef %17, ptr noundef @.str.5, ptr noundef %12, i32 noundef 0)
  %19 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 0
  %20 = load i8, ptr %19, align 1
  %21 = zext i8 %20 to i32
  %22 = load i32, ptr %10, align 4
  %23 = icmp sgt i32 %21, %22
  br i1 %23, label %24, label %26

24:                                               ; preds = %5
  %25 = load ptr, ptr %7, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %25, i32 noundef 3, ptr noundef @__FUNCTION__.parse_endpoint, ptr noundef @.str.10)
  store i32 -1, ptr %6, align 4
  br label %170

26:                                               ; preds = %5
  %27 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 1
  %28 = load i8, ptr %27, align 1
  %29 = zext i8 %28 to i32
  %30 = icmp ne i32 %29, 5
  br i1 %30, label %31, label %37

31:                                               ; preds = %26
  %32 = load ptr, ptr %7, align 8
  %33 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 1
  %34 = load i8, ptr %33, align 1
  %35 = zext i8 %34 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %32, i32 noundef 3, ptr noundef @__FUNCTION__.parse_endpoint, ptr noundef @.str.11, i32 noundef %35, i32 noundef 5)
  %36 = load i32, ptr %15, align 4
  store i32 %36, ptr %6, align 4
  br label %170

37:                                               ; preds = %26
  %38 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 0
  %39 = load i8, ptr %38, align 1
  %40 = zext i8 %39 to i32
  %41 = icmp sge i32 %40, 9
  br i1 %41, label %42, label %47

42:                                               ; preds = %37
  %43 = load ptr, ptr %9, align 8
  %44 = load ptr, ptr %8, align 8
  %45 = load i32, ptr %11, align 4
  %46 = call i32 @usbi_parse_descriptor(ptr noundef %43, ptr noundef @.str.12, ptr noundef %44, i32 noundef %45)
  br label %58

47:                                               ; preds = %37
  %48 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 0
  %49 = load i8, ptr %48, align 1
  %50 = zext i8 %49 to i32
  %51 = icmp sge i32 %50, 7
  br i1 %51, label %52, label %57

52:                                               ; preds = %47
  %53 = load ptr, ptr %9, align 8
  %54 = load ptr, ptr %8, align 8
  %55 = load i32, ptr %11, align 4
  %56 = call i32 @usbi_parse_descriptor(ptr noundef %53, ptr noundef @.str.13, ptr noundef %54, i32 noundef %55)
  br label %57

57:                                               ; preds = %52, %47
  br label %58

58:                                               ; preds = %57, %42
  %59 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 0
  %60 = load i8, ptr %59, align 1
  %61 = zext i8 %60 to i32
  %62 = load ptr, ptr %9, align 8
  %63 = sext i32 %61 to i64
  %64 = getelementptr inbounds i8, ptr %62, i64 %63
  store ptr %64, ptr %9, align 8
  %65 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 0
  %66 = load i8, ptr %65, align 1
  %67 = zext i8 %66 to i32
  %68 = load i32, ptr %10, align 4
  %69 = sub nsw i32 %68, %67
  store i32 %69, ptr %10, align 4
  %70 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 0
  %71 = load i8, ptr %70, align 1
  %72 = zext i8 %71 to i32
  %73 = load i32, ptr %15, align 4
  %74 = add nsw i32 %73, %72
  store i32 %74, ptr %15, align 4
  %75 = load ptr, ptr %9, align 8
  store ptr %75, ptr %14, align 8
  br label %76

76:                                               ; preds = %114, %58
  %77 = load i32, ptr %10, align 4
  %78 = icmp sge i32 %77, 2
  br i1 %78, label %79, label %131

79:                                               ; preds = %76
  %80 = load ptr, ptr %9, align 8
  %81 = call i32 @usbi_parse_descriptor(ptr noundef %80, ptr noundef @.str.5, ptr noundef %12, i32 noundef 0)
  %82 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 0
  %83 = load i8, ptr %82, align 1
  %84 = zext i8 %83 to i32
  %85 = icmp slt i32 %84, 2
  br i1 %85, label %86, label %91

86:                                               ; preds = %79
  %87 = load ptr, ptr %7, align 8
  %88 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 0
  %89 = load i8, ptr %88, align 1
  %90 = zext i8 %89 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %87, i32 noundef 3, ptr noundef @__FUNCTION__.parse_endpoint, ptr noundef @.str.14, i32 noundef %90)
  store i32 -1, ptr %6, align 4
  br label %170

91:                                               ; preds = %79
  %92 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 1
  %93 = load i8, ptr %92, align 1
  %94 = zext i8 %93 to i32
  %95 = icmp eq i32 %94, 5
  br i1 %95, label %111, label %96

96:                                               ; preds = %91
  %97 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 1
  %98 = load i8, ptr %97, align 1
  %99 = zext i8 %98 to i32
  %100 = icmp eq i32 %99, 4
  br i1 %100, label %111, label %101

101:                                              ; preds = %96
  %102 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 1
  %103 = load i8, ptr %102, align 1
  %104 = zext i8 %103 to i32
  %105 = icmp eq i32 %104, 2
  br i1 %105, label %111, label %106

106:                                              ; preds = %101
  %107 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 1
  %108 = load i8, ptr %107, align 1
  %109 = zext i8 %108 to i32
  %110 = icmp eq i32 %109, 1
  br i1 %110, label %111, label %112

111:                                              ; preds = %106, %101, %96, %91
  br label %131

112:                                              ; preds = %106
  br label %113

113:                                              ; preds = %112
  br label %114

114:                                              ; preds = %113
  %115 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 0
  %116 = load i8, ptr %115, align 1
  %117 = zext i8 %116 to i32
  %118 = load ptr, ptr %9, align 8
  %119 = sext i32 %117 to i64
  %120 = getelementptr inbounds i8, ptr %118, i64 %119
  store ptr %120, ptr %9, align 8
  %121 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 0
  %122 = load i8, ptr %121, align 1
  %123 = zext i8 %122 to i32
  %124 = load i32, ptr %10, align 4
  %125 = sub nsw i32 %124, %123
  store i32 %125, ptr %10, align 4
  %126 = getelementptr inbounds %struct.usb_descriptor_header, ptr %12, i32 0, i32 0
  %127 = load i8, ptr %126, align 1
  %128 = zext i8 %127 to i32
  %129 = load i32, ptr %15, align 4
  %130 = add nsw i32 %129, %128
  store i32 %130, ptr %15, align 4
  br label %76, !llvm.loop !16

131:                                              ; preds = %111, %76
  %132 = load ptr, ptr %9, align 8
  %133 = load ptr, ptr %14, align 8
  %134 = ptrtoint ptr %132 to i64
  %135 = ptrtoint ptr %133 to i64
  %136 = sub i64 %134, %135
  %137 = trunc i64 %136 to i32
  store i32 %137, ptr %16, align 4
  %138 = load i32, ptr %16, align 4
  %139 = icmp ne i32 %138, 0
  br i1 %139, label %146, label %140

140:                                              ; preds = %131
  %141 = load ptr, ptr %8, align 8
  %142 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %141, i32 0, i32 8
  store ptr null, ptr %142, align 8
  %143 = load ptr, ptr %8, align 8
  %144 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %143, i32 0, i32 9
  store i32 0, ptr %144, align 8
  %145 = load i32, ptr %15, align 4
  store i32 %145, ptr %6, align 4
  br label %170

146:                                              ; preds = %131
  %147 = load i32, ptr %16, align 4
  %148 = sext i32 %147 to i64
  %149 = call ptr @malloc(i64 noundef %148) #7
  store ptr %149, ptr %13, align 8
  %150 = load ptr, ptr %13, align 8
  %151 = load ptr, ptr %8, align 8
  %152 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %151, i32 0, i32 8
  store ptr %150, ptr %152, align 8
  %153 = load ptr, ptr %13, align 8
  %154 = icmp ne ptr %153, null
  br i1 %154, label %158, label %155

155:                                              ; preds = %146
  %156 = load ptr, ptr %8, align 8
  %157 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %156, i32 0, i32 9
  store i32 0, ptr %157, align 8
  store i32 -11, ptr %6, align 4
  br label %170

158:                                              ; preds = %146
  %159 = load ptr, ptr %13, align 8
  %160 = load ptr, ptr %14, align 8
  %161 = load i32, ptr %16, align 4
  %162 = sext i32 %161 to i64
  %163 = load ptr, ptr %13, align 8
  %164 = call i64 @llvm.objectsize.i64.p0(ptr %163, i1 false, i1 true, i1 false)
  %165 = call ptr @__memcpy_chk(ptr noundef %159, ptr noundef %160, i64 noundef %162, i64 noundef %164) #6
  %166 = load i32, ptr %16, align 4
  %167 = load ptr, ptr %8, align 8
  %168 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %167, i32 0, i32 9
  store i32 %166, ptr %168, align 8
  %169 = load i32, ptr %15, align 4
  store i32 %169, ptr %6, align 4
  br label %170

170:                                              ; preds = %158, %155, %140, %86, %31, %24
  %171 = load i32, ptr %6, align 4
  ret i32 %171
}

; Function Attrs: noinline nounwind optnone uwtable
define internal void @clear_interface(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  %6 = load ptr, ptr %2, align 8
  %7 = getelementptr inbounds %struct.libusb_interface, ptr %6, i32 0, i32 0
  %8 = load ptr, ptr %7, align 8
  %9 = icmp ne ptr %8, null
  br i1 %9, label %10, label %69

10:                                               ; preds = %1
  store i32 0, ptr %3, align 4
  br label %11

11:                                               ; preds = %60, %10
  %12 = load i32, ptr %3, align 4
  %13 = load ptr, ptr %2, align 8
  %14 = getelementptr inbounds %struct.libusb_interface, ptr %13, i32 0, i32 1
  %15 = load i32, ptr %14, align 8
  %16 = icmp slt i32 %12, %15
  br i1 %16, label %17, label %63

17:                                               ; preds = %11
  %18 = load ptr, ptr %2, align 8
  %19 = getelementptr inbounds %struct.libusb_interface, ptr %18, i32 0, i32 0
  %20 = load ptr, ptr %19, align 8
  %21 = load i32, ptr %3, align 4
  %22 = sext i32 %21 to i64
  %23 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %20, i64 %22
  store ptr %23, ptr %5, align 8
  %24 = load ptr, ptr %5, align 8
  %25 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %24, i32 0, i32 10
  %26 = load ptr, ptr %25, align 8
  %27 = icmp ne ptr %26, null
  br i1 %27, label %28, label %32

28:                                               ; preds = %17
  %29 = load ptr, ptr %5, align 8
  %30 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %29, i32 0, i32 10
  %31 = load ptr, ptr %30, align 8
  call void @free(ptr noundef %31)
  br label %32

32:                                               ; preds = %28, %17
  %33 = load ptr, ptr %5, align 8
  %34 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %33, i32 0, i32 9
  %35 = load ptr, ptr %34, align 8
  %36 = icmp ne ptr %35, null
  br i1 %36, label %37, label %59

37:                                               ; preds = %32
  store i32 0, ptr %4, align 4
  br label %38

38:                                               ; preds = %52, %37
  %39 = load i32, ptr %4, align 4
  %40 = load ptr, ptr %5, align 8
  %41 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %40, i32 0, i32 4
  %42 = load i8, ptr %41, align 4
  %43 = zext i8 %42 to i32
  %44 = icmp slt i32 %39, %43
  br i1 %44, label %45, label %55

45:                                               ; preds = %38
  %46 = load ptr, ptr %5, align 8
  %47 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %46, i32 0, i32 9
  %48 = load ptr, ptr %47, align 8
  %49 = load i32, ptr %4, align 4
  %50 = sext i32 %49 to i64
  %51 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %48, i64 %50
  call void @clear_endpoint(ptr noundef %51)
  br label %52

52:                                               ; preds = %45
  %53 = load i32, ptr %4, align 4
  %54 = add nsw i32 %53, 1
  store i32 %54, ptr %4, align 4
  br label %38, !llvm.loop !17

55:                                               ; preds = %38
  %56 = load ptr, ptr %5, align 8
  %57 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %56, i32 0, i32 9
  %58 = load ptr, ptr %57, align 8
  call void @free(ptr noundef %58)
  br label %59

59:                                               ; preds = %55, %32
  br label %60

60:                                               ; preds = %59
  %61 = load i32, ptr %3, align 4
  %62 = add nsw i32 %61, 1
  store i32 %62, ptr %3, align 4
  br label %11, !llvm.loop !18

63:                                               ; preds = %11
  %64 = load ptr, ptr %2, align 8
  %65 = getelementptr inbounds %struct.libusb_interface, ptr %64, i32 0, i32 0
  %66 = load ptr, ptr %65, align 8
  call void @free(ptr noundef %66)
  %67 = load ptr, ptr %2, align 8
  %68 = getelementptr inbounds %struct.libusb_interface, ptr %67, i32 0, i32 0
  store ptr null, ptr %68, align 8
  br label %69

69:                                               ; preds = %63, %1
  ret void
}

; Function Attrs: noinline nounwind optnone uwtable
define internal void @clear_endpoint(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %3, i32 0, i32 8
  %5 = load ptr, ptr %4, align 8
  %6 = icmp ne ptr %5, null
  br i1 %6, label %7, label %11

7:                                                ; preds = %1
  %8 = load ptr, ptr %2, align 8
  %9 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %8, i32 0, i32 8
  %10 = load ptr, ptr %9, align 8
  call void @free(ptr noundef %10)
  br label %11

11:                                               ; preds = %7, %1
  ret void
}

declare i32 @libusb_control_transfer(ptr noundef, i8 noundef zeroext, i8 noundef zeroext, i16 noundef zeroext, i16 noundef zeroext, ptr noundef, i16 noundef zeroext, i32 noundef) #4

attributes #0 = { noinline nounwind optnone uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { allocsize(0) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #4 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #5 = { allocsize(1) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind }
attributes #7 = { allocsize(0) }
attributes #8 = { allocsize(1) }

!llvm.module.flags = !{!0, !1, !2, !3, !4}
!llvm.ident = !{!5}

!0 = !{i32 2, !"SDK Version", [2 x i32] [i32 15, i32 5]}
!1 = !{i32 1, !"wchar_size", i32 4}
!2 = !{i32 8, !"PIC Level", i32 2}
!3 = !{i32 7, !"uwtable", i32 2}
!4 = !{i32 7, !"frame-pointer", i32 2}
!5 = !{!"Apple clang version 17.0.0 (clang-1700.0.13.5)"}
!6 = distinct !{!6, !7}
!7 = !{!"llvm.loop.mustprogress"}
!8 = distinct !{!8, !7}
!9 = distinct !{!9, !7}
!10 = distinct !{!10, !7}
!11 = distinct !{!11, !7}
!12 = distinct !{!12, !7}
!13 = distinct !{!13, !7}
!14 = distinct !{!14, !7}
!15 = distinct !{!15, !7}
!16 = distinct !{!16, !7}
!17 = distinct !{!17, !7}
!18 = distinct !{!18, !7}
