; ModuleID = '/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/source/libusb-1.0.9/libusb/core.c'
source_filename = "/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/source/libusb-1.0.9/libusb/core.c"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-apple-macosx10.13.0"

%struct.usbi_os_backend = type { ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, i64, i64, i64, i64 }
%struct.libusb_version = type { i16, i16, i16, i16, ptr, ptr }
%struct._opaque_pthread_mutex_t = type { i64, [56 x i8] }
%struct.timeval = type { i64, i32 }
%struct.discovered_devs = type { i64, i64, [0 x ptr] }
%struct.libusb_device = type { %struct._opaque_pthread_mutex_t, i32, ptr, i8, i8, i8, i32, %struct.list_head, i64, [0 x i8] }
%struct.list_head = type { ptr, ptr }
%struct.libusb_context = type { i32, i32, [2 x i32], %struct.list_head, %struct._opaque_pthread_mutex_t, %struct.list_head, %struct._opaque_pthread_mutex_t, %struct.list_head, %struct._opaque_pthread_mutex_t, %struct.list_head, %struct._opaque_pthread_mutex_t, i32, %struct._opaque_pthread_mutex_t, ptr, ptr, ptr, %struct._opaque_pthread_mutex_t, i32, %struct._opaque_pthread_mutex_t, %struct._opaque_pthread_cond_t }
%struct._opaque_pthread_cond_t = type { i64, [40 x i8] }
%struct.__va_list_tag = type { i32, i32, ptr, ptr }
%struct.libusb_endpoint_descriptor = type { i8, i8, i8, i8, i16, i8, i8, i8, ptr, i32 }
%struct.libusb_config_descriptor = type { i8, i8, i16, i8, i8, i8, i8, i8, ptr, ptr, i32 }
%struct.libusb_interface = type { ptr, i32 }
%struct.libusb_interface_descriptor = type { i8, i8, i8, i8, i8, i8, i8, i8, i8, ptr, ptr, i32 }
%struct.libusb_device_handle = type { %struct._opaque_pthread_mutex_t, i64, %struct.list_head, ptr, [0 x i8] }
%struct.libusb_device_descriptor = type { i8, i8, i16, i8, i8, i8, i8, i16, i16, i16, i8, i8, i8, i8 }
%struct.usbi_transfer = type { i32, %struct.list_head, %struct.timeval, i32, i8, %struct._opaque_pthread_mutex_t }
%struct.libusb_transfer = type { ptr, i8, i8, i8, i32, i32, i32, i32, ptr, ptr, ptr, i32, [0 x %struct.libusb_iso_packet_descriptor] }
%struct.libusb_iso_packet_descriptor = type { i32, i32, i32 }

@darwin_backend = external constant %struct.usbi_os_backend, align 8
@usbi_backend = hidden constant ptr @darwin_backend, align 8
@.str = private unnamed_addr constant [1 x i8] zeroinitializer, align 1
@libusb_version_internal = hidden constant %struct.libusb_version { i16 1, i16 0, i16 9, i16 0, ptr @.str, ptr @.str }, align 8
@usbi_default_context = hidden global ptr null, align 8
@__FUNCTION__.usbi_sanitize_device = private unnamed_addr constant [21 x i8] c"usbi_sanitize_device\00", align 1
@.str.1 = private unnamed_addr constant [24 x i8] c"too many configurations\00", align 1
@__FUNCTION__.libusb_get_max_packet_size = private unnamed_addr constant [27 x i8] c"libusb_get_max_packet_size\00", align 1
@.str.2 = private unnamed_addr constant [44 x i8] c"could not retrieve active config descriptor\00", align 1
@__FUNCTION__.libusb_get_max_iso_packet_size = private unnamed_addr constant [31 x i8] c"libusb_get_max_iso_packet_size\00", align 1
@__FUNCTION__.usbi_fd_notification = private unnamed_addr constant [21 x i8] c"usbi_fd_notification\00", align 1
@.str.3 = private unnamed_addr constant [33 x i8] c"internal signalling write failed\00", align 1
@.str.4 = private unnamed_addr constant [32 x i8] c"internal signalling read failed\00", align 1
@__FUNCTION__.libusb_close = private unnamed_addr constant [13 x i8] c"libusb_close\00", align 1
@.str.5 = private unnamed_addr constant [49 x i8] c"internal signalling write failed, closing anyway\00", align 1
@.str.6 = private unnamed_addr constant [48 x i8] c"internal signalling read failed, closing anyway\00", align 1
@__FUNCTION__.libusb_get_configuration = private unnamed_addr constant [25 x i8] c"libusb_get_configuration\00", align 1
@.str.7 = private unnamed_addr constant [38 x i8] c"zero bytes returned in ctrl transfer?\00", align 1
@.str.8 = private unnamed_addr constant [13 x i8] c"LIBUSB_DEBUG\00", align 1
@default_context_lock = internal global %struct._opaque_pthread_mutex_t { i64 850045863, [56 x i8] zeroinitializer }, align 8
@default_context_refcnt = internal global i32 0, align 4
@__FUNCTION__.libusb_exit = private unnamed_addr constant [12 x i8] c"libusb_exit\00", align 1
@.str.9 = private unnamed_addr constant [35 x i8] c"application left some devices open\00", align 1
@__stdoutp = external global ptr, align 8
@usbi_log_v.first = internal global %struct.timeval zeroinitializer, align 8
@.str.10 = private unnamed_addr constant [5 x i8] c"info\00", align 1
@__stderrp = external global ptr, align 8
@.str.11 = private unnamed_addr constant [8 x i8] c"warning\00", align 1
@.str.12 = private unnamed_addr constant [6 x i8] c"error\00", align 1
@.str.13 = private unnamed_addr constant [6 x i8] c"debug\00", align 1
@.str.14 = private unnamed_addr constant [8 x i8] c"unknown\00", align 1
@.str.15 = private unnamed_addr constant [25 x i8] c"libusb: %d.%06d %s [%s] \00", align 1
@.str.16 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.17 = private unnamed_addr constant [15 x i8] c"LIBUSB_SUCCESS\00", align 1
@.str.18 = private unnamed_addr constant [16 x i8] c"LIBUSB_ERROR_IO\00", align 1
@.str.19 = private unnamed_addr constant [27 x i8] c"LIBUSB_ERROR_INVALID_PARAM\00", align 1
@.str.20 = private unnamed_addr constant [20 x i8] c"LIBUSB_ERROR_ACCESS\00", align 1
@.str.21 = private unnamed_addr constant [23 x i8] c"LIBUSB_ERROR_NO_DEVICE\00", align 1
@.str.22 = private unnamed_addr constant [23 x i8] c"LIBUSB_ERROR_NOT_FOUND\00", align 1
@.str.23 = private unnamed_addr constant [18 x i8] c"LIBUSB_ERROR_BUSY\00", align 1
@.str.24 = private unnamed_addr constant [21 x i8] c"LIBUSB_ERROR_TIMEOUT\00", align 1
@.str.25 = private unnamed_addr constant [22 x i8] c"LIBUSB_ERROR_OVERFLOW\00", align 1
@.str.26 = private unnamed_addr constant [18 x i8] c"LIBUSB_ERROR_PIPE\00", align 1
@.str.27 = private unnamed_addr constant [25 x i8] c"LIBUSB_ERROR_INTERRUPTED\00", align 1
@.str.28 = private unnamed_addr constant [20 x i8] c"LIBUSB_ERROR_NO_MEM\00", align 1
@.str.29 = private unnamed_addr constant [27 x i8] c"LIBUSB_ERROR_NOT_SUPPORTED\00", align 1
@.str.30 = private unnamed_addr constant [19 x i8] c"LIBUSB_ERROR_OTHER\00", align 1
@.str.31 = private unnamed_addr constant [12 x i8] c"**UNKNOWN**\00", align 1
@__FUNCTION__.do_close = private unnamed_addr constant [9 x i8] c"do_close\00", align 1
@.str.32 = private unnamed_addr constant [115 x i8] c"Device handle closed while transfer was still being processed, but the device is still connected as far as we know\00", align 1
@.str.33 = private unnamed_addr constant [88 x i8] c"A cancellation for an in-flight transfer hasn't completed but closing the device handle\00", align 1
@.str.34 = private unnamed_addr constant [90 x i8] c"A cancellation hasn't even been scheduled on the transfer for which the device is closing\00", align 1

; Function Attrs: noinline nounwind optnone uwtable
define hidden ptr @discovered_devs_append(ptr noundef %0, ptr noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i64, align 8
  %7 = alloca i64, align 8
  store ptr %0, ptr %4, align 8
  store ptr %1, ptr %5, align 8
  %8 = load ptr, ptr %4, align 8
  %9 = getelementptr inbounds %struct.discovered_devs, ptr %8, i32 0, i32 0
  %10 = load i64, ptr %9, align 8
  store i64 %10, ptr %6, align 8
  %11 = load i64, ptr %6, align 8
  %12 = load ptr, ptr %4, align 8
  %13 = getelementptr inbounds %struct.discovered_devs, ptr %12, i32 0, i32 1
  %14 = load i64, ptr %13, align 8
  %15 = icmp ult i64 %11, %14
  br i1 %15, label %16, label %28

16:                                               ; preds = %2
  %17 = load ptr, ptr %5, align 8
  %18 = call ptr @libusb_ref_device(ptr noundef %17)
  %19 = load ptr, ptr %4, align 8
  %20 = getelementptr inbounds %struct.discovered_devs, ptr %19, i32 0, i32 2
  %21 = load i64, ptr %6, align 8
  %22 = getelementptr inbounds [0 x ptr], ptr %20, i64 0, i64 %21
  store ptr %18, ptr %22, align 8
  %23 = load ptr, ptr %4, align 8
  %24 = getelementptr inbounds %struct.discovered_devs, ptr %23, i32 0, i32 0
  %25 = load i64, ptr %24, align 8
  %26 = add i64 %25, 1
  store i64 %26, ptr %24, align 8
  %27 = load ptr, ptr %4, align 8
  store ptr %27, ptr %3, align 8
  br label %58

28:                                               ; preds = %2
  br label %29

29:                                               ; preds = %28
  br label %30

30:                                               ; preds = %29
  %31 = load ptr, ptr %4, align 8
  %32 = getelementptr inbounds %struct.discovered_devs, ptr %31, i32 0, i32 1
  %33 = load i64, ptr %32, align 8
  %34 = add i64 %33, 8
  store i64 %34, ptr %7, align 8
  %35 = load ptr, ptr %4, align 8
  %36 = load i64, ptr %7, align 8
  %37 = mul i64 8, %36
  %38 = add i64 16, %37
  %39 = call ptr @realloc(ptr noundef %35, i64 noundef %38) #8
  store ptr %39, ptr %4, align 8
  %40 = load ptr, ptr %4, align 8
  %41 = icmp ne ptr %40, null
  br i1 %41, label %42, label %56

42:                                               ; preds = %30
  %43 = load i64, ptr %7, align 8
  %44 = load ptr, ptr %4, align 8
  %45 = getelementptr inbounds %struct.discovered_devs, ptr %44, i32 0, i32 1
  store i64 %43, ptr %45, align 8
  %46 = load ptr, ptr %5, align 8
  %47 = call ptr @libusb_ref_device(ptr noundef %46)
  %48 = load ptr, ptr %4, align 8
  %49 = getelementptr inbounds %struct.discovered_devs, ptr %48, i32 0, i32 2
  %50 = load i64, ptr %6, align 8
  %51 = getelementptr inbounds [0 x ptr], ptr %49, i64 0, i64 %50
  store ptr %47, ptr %51, align 8
  %52 = load ptr, ptr %4, align 8
  %53 = getelementptr inbounds %struct.discovered_devs, ptr %52, i32 0, i32 0
  %54 = load i64, ptr %53, align 8
  %55 = add i64 %54, 1
  store i64 %55, ptr %53, align 8
  br label %56

56:                                               ; preds = %42, %30
  %57 = load ptr, ptr %4, align 8
  store ptr %57, ptr %3, align 8
  br label %58

58:                                               ; preds = %56, %16
  %59 = load ptr, ptr %3, align 8
  ret ptr %59
}

; Function Attrs: noinline nounwind optnone uwtable
define ptr @libusb_ref_device(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %struct.libusb_device, ptr %3, i32 0, i32 0
  %5 = call i32 @pthread_mutex_lock(ptr noundef %4)
  %6 = load ptr, ptr %2, align 8
  %7 = getelementptr inbounds %struct.libusb_device, ptr %6, i32 0, i32 1
  %8 = load i32, ptr %7, align 8
  %9 = add nsw i32 %8, 1
  store i32 %9, ptr %7, align 8
  %10 = load ptr, ptr %2, align 8
  %11 = getelementptr inbounds %struct.libusb_device, ptr %10, i32 0, i32 0
  %12 = call i32 @pthread_mutex_unlock(ptr noundef %11)
  %13 = load ptr, ptr %2, align 8
  ret ptr %13
}

; Function Attrs: allocsize(1)
declare ptr @realloc(ptr noundef, i64 noundef) #1

; Function Attrs: noinline nounwind optnone uwtable
define hidden ptr @usbi_alloc_device(ptr noundef %0, i64 noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
  store i64 %1, ptr %5, align 8
  %9 = load i64, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 25), align 8
  store i64 %9, ptr %6, align 8
  %10 = load i64, ptr %6, align 8
  %11 = add i64 112, %10
  %12 = call ptr @calloc(i64 noundef 1, i64 noundef %11) #9
  store ptr %12, ptr %7, align 8
  %13 = load ptr, ptr %7, align 8
  %14 = icmp ne ptr %13, null
  br i1 %14, label %16, label %15

15:                                               ; preds = %2
  store ptr null, ptr %3, align 8
  br label %53

16:                                               ; preds = %2
  %17 = load ptr, ptr %7, align 8
  %18 = getelementptr inbounds %struct.libusb_device, ptr %17, i32 0, i32 0
  %19 = call i32 @pthread_mutex_init(ptr noundef %18, ptr noundef null)
  store i32 %19, ptr %8, align 4
  %20 = load i32, ptr %8, align 4
  %21 = icmp ne i32 %20, 0
  br i1 %21, label %22, label %24

22:                                               ; preds = %16
  %23 = load ptr, ptr %7, align 8
  call void @free(ptr noundef %23)
  store ptr null, ptr %3, align 8
  br label %53

24:                                               ; preds = %16
  %25 = load ptr, ptr %4, align 8
  %26 = load ptr, ptr %7, align 8
  %27 = getelementptr inbounds %struct.libusb_device, ptr %26, i32 0, i32 2
  store ptr %25, ptr %27, align 8
  %28 = load ptr, ptr %7, align 8
  %29 = getelementptr inbounds %struct.libusb_device, ptr %28, i32 0, i32 1
  store i32 1, ptr %29, align 8
  %30 = load i64, ptr %5, align 8
  %31 = load ptr, ptr %7, align 8
  %32 = getelementptr inbounds %struct.libusb_device, ptr %31, i32 0, i32 8
  store i64 %30, ptr %32, align 8
  %33 = load ptr, ptr %7, align 8
  %34 = getelementptr inbounds %struct.libusb_device, ptr %33, i32 0, i32 6
  store i32 0, ptr %34, align 4
  %35 = load ptr, ptr %7, align 8
  %36 = getelementptr inbounds %struct.libusb_device, ptr %35, i32 0, i32 9
  %37 = load i64, ptr %6, align 8
  %38 = load ptr, ptr %7, align 8
  %39 = getelementptr inbounds %struct.libusb_device, ptr %38, i32 0, i32 9
  %40 = call i64 @llvm.objectsize.i64.p0(ptr %39, i1 false, i1 true, i1 false)
  %41 = call ptr @__memset_chk(ptr noundef %36, i32 noundef 0, i64 noundef %37, i64 noundef %40) #10
  %42 = load ptr, ptr %4, align 8
  %43 = getelementptr inbounds %struct.libusb_context, ptr %42, i32 0, i32 4
  %44 = call i32 @pthread_mutex_lock(ptr noundef %43)
  %45 = load ptr, ptr %7, align 8
  %46 = getelementptr inbounds %struct.libusb_device, ptr %45, i32 0, i32 7
  %47 = load ptr, ptr %4, align 8
  %48 = getelementptr inbounds %struct.libusb_context, ptr %47, i32 0, i32 3
  call void @list_add(ptr noundef %46, ptr noundef %48)
  %49 = load ptr, ptr %4, align 8
  %50 = getelementptr inbounds %struct.libusb_context, ptr %49, i32 0, i32 4
  %51 = call i32 @pthread_mutex_unlock(ptr noundef %50)
  %52 = load ptr, ptr %7, align 8
  store ptr %52, ptr %3, align 8
  br label %53

53:                                               ; preds = %24, %22, %15
  %54 = load ptr, ptr %3, align 8
  ret ptr %54
}

; Function Attrs: allocsize(0,1)
declare ptr @calloc(i64 noundef, i64 noundef) #2

declare i32 @pthread_mutex_init(ptr noundef, ptr noundef) #3

declare void @free(ptr noundef) #3

; Function Attrs: nounwind
declare ptr @__memset_chk(ptr noundef, i32 noundef, i64 noundef, i64 noundef) #4

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.objectsize.i64.p0(ptr, i1 immarg, i1 immarg, i1 immarg) #5

declare i32 @pthread_mutex_lock(ptr noundef) #3

; Function Attrs: noinline nounwind optnone uwtable
define internal void @list_add(ptr noundef %0, ptr noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
  store ptr %1, ptr %4, align 8
  %5 = load ptr, ptr %4, align 8
  %6 = getelementptr inbounds %struct.list_head, ptr %5, i32 0, i32 1
  %7 = load ptr, ptr %6, align 8
  %8 = load ptr, ptr %3, align 8
  %9 = getelementptr inbounds %struct.list_head, ptr %8, i32 0, i32 1
  store ptr %7, ptr %9, align 8
  %10 = load ptr, ptr %4, align 8
  %11 = load ptr, ptr %3, align 8
  %12 = getelementptr inbounds %struct.list_head, ptr %11, i32 0, i32 0
  store ptr %10, ptr %12, align 8
  %13 = load ptr, ptr %3, align 8
  %14 = load ptr, ptr %4, align 8
  %15 = getelementptr inbounds %struct.list_head, ptr %14, i32 0, i32 1
  %16 = load ptr, ptr %15, align 8
  %17 = getelementptr inbounds %struct.list_head, ptr %16, i32 0, i32 0
  store ptr %13, ptr %17, align 8
  %18 = load ptr, ptr %3, align 8
  %19 = load ptr, ptr %4, align 8
  %20 = getelementptr inbounds %struct.list_head, ptr %19, i32 0, i32 1
  store ptr %18, ptr %20, align 8
  ret void
}

declare i32 @pthread_mutex_unlock(ptr noundef) #3

; Function Attrs: noinline nounwind optnone uwtable
define hidden i32 @usbi_sanitize_device(ptr noundef %0) #0 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca [18 x i8], align 16
  %6 = alloca i8, align 1
  %7 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
  %8 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 6), align 8
  %9 = load ptr, ptr %3, align 8
  %10 = getelementptr inbounds [18 x i8], ptr %5, i64 0, i64 0
  %11 = call i32 %8(ptr noundef %9, ptr noundef %10, ptr noundef %7)
  store i32 %11, ptr %4, align 4
  %12 = load i32, ptr %4, align 4
  %13 = icmp slt i32 %12, 0
  br i1 %13, label %14, label %16

14:                                               ; preds = %1
  %15 = load i32, ptr %4, align 4
  store i32 %15, ptr %2, align 4
  br label %38

16:                                               ; preds = %1
  %17 = getelementptr inbounds [18 x i8], ptr %5, i64 0, i64 17
  %18 = load i8, ptr %17, align 1
  store i8 %18, ptr %6, align 1
  %19 = load i8, ptr %6, align 1
  %20 = zext i8 %19 to i32
  %21 = icmp sgt i32 %20, 8
  br i1 %21, label %22, label %26

22:                                               ; preds = %16
  %23 = load ptr, ptr %3, align 8
  %24 = getelementptr inbounds %struct.libusb_device, ptr %23, i32 0, i32 2
  %25 = load ptr, ptr %24, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %25, i32 noundef 3, ptr noundef @__FUNCTION__.usbi_sanitize_device, ptr noundef @.str.1)
  store i32 -1, ptr %2, align 4
  br label %38

26:                                               ; preds = %16
  %27 = load i8, ptr %6, align 1
  %28 = zext i8 %27 to i32
  %29 = icmp eq i32 0, %28
  br i1 %29, label %30, label %33

30:                                               ; preds = %26
  br label %31

31:                                               ; preds = %30
  br label %32

32:                                               ; preds = %31
  br label %33

33:                                               ; preds = %32, %26
  br label %34

34:                                               ; preds = %33
  %35 = load i8, ptr %6, align 1
  %36 = load ptr, ptr %3, align 8
  %37 = getelementptr inbounds %struct.libusb_device, ptr %36, i32 0, i32 5
  store i8 %35, ptr %37, align 2
  store i32 0, ptr %2, align 4
  br label %38

38:                                               ; preds = %34, %22, %14
  %39 = load i32, ptr %2, align 4
  ret i32 %39
}

; Function Attrs: noinline nounwind optnone uwtable
define hidden void @usbi_log(ptr noundef %0, i32 noundef %1, ptr noundef %2, ptr noundef %3, ...) #0 {
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  %9 = alloca [1 x %struct.__va_list_tag], align 16
  store ptr %0, ptr %5, align 8
  store i32 %1, ptr %6, align 4
  store ptr %2, ptr %7, align 8
  store ptr %3, ptr %8, align 8
  %10 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %9, i64 0, i64 0
  call void @llvm.va_start.p0(ptr %10)
  %11 = load ptr, ptr %5, align 8
  %12 = load i32, ptr %6, align 4
  %13 = load ptr, ptr %7, align 8
  %14 = load ptr, ptr %8, align 8
  %15 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %9, i64 0, i64 0
  call void @usbi_log_v(ptr noundef %11, i32 noundef %12, ptr noundef %13, ptr noundef %14, ptr noundef %15)
  %16 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %9, i64 0, i64 0
  call void @llvm.va_end.p0(ptr %16)
  ret void
}

; Function Attrs: noinline nounwind optnone uwtable
define hidden ptr @usbi_get_device_by_session_id(ptr noundef %0, i64 noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
  store i64 %1, ptr %4, align 8
  store ptr null, ptr %6, align 8
  %7 = load ptr, ptr %3, align 8
  %8 = getelementptr inbounds %struct.libusb_context, ptr %7, i32 0, i32 4
  %9 = call i32 @pthread_mutex_lock(ptr noundef %8)
  %10 = load ptr, ptr %3, align 8
  %11 = getelementptr inbounds %struct.libusb_context, ptr %10, i32 0, i32 3
  %12 = getelementptr inbounds %struct.list_head, ptr %11, i32 0, i32 1
  %13 = load ptr, ptr %12, align 8
  %14 = ptrtoint ptr %13 to i64
  %15 = sub i64 %14, ptrtoint (ptr getelementptr inbounds (%struct.libusb_device, ptr null, i32 0, i32 7) to i64)
  %16 = inttoptr i64 %15 to ptr
  store ptr %16, ptr %5, align 8
  br label %17

17:                                               ; preds = %32, %2
  %18 = load ptr, ptr %5, align 8
  %19 = getelementptr inbounds %struct.libusb_device, ptr %18, i32 0, i32 7
  %20 = load ptr, ptr %3, align 8
  %21 = getelementptr inbounds %struct.libusb_context, ptr %20, i32 0, i32 3
  %22 = icmp ne ptr %19, %21
  br i1 %22, label %23, label %40

23:                                               ; preds = %17
  %24 = load ptr, ptr %5, align 8
  %25 = getelementptr inbounds %struct.libusb_device, ptr %24, i32 0, i32 8
  %26 = load i64, ptr %25, align 8
  %27 = load i64, ptr %4, align 8
  %28 = icmp eq i64 %26, %27
  br i1 %28, label %29, label %31

29:                                               ; preds = %23
  %30 = load ptr, ptr %5, align 8
  store ptr %30, ptr %6, align 8
  br label %40

31:                                               ; preds = %23
  br label %32

32:                                               ; preds = %31
  %33 = load ptr, ptr %5, align 8
  %34 = getelementptr inbounds %struct.libusb_device, ptr %33, i32 0, i32 7
  %35 = getelementptr inbounds %struct.list_head, ptr %34, i32 0, i32 1
  %36 = load ptr, ptr %35, align 8
  %37 = ptrtoint ptr %36 to i64
  %38 = sub i64 %37, ptrtoint (ptr getelementptr inbounds (%struct.libusb_device, ptr null, i32 0, i32 7) to i64)
  %39 = inttoptr i64 %38 to ptr
  store ptr %39, ptr %5, align 8
  br label %17, !llvm.loop !6

40:                                               ; preds = %29, %17
  %41 = load ptr, ptr %3, align 8
  %42 = getelementptr inbounds %struct.libusb_context, ptr %41, i32 0, i32 4
  %43 = call i32 @pthread_mutex_unlock(ptr noundef %42)
  %44 = load ptr, ptr %6, align 8
  ret ptr %44
}

; Function Attrs: noinline nounwind optnone uwtable
define i64 @libusb_get_device_list(ptr noundef %0, ptr noundef %1) #0 {
  %3 = alloca i64, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca ptr, align 8
  store ptr %0, ptr %4, align 8
  store ptr %1, ptr %5, align 8
  %12 = call ptr @discovered_devs_alloc()
  store ptr %12, ptr %6, align 8
  store i32 0, ptr %8, align 4
  %13 = load ptr, ptr %4, align 8
  %14 = icmp ne ptr %13, null
  br i1 %14, label %17, label %15

15:                                               ; preds = %2
  %16 = load ptr, ptr @usbi_default_context, align 8
  store ptr %16, ptr %4, align 8
  br label %17

17:                                               ; preds = %15, %2
  br label %18

18:                                               ; preds = %17
  br label %19

19:                                               ; preds = %18
  %20 = load ptr, ptr %6, align 8
  %21 = icmp ne ptr %20, null
  br i1 %21, label %23, label %22

22:                                               ; preds = %19
  store i64 -11, ptr %3, align 8
  br label %71

23:                                               ; preds = %19
  %24 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 3), align 8
  %25 = load ptr, ptr %4, align 8
  %26 = call i32 %24(ptr noundef %25, ptr noundef %6)
  store i32 %26, ptr %8, align 4
  %27 = load i32, ptr %8, align 4
  %28 = icmp slt i32 %27, 0
  br i1 %28, label %29, label %32

29:                                               ; preds = %23
  %30 = load i32, ptr %8, align 4
  %31 = sext i32 %30 to i64
  store i64 %31, ptr %10, align 8
  br label %68

32:                                               ; preds = %23
  %33 = load ptr, ptr %6, align 8
  %34 = getelementptr inbounds %struct.discovered_devs, ptr %33, i32 0, i32 0
  %35 = load i64, ptr %34, align 8
  store i64 %35, ptr %10, align 8
  %36 = load i64, ptr %10, align 8
  %37 = add nsw i64 %36, 1
  %38 = mul i64 8, %37
  %39 = call ptr @malloc(i64 noundef %38) #11
  store ptr %39, ptr %7, align 8
  %40 = load ptr, ptr %7, align 8
  %41 = icmp ne ptr %40, null
  br i1 %41, label %43, label %42

42:                                               ; preds = %32
  store i64 -11, ptr %10, align 8
  br label %68

43:                                               ; preds = %32
  %44 = load ptr, ptr %7, align 8
  %45 = load i64, ptr %10, align 8
  %46 = getelementptr inbounds ptr, ptr %44, i64 %45
  store ptr null, ptr %46, align 8
  store i64 0, ptr %9, align 8
  br label %47

47:                                               ; preds = %62, %43
  %48 = load i64, ptr %9, align 8
  %49 = load i64, ptr %10, align 8
  %50 = icmp slt i64 %48, %49
  br i1 %50, label %51, label %65

51:                                               ; preds = %47
  %52 = load ptr, ptr %6, align 8
  %53 = getelementptr inbounds %struct.discovered_devs, ptr %52, i32 0, i32 2
  %54 = load i64, ptr %9, align 8
  %55 = getelementptr inbounds [0 x ptr], ptr %53, i64 0, i64 %54
  %56 = load ptr, ptr %55, align 8
  store ptr %56, ptr %11, align 8
  %57 = load ptr, ptr %11, align 8
  %58 = call ptr @libusb_ref_device(ptr noundef %57)
  %59 = load ptr, ptr %7, align 8
  %60 = load i64, ptr %9, align 8
  %61 = getelementptr inbounds ptr, ptr %59, i64 %60
  store ptr %58, ptr %61, align 8
  br label %62

62:                                               ; preds = %51
  %63 = load i64, ptr %9, align 8
  %64 = add nsw i64 %63, 1
  store i64 %64, ptr %9, align 8
  br label %47, !llvm.loop !8

65:                                               ; preds = %47
  %66 = load ptr, ptr %7, align 8
  %67 = load ptr, ptr %5, align 8
  store ptr %66, ptr %67, align 8
  br label %68

68:                                               ; preds = %65, %42, %29
  %69 = load ptr, ptr %6, align 8
  call void @discovered_devs_free(ptr noundef %69)
  %70 = load i64, ptr %10, align 8
  store i64 %70, ptr %3, align 8
  br label %71

71:                                               ; preds = %68, %22
  %72 = load i64, ptr %3, align 8
  ret i64 %72
}

; Function Attrs: noinline nounwind optnone uwtable
define internal ptr @discovered_devs_alloc() #0 {
  %1 = alloca ptr, align 8
  %2 = call ptr @malloc(i64 noundef 80) #11
  store ptr %2, ptr %1, align 8
  %3 = load ptr, ptr %1, align 8
  %4 = icmp ne ptr %3, null
  br i1 %4, label %5, label %10

5:                                                ; preds = %0
  %6 = load ptr, ptr %1, align 8
  %7 = getelementptr inbounds %struct.discovered_devs, ptr %6, i32 0, i32 0
  store i64 0, ptr %7, align 8
  %8 = load ptr, ptr %1, align 8
  %9 = getelementptr inbounds %struct.discovered_devs, ptr %8, i32 0, i32 1
  store i64 8, ptr %9, align 8
  br label %10

10:                                               ; preds = %5, %0
  %11 = load ptr, ptr %1, align 8
  ret ptr %11
}

; Function Attrs: allocsize(0)
declare ptr @malloc(i64 noundef) #6

; Function Attrs: noinline nounwind optnone uwtable
define internal void @discovered_devs_free(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  %3 = alloca i64, align 8
  store ptr %0, ptr %2, align 8
  store i64 0, ptr %3, align 8
  br label %4

4:                                                ; preds = %16, %1
  %5 = load i64, ptr %3, align 8
  %6 = load ptr, ptr %2, align 8
  %7 = getelementptr inbounds %struct.discovered_devs, ptr %6, i32 0, i32 0
  %8 = load i64, ptr %7, align 8
  %9 = icmp ult i64 %5, %8
  br i1 %9, label %10, label %19

10:                                               ; preds = %4
  %11 = load ptr, ptr %2, align 8
  %12 = getelementptr inbounds %struct.discovered_devs, ptr %11, i32 0, i32 2
  %13 = load i64, ptr %3, align 8
  %14 = getelementptr inbounds [0 x ptr], ptr %12, i64 0, i64 %13
  %15 = load ptr, ptr %14, align 8
  call void @libusb_unref_device(ptr noundef %15)
  br label %16

16:                                               ; preds = %10
  %17 = load i64, ptr %3, align 8
  %18 = add i64 %17, 1
  store i64 %18, ptr %3, align 8
  br label %4, !llvm.loop !9

19:                                               ; preds = %4
  %20 = load ptr, ptr %2, align 8
  call void @free(ptr noundef %20)
  ret void
}

; Function Attrs: noinline nounwind optnone uwtable
define void @libusb_free_device_list(ptr noundef %0, i32 noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
  store i32 %1, ptr %4, align 4
  %7 = load ptr, ptr %3, align 8
  %8 = icmp ne ptr %7, null
  br i1 %8, label %10, label %9

9:                                                ; preds = %2
  br label %27

10:                                               ; preds = %2
  %11 = load i32, ptr %4, align 4
  %12 = icmp ne i32 %11, 0
  br i1 %12, label %13, label %25

13:                                               ; preds = %10
  store i32 0, ptr %5, align 4
  br label %14

14:                                               ; preds = %22, %13
  %15 = load ptr, ptr %3, align 8
  %16 = load i32, ptr %5, align 4
  %17 = add nsw i32 %16, 1
  store i32 %17, ptr %5, align 4
  %18 = sext i32 %16 to i64
  %19 = getelementptr inbounds ptr, ptr %15, i64 %18
  %20 = load ptr, ptr %19, align 8
  store ptr %20, ptr %6, align 8
  %21 = icmp ne ptr %20, null
  br i1 %21, label %22, label %24

22:                                               ; preds = %14
  %23 = load ptr, ptr %6, align 8
  call void @libusb_unref_device(ptr noundef %23)
  br label %14, !llvm.loop !10

24:                                               ; preds = %14
  br label %25

25:                                               ; preds = %24, %10
  %26 = load ptr, ptr %3, align 8
  call void @free(ptr noundef %26)
  br label %27

27:                                               ; preds = %25, %9
  ret void
}

; Function Attrs: noinline nounwind optnone uwtable
define void @libusb_unref_device(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  store ptr %0, ptr %2, align 8
  %4 = load ptr, ptr %2, align 8
  %5 = icmp ne ptr %4, null
  br i1 %5, label %7, label %6

6:                                                ; preds = %1
  br label %45

7:                                                ; preds = %1
  %8 = load ptr, ptr %2, align 8
  %9 = getelementptr inbounds %struct.libusb_device, ptr %8, i32 0, i32 0
  %10 = call i32 @pthread_mutex_lock(ptr noundef %9)
  %11 = load ptr, ptr %2, align 8
  %12 = getelementptr inbounds %struct.libusb_device, ptr %11, i32 0, i32 1
  %13 = load i32, ptr %12, align 8
  %14 = add nsw i32 %13, -1
  store i32 %14, ptr %12, align 8
  store i32 %14, ptr %3, align 4
  %15 = load ptr, ptr %2, align 8
  %16 = getelementptr inbounds %struct.libusb_device, ptr %15, i32 0, i32 0
  %17 = call i32 @pthread_mutex_unlock(ptr noundef %16)
  %18 = load i32, ptr %3, align 4
  %19 = icmp eq i32 %18, 0
  br i1 %19, label %20, label %45

20:                                               ; preds = %7
  br label %21

21:                                               ; preds = %20
  br label %22

22:                                               ; preds = %21
  %23 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 19), align 8
  %24 = icmp ne ptr %23, null
  br i1 %24, label %25, label %28

25:                                               ; preds = %22
  %26 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 19), align 8
  %27 = load ptr, ptr %2, align 8
  call void %26(ptr noundef %27)
  br label %28

28:                                               ; preds = %25, %22
  %29 = load ptr, ptr %2, align 8
  %30 = getelementptr inbounds %struct.libusb_device, ptr %29, i32 0, i32 2
  %31 = load ptr, ptr %30, align 8
  %32 = getelementptr inbounds %struct.libusb_context, ptr %31, i32 0, i32 4
  %33 = call i32 @pthread_mutex_lock(ptr noundef %32)
  %34 = load ptr, ptr %2, align 8
  %35 = getelementptr inbounds %struct.libusb_device, ptr %34, i32 0, i32 7
  call void @list_del(ptr noundef %35)
  %36 = load ptr, ptr %2, align 8
  %37 = getelementptr inbounds %struct.libusb_device, ptr %36, i32 0, i32 2
  %38 = load ptr, ptr %37, align 8
  %39 = getelementptr inbounds %struct.libusb_context, ptr %38, i32 0, i32 4
  %40 = call i32 @pthread_mutex_unlock(ptr noundef %39)
  %41 = load ptr, ptr %2, align 8
  %42 = getelementptr inbounds %struct.libusb_device, ptr %41, i32 0, i32 0
  %43 = call i32 @pthread_mutex_destroy(ptr noundef %42)
  %44 = load ptr, ptr %2, align 8
  call void @free(ptr noundef %44)
  br label %45

45:                                               ; preds = %6, %28, %7
  ret void
}

; Function Attrs: noinline nounwind optnone uwtable
define zeroext i8 @libusb_get_bus_number(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %struct.libusb_device, ptr %3, i32 0, i32 3
  %5 = load i8, ptr %4, align 8
  ret i8 %5
}

; Function Attrs: noinline nounwind optnone uwtable
define zeroext i8 @libusb_get_device_address(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %struct.libusb_device, ptr %3, i32 0, i32 4
  %5 = load i8, ptr %4, align 1
  ret i8 %5
}

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_get_device_speed(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %struct.libusb_device, ptr %3, i32 0, i32 6
  %5 = load i32, ptr %4, align 4
  ret i32 %5
}

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_get_max_packet_size(ptr noundef %0, i8 noundef zeroext %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i8, align 1
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
  store i8 %1, ptr %5, align 1
  %9 = load ptr, ptr %4, align 8
  %10 = call i32 @libusb_get_active_config_descriptor(ptr noundef %9, ptr noundef %6)
  store i32 %10, ptr %8, align 4
  %11 = load i32, ptr %8, align 4
  %12 = icmp slt i32 %11, 0
  br i1 %12, label %13, label %17

13:                                               ; preds = %2
  %14 = load ptr, ptr %4, align 8
  %15 = getelementptr inbounds %struct.libusb_device, ptr %14, i32 0, i32 2
  %16 = load ptr, ptr %15, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %16, i32 noundef 3, ptr noundef @__FUNCTION__.libusb_get_max_packet_size, ptr noundef @.str.2)
  store i32 -99, ptr %3, align 4
  br label %31

17:                                               ; preds = %2
  %18 = load ptr, ptr %6, align 8
  %19 = load i8, ptr %5, align 1
  %20 = call ptr @find_endpoint(ptr noundef %18, i8 noundef zeroext %19)
  store ptr %20, ptr %7, align 8
  %21 = load ptr, ptr %7, align 8
  %22 = icmp ne ptr %21, null
  br i1 %22, label %24, label %23

23:                                               ; preds = %17
  store i32 -5, ptr %3, align 4
  br label %31

24:                                               ; preds = %17
  %25 = load ptr, ptr %7, align 8
  %26 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %25, i32 0, i32 4
  %27 = load i16, ptr %26, align 4
  %28 = zext i16 %27 to i32
  store i32 %28, ptr %8, align 4
  %29 = load ptr, ptr %6, align 8
  call void @libusb_free_config_descriptor(ptr noundef %29)
  %30 = load i32, ptr %8, align 4
  store i32 %30, ptr %3, align 4
  br label %31

31:                                               ; preds = %24, %23, %13
  %32 = load i32, ptr %3, align 4
  ret i32 %32
}

declare i32 @libusb_get_active_config_descriptor(ptr noundef, ptr noundef) #3

; Function Attrs: noinline nounwind optnone uwtable
define internal ptr @find_endpoint(ptr noundef %0, i8 noundef zeroext %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i8, align 1
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  %9 = alloca ptr, align 8
  %10 = alloca i32, align 4
  %11 = alloca ptr, align 8
  store ptr %0, ptr %4, align 8
  store i8 %1, ptr %5, align 1
  store i32 0, ptr %6, align 4
  br label %12

12:                                               ; preds = %71, %2
  %13 = load i32, ptr %6, align 4
  %14 = load ptr, ptr %4, align 8
  %15 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %14, i32 0, i32 3
  %16 = load i8, ptr %15, align 4
  %17 = zext i8 %16 to i32
  %18 = icmp slt i32 %13, %17
  br i1 %18, label %19, label %74

19:                                               ; preds = %12
  %20 = load ptr, ptr %4, align 8
  %21 = getelementptr inbounds %struct.libusb_config_descriptor, ptr %20, i32 0, i32 8
  %22 = load ptr, ptr %21, align 8
  %23 = load i32, ptr %6, align 4
  %24 = sext i32 %23 to i64
  %25 = getelementptr inbounds %struct.libusb_interface, ptr %22, i64 %24
  store ptr %25, ptr %7, align 8
  store i32 0, ptr %8, align 4
  br label %26

26:                                               ; preds = %67, %19
  %27 = load i32, ptr %8, align 4
  %28 = load ptr, ptr %7, align 8
  %29 = getelementptr inbounds %struct.libusb_interface, ptr %28, i32 0, i32 1
  %30 = load i32, ptr %29, align 8
  %31 = icmp slt i32 %27, %30
  br i1 %31, label %32, label %70

32:                                               ; preds = %26
  %33 = load ptr, ptr %7, align 8
  %34 = getelementptr inbounds %struct.libusb_interface, ptr %33, i32 0, i32 0
  %35 = load ptr, ptr %34, align 8
  %36 = load i32, ptr %8, align 4
  %37 = sext i32 %36 to i64
  %38 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %35, i64 %37
  store ptr %38, ptr %9, align 8
  store i32 0, ptr %10, align 4
  br label %39

39:                                               ; preds = %63, %32
  %40 = load i32, ptr %10, align 4
  %41 = load ptr, ptr %9, align 8
  %42 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %41, i32 0, i32 4
  %43 = load i8, ptr %42, align 4
  %44 = zext i8 %43 to i32
  %45 = icmp slt i32 %40, %44
  br i1 %45, label %46, label %66

46:                                               ; preds = %39
  %47 = load ptr, ptr %9, align 8
  %48 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %47, i32 0, i32 9
  %49 = load ptr, ptr %48, align 8
  %50 = load i32, ptr %10, align 4
  %51 = sext i32 %50 to i64
  %52 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %49, i64 %51
  store ptr %52, ptr %11, align 8
  %53 = load ptr, ptr %11, align 8
  %54 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %53, i32 0, i32 2
  %55 = load i8, ptr %54, align 2
  %56 = zext i8 %55 to i32
  %57 = load i8, ptr %5, align 1
  %58 = zext i8 %57 to i32
  %59 = icmp eq i32 %56, %58
  br i1 %59, label %60, label %62

60:                                               ; preds = %46
  %61 = load ptr, ptr %11, align 8
  store ptr %61, ptr %3, align 8
  br label %75

62:                                               ; preds = %46
  br label %63

63:                                               ; preds = %62
  %64 = load i32, ptr %10, align 4
  %65 = add nsw i32 %64, 1
  store i32 %65, ptr %10, align 4
  br label %39, !llvm.loop !11

66:                                               ; preds = %39
  br label %67

67:                                               ; preds = %66
  %68 = load i32, ptr %8, align 4
  %69 = add nsw i32 %68, 1
  store i32 %69, ptr %8, align 4
  br label %26, !llvm.loop !12

70:                                               ; preds = %26
  br label %71

71:                                               ; preds = %70
  %72 = load i32, ptr %6, align 4
  %73 = add nsw i32 %72, 1
  store i32 %73, ptr %6, align 4
  br label %12, !llvm.loop !13

74:                                               ; preds = %12
  store ptr null, ptr %3, align 8
  br label %75

75:                                               ; preds = %74, %60
  %76 = load ptr, ptr %3, align 8
  ret ptr %76
}

declare void @libusb_free_config_descriptor(ptr noundef) #3

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_get_max_iso_packet_size(ptr noundef %0, i8 noundef zeroext %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i8, align 1
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  %9 = alloca i16, align 2
  %10 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
  store i8 %1, ptr %5, align 1
  %11 = load ptr, ptr %4, align 8
  %12 = call i32 @libusb_get_active_config_descriptor(ptr noundef %11, ptr noundef %6)
  store i32 %12, ptr %10, align 4
  %13 = load i32, ptr %10, align 4
  %14 = icmp slt i32 %13, 0
  br i1 %14, label %15, label %19

15:                                               ; preds = %2
  %16 = load ptr, ptr %4, align 8
  %17 = getelementptr inbounds %struct.libusb_device, ptr %16, i32 0, i32 2
  %18 = load ptr, ptr %17, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %18, i32 noundef 3, ptr noundef @__FUNCTION__.libusb_get_max_iso_packet_size, ptr noundef @.str.2)
  store i32 -99, ptr %3, align 4
  br label %54

19:                                               ; preds = %2
  %20 = load ptr, ptr %6, align 8
  %21 = load i8, ptr %5, align 1
  %22 = call ptr @find_endpoint(ptr noundef %20, i8 noundef zeroext %21)
  store ptr %22, ptr %7, align 8
  %23 = load ptr, ptr %7, align 8
  %24 = icmp ne ptr %23, null
  br i1 %24, label %26, label %25

25:                                               ; preds = %19
  store i32 -5, ptr %3, align 4
  br label %54

26:                                               ; preds = %19
  %27 = load ptr, ptr %7, align 8
  %28 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %27, i32 0, i32 4
  %29 = load i16, ptr %28, align 4
  store i16 %29, ptr %9, align 2
  %30 = load ptr, ptr %7, align 8
  %31 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %30, i32 0, i32 3
  %32 = load i8, ptr %31, align 1
  %33 = zext i8 %32 to i32
  %34 = and i32 %33, 3
  store i32 %34, ptr %8, align 4
  %35 = load ptr, ptr %6, align 8
  call void @libusb_free_config_descriptor(ptr noundef %35)
  %36 = load i16, ptr %9, align 2
  %37 = zext i16 %36 to i32
  %38 = and i32 %37, 2047
  store i32 %38, ptr %10, align 4
  %39 = load i32, ptr %8, align 4
  %40 = icmp eq i32 %39, 1
  br i1 %40, label %44, label %41

41:                                               ; preds = %26
  %42 = load i32, ptr %8, align 4
  %43 = icmp eq i32 %42, 3
  br i1 %43, label %44, label %52

44:                                               ; preds = %41, %26
  %45 = load i16, ptr %9, align 2
  %46 = zext i16 %45 to i32
  %47 = ashr i32 %46, 11
  %48 = and i32 %47, 3
  %49 = add nsw i32 1, %48
  %50 = load i32, ptr %10, align 4
  %51 = mul nsw i32 %50, %49
  store i32 %51, ptr %10, align 4
  br label %52

52:                                               ; preds = %44, %41
  %53 = load i32, ptr %10, align 4
  store i32 %53, ptr %3, align 4
  br label %54

54:                                               ; preds = %52, %25, %15
  %55 = load i32, ptr %3, align 4
  ret i32 %55
}

; Function Attrs: noinline nounwind optnone uwtable
define internal void @list_del(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %struct.list_head, ptr %3, i32 0, i32 0
  %5 = load ptr, ptr %4, align 8
  %6 = load ptr, ptr %2, align 8
  %7 = getelementptr inbounds %struct.list_head, ptr %6, i32 0, i32 1
  %8 = load ptr, ptr %7, align 8
  %9 = getelementptr inbounds %struct.list_head, ptr %8, i32 0, i32 0
  store ptr %5, ptr %9, align 8
  %10 = load ptr, ptr %2, align 8
  %11 = getelementptr inbounds %struct.list_head, ptr %10, i32 0, i32 1
  %12 = load ptr, ptr %11, align 8
  %13 = load ptr, ptr %2, align 8
  %14 = getelementptr inbounds %struct.list_head, ptr %13, i32 0, i32 0
  %15 = load ptr, ptr %14, align 8
  %16 = getelementptr inbounds %struct.list_head, ptr %15, i32 0, i32 1
  store ptr %12, ptr %16, align 8
  ret void
}

declare i32 @pthread_mutex_destroy(ptr noundef) #3

; Function Attrs: noinline nounwind optnone uwtable
define hidden void @usbi_fd_notification(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  %3 = alloca i8, align 1
  %4 = alloca i64, align 8
  store ptr %0, ptr %2, align 8
  store i8 1, ptr %3, align 1
  %5 = load ptr, ptr %2, align 8
  %6 = icmp eq ptr %5, null
  br i1 %6, label %7, label %8

7:                                                ; preds = %1
  br label %61

8:                                                ; preds = %1
  %9 = load ptr, ptr %2, align 8
  %10 = getelementptr inbounds %struct.libusb_context, ptr %9, i32 0, i32 12
  %11 = call i32 @pthread_mutex_lock(ptr noundef %10)
  %12 = load ptr, ptr %2, align 8
  %13 = getelementptr inbounds %struct.libusb_context, ptr %12, i32 0, i32 11
  %14 = load i32, ptr %13, align 8
  %15 = add i32 %14, 1
  store i32 %15, ptr %13, align 8
  %16 = load ptr, ptr %2, align 8
  %17 = getelementptr inbounds %struct.libusb_context, ptr %16, i32 0, i32 12
  %18 = call i32 @pthread_mutex_unlock(ptr noundef %17)
  %19 = load ptr, ptr %2, align 8
  %20 = getelementptr inbounds %struct.libusb_context, ptr %19, i32 0, i32 2
  %21 = getelementptr inbounds [2 x i32], ptr %20, i64 0, i64 1
  %22 = load i32, ptr %21, align 4
  %23 = call i64 @"\01_write"(i32 noundef %22, ptr noundef %3, i64 noundef 1)
  store i64 %23, ptr %4, align 8
  %24 = load i64, ptr %4, align 8
  %25 = icmp sle i64 %24, 0
  br i1 %25, label %26, label %38

26:                                               ; preds = %8
  %27 = load ptr, ptr %2, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %27, i32 noundef 2, ptr noundef @__FUNCTION__.usbi_fd_notification, ptr noundef @.str.3)
  %28 = load ptr, ptr %2, align 8
  %29 = getelementptr inbounds %struct.libusb_context, ptr %28, i32 0, i32 12
  %30 = call i32 @pthread_mutex_lock(ptr noundef %29)
  %31 = load ptr, ptr %2, align 8
  %32 = getelementptr inbounds %struct.libusb_context, ptr %31, i32 0, i32 11
  %33 = load i32, ptr %32, align 8
  %34 = add i32 %33, -1
  store i32 %34, ptr %32, align 8
  %35 = load ptr, ptr %2, align 8
  %36 = getelementptr inbounds %struct.libusb_context, ptr %35, i32 0, i32 12
  %37 = call i32 @pthread_mutex_unlock(ptr noundef %36)
  br label %61

38:                                               ; preds = %8
  %39 = load ptr, ptr %2, align 8
  call void @libusb_lock_events(ptr noundef %39)
  %40 = load ptr, ptr %2, align 8
  %41 = getelementptr inbounds %struct.libusb_context, ptr %40, i32 0, i32 2
  %42 = getelementptr inbounds [2 x i32], ptr %41, i64 0, i64 0
  %43 = load i32, ptr %42, align 8
  %44 = call i64 @"\01_read"(i32 noundef %43, ptr noundef %3, i64 noundef 1)
  store i64 %44, ptr %4, align 8
  %45 = load i64, ptr %4, align 8
  %46 = icmp sle i64 %45, 0
  br i1 %46, label %47, label %49

47:                                               ; preds = %38
  %48 = load ptr, ptr %2, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %48, i32 noundef 2, ptr noundef @__FUNCTION__.usbi_fd_notification, ptr noundef @.str.4)
  br label %49

49:                                               ; preds = %47, %38
  %50 = load ptr, ptr %2, align 8
  %51 = getelementptr inbounds %struct.libusb_context, ptr %50, i32 0, i32 12
  %52 = call i32 @pthread_mutex_lock(ptr noundef %51)
  %53 = load ptr, ptr %2, align 8
  %54 = getelementptr inbounds %struct.libusb_context, ptr %53, i32 0, i32 11
  %55 = load i32, ptr %54, align 8
  %56 = add i32 %55, -1
  store i32 %56, ptr %54, align 8
  %57 = load ptr, ptr %2, align 8
  %58 = getelementptr inbounds %struct.libusb_context, ptr %57, i32 0, i32 12
  %59 = call i32 @pthread_mutex_unlock(ptr noundef %58)
  %60 = load ptr, ptr %2, align 8
  call void @libusb_unlock_events(ptr noundef %60)
  br label %61

61:                                               ; preds = %49, %26, %7
  ret void
}

declare i64 @"\01_write"(i32 noundef, ptr noundef, i64 noundef) #3

declare void @libusb_lock_events(ptr noundef) #3

declare i64 @"\01_read"(i32 noundef, ptr noundef, i64 noundef) #3

declare void @libusb_unlock_events(ptr noundef) #3

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_open(ptr noundef %0, ptr noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i64, align 8
  %9 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
  store ptr %1, ptr %5, align 8
  %10 = load ptr, ptr %4, align 8
  %11 = getelementptr inbounds %struct.libusb_device, ptr %10, i32 0, i32 2
  %12 = load ptr, ptr %11, align 8
  store ptr %12, ptr %6, align 8
  %13 = load i64, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 26), align 8
  store i64 %13, ptr %8, align 8
  br label %14

14:                                               ; preds = %2
  br label %15

15:                                               ; preds = %14
  %16 = load i64, ptr %8, align 8
  %17 = add i64 96, %16
  %18 = call ptr @malloc(i64 noundef %17) #11
  store ptr %18, ptr %7, align 8
  %19 = load ptr, ptr %7, align 8
  %20 = icmp ne ptr %19, null
  br i1 %20, label %22, label %21

21:                                               ; preds = %15
  store i32 -11, ptr %3, align 4
  br label %72

22:                                               ; preds = %15
  %23 = load ptr, ptr %7, align 8
  %24 = getelementptr inbounds %struct.libusb_device_handle, ptr %23, i32 0, i32 0
  %25 = call i32 @pthread_mutex_init(ptr noundef %24, ptr noundef null)
  store i32 %25, ptr %9, align 4
  %26 = load i32, ptr %9, align 4
  %27 = icmp ne i32 %26, 0
  br i1 %27, label %28, label %30

28:                                               ; preds = %22
  %29 = load ptr, ptr %7, align 8
  call void @free(ptr noundef %29)
  store i32 -99, ptr %3, align 4
  br label %72

30:                                               ; preds = %22
  %31 = load ptr, ptr %4, align 8
  %32 = call ptr @libusb_ref_device(ptr noundef %31)
  %33 = load ptr, ptr %7, align 8
  %34 = getelementptr inbounds %struct.libusb_device_handle, ptr %33, i32 0, i32 3
  store ptr %32, ptr %34, align 8
  %35 = load ptr, ptr %7, align 8
  %36 = getelementptr inbounds %struct.libusb_device_handle, ptr %35, i32 0, i32 1
  store i64 0, ptr %36, align 8
  %37 = load ptr, ptr %7, align 8
  %38 = getelementptr inbounds %struct.libusb_device_handle, ptr %37, i32 0, i32 4
  %39 = load i64, ptr %8, align 8
  %40 = load ptr, ptr %7, align 8
  %41 = getelementptr inbounds %struct.libusb_device_handle, ptr %40, i32 0, i32 4
  %42 = call i64 @llvm.objectsize.i64.p0(ptr %41, i1 false, i1 true, i1 false)
  %43 = call ptr @__memset_chk(ptr noundef %38, i32 noundef 0, i64 noundef %39, i64 noundef %42) #10
  %44 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 4), align 8
  %45 = load ptr, ptr %7, align 8
  %46 = call i32 %44(ptr noundef %45)
  store i32 %46, ptr %9, align 4
  %47 = load i32, ptr %9, align 4
  %48 = icmp slt i32 %47, 0
  br i1 %48, label %49, label %58

49:                                               ; preds = %30
  br label %50

50:                                               ; preds = %49
  br label %51

51:                                               ; preds = %50
  %52 = load ptr, ptr %4, align 8
  call void @libusb_unref_device(ptr noundef %52)
  %53 = load ptr, ptr %7, align 8
  %54 = getelementptr inbounds %struct.libusb_device_handle, ptr %53, i32 0, i32 0
  %55 = call i32 @pthread_mutex_destroy(ptr noundef %54)
  %56 = load ptr, ptr %7, align 8
  call void @free(ptr noundef %56)
  %57 = load i32, ptr %9, align 4
  store i32 %57, ptr %3, align 4
  br label %72

58:                                               ; preds = %30
  %59 = load ptr, ptr %6, align 8
  %60 = getelementptr inbounds %struct.libusb_context, ptr %59, i32 0, i32 6
  %61 = call i32 @pthread_mutex_lock(ptr noundef %60)
  %62 = load ptr, ptr %7, align 8
  %63 = getelementptr inbounds %struct.libusb_device_handle, ptr %62, i32 0, i32 2
  %64 = load ptr, ptr %6, align 8
  %65 = getelementptr inbounds %struct.libusb_context, ptr %64, i32 0, i32 5
  call void @list_add(ptr noundef %63, ptr noundef %65)
  %66 = load ptr, ptr %6, align 8
  %67 = getelementptr inbounds %struct.libusb_context, ptr %66, i32 0, i32 6
  %68 = call i32 @pthread_mutex_unlock(ptr noundef %67)
  %69 = load ptr, ptr %7, align 8
  %70 = load ptr, ptr %5, align 8
  store ptr %69, ptr %70, align 8
  %71 = load ptr, ptr %6, align 8
  call void @usbi_fd_notification(ptr noundef %71)
  store i32 0, ptr %3, align 4
  br label %72

72:                                               ; preds = %58, %51, %28, %21
  %73 = load i32, ptr %3, align 4
  ret i32 %73
}

; Function Attrs: noinline nounwind optnone uwtable
define ptr @libusb_open_device_with_vid_pid(ptr noundef %0, i16 noundef zeroext %1, i16 noundef zeroext %2) #0 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i16, align 2
  %7 = alloca i16, align 2
  %8 = alloca ptr, align 8
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  %11 = alloca ptr, align 8
  %12 = alloca i64, align 8
  %13 = alloca i32, align 4
  %14 = alloca %struct.libusb_device_descriptor, align 2
  store ptr %0, ptr %5, align 8
  store i16 %1, ptr %6, align 2
  store i16 %2, ptr %7, align 2
  store ptr null, ptr %9, align 8
  store ptr null, ptr %11, align 8
  store i64 0, ptr %12, align 8
  %15 = load ptr, ptr %5, align 8
  %16 = call i64 @libusb_get_device_list(ptr noundef %15, ptr noundef %8)
  %17 = icmp slt i64 %16, 0
  br i1 %17, label %18, label %19

18:                                               ; preds = %3
  store ptr null, ptr %4, align 8
  br label %64

19:                                               ; preds = %3
  br label %20

20:                                               ; preds = %49, %19
  %21 = load ptr, ptr %8, align 8
  %22 = load i64, ptr %12, align 8
  %23 = add i64 %22, 1
  store i64 %23, ptr %12, align 8
  %24 = getelementptr inbounds ptr, ptr %21, i64 %22
  %25 = load ptr, ptr %24, align 8
  store ptr %25, ptr %10, align 8
  %26 = icmp ne ptr %25, null
  br i1 %26, label %27, label %50

27:                                               ; preds = %20
  %28 = load ptr, ptr %10, align 8
  %29 = call i32 @libusb_get_device_descriptor(ptr noundef %28, ptr noundef %14)
  store i32 %29, ptr %13, align 4
  %30 = load i32, ptr %13, align 4
  %31 = icmp slt i32 %30, 0
  br i1 %31, label %32, label %33

32:                                               ; preds = %27
  br label %61

33:                                               ; preds = %27
  %34 = getelementptr inbounds %struct.libusb_device_descriptor, ptr %14, i32 0, i32 7
  %35 = load i16, ptr %34, align 2
  %36 = zext i16 %35 to i32
  %37 = load i16, ptr %6, align 2
  %38 = zext i16 %37 to i32
  %39 = icmp eq i32 %36, %38
  br i1 %39, label %40, label %49

40:                                               ; preds = %33
  %41 = getelementptr inbounds %struct.libusb_device_descriptor, ptr %14, i32 0, i32 8
  %42 = load i16, ptr %41, align 2
  %43 = zext i16 %42 to i32
  %44 = load i16, ptr %7, align 2
  %45 = zext i16 %44 to i32
  %46 = icmp eq i32 %43, %45
  br i1 %46, label %47, label %49

47:                                               ; preds = %40
  %48 = load ptr, ptr %10, align 8
  store ptr %48, ptr %9, align 8
  br label %50

49:                                               ; preds = %40, %33
  br label %20, !llvm.loop !14

50:                                               ; preds = %47, %20
  %51 = load ptr, ptr %9, align 8
  %52 = icmp ne ptr %51, null
  br i1 %52, label %53, label %60

53:                                               ; preds = %50
  %54 = load ptr, ptr %9, align 8
  %55 = call i32 @libusb_open(ptr noundef %54, ptr noundef %11)
  store i32 %55, ptr %13, align 4
  %56 = load i32, ptr %13, align 4
  %57 = icmp slt i32 %56, 0
  br i1 %57, label %58, label %59

58:                                               ; preds = %53
  store ptr null, ptr %11, align 8
  br label %59

59:                                               ; preds = %58, %53
  br label %60

60:                                               ; preds = %59, %50
  br label %61

61:                                               ; preds = %60, %32
  %62 = load ptr, ptr %8, align 8
  call void @libusb_free_device_list(ptr noundef %62, i32 noundef 1)
  %63 = load ptr, ptr %11, align 8
  store ptr %63, ptr %4, align 8
  br label %64

64:                                               ; preds = %61, %18
  %65 = load ptr, ptr %4, align 8
  ret ptr %65
}

declare i32 @libusb_get_device_descriptor(ptr noundef, ptr noundef) #3

; Function Attrs: noinline nounwind optnone uwtable
define void @libusb_close(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca i8, align 1
  %5 = alloca i64, align 8
  store ptr %0, ptr %2, align 8
  store i8 1, ptr %4, align 1
  %6 = load ptr, ptr %2, align 8
  %7 = icmp ne ptr %6, null
  br i1 %7, label %9, label %8

8:                                                ; preds = %1
  br label %73

9:                                                ; preds = %1
  br label %10

10:                                               ; preds = %9
  br label %11

11:                                               ; preds = %10
  %12 = load ptr, ptr %2, align 8
  %13 = getelementptr inbounds %struct.libusb_device_handle, ptr %12, i32 0, i32 3
  %14 = load ptr, ptr %13, align 8
  %15 = getelementptr inbounds %struct.libusb_device, ptr %14, i32 0, i32 2
  %16 = load ptr, ptr %15, align 8
  store ptr %16, ptr %3, align 8
  %17 = load ptr, ptr %3, align 8
  %18 = getelementptr inbounds %struct.libusb_context, ptr %17, i32 0, i32 12
  %19 = call i32 @pthread_mutex_lock(ptr noundef %18)
  %20 = load ptr, ptr %3, align 8
  %21 = getelementptr inbounds %struct.libusb_context, ptr %20, i32 0, i32 11
  %22 = load i32, ptr %21, align 8
  %23 = add i32 %22, 1
  store i32 %23, ptr %21, align 8
  %24 = load ptr, ptr %3, align 8
  %25 = getelementptr inbounds %struct.libusb_context, ptr %24, i32 0, i32 12
  %26 = call i32 @pthread_mutex_unlock(ptr noundef %25)
  %27 = load ptr, ptr %3, align 8
  %28 = getelementptr inbounds %struct.libusb_context, ptr %27, i32 0, i32 2
  %29 = getelementptr inbounds [2 x i32], ptr %28, i64 0, i64 1
  %30 = load i32, ptr %29, align 4
  %31 = call i64 @"\01_write"(i32 noundef %30, ptr noundef %4, i64 noundef 1)
  store i64 %31, ptr %5, align 8
  %32 = load i64, ptr %5, align 8
  %33 = icmp sle i64 %32, 0
  br i1 %33, label %34, label %48

34:                                               ; preds = %11
  %35 = load ptr, ptr %3, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %35, i32 noundef 2, ptr noundef @__FUNCTION__.libusb_close, ptr noundef @.str.5)
  %36 = load ptr, ptr %3, align 8
  %37 = load ptr, ptr %2, align 8
  call void @do_close(ptr noundef %36, ptr noundef %37)
  %38 = load ptr, ptr %3, align 8
  %39 = getelementptr inbounds %struct.libusb_context, ptr %38, i32 0, i32 12
  %40 = call i32 @pthread_mutex_lock(ptr noundef %39)
  %41 = load ptr, ptr %3, align 8
  %42 = getelementptr inbounds %struct.libusb_context, ptr %41, i32 0, i32 11
  %43 = load i32, ptr %42, align 8
  %44 = add i32 %43, -1
  store i32 %44, ptr %42, align 8
  %45 = load ptr, ptr %3, align 8
  %46 = getelementptr inbounds %struct.libusb_context, ptr %45, i32 0, i32 12
  %47 = call i32 @pthread_mutex_unlock(ptr noundef %46)
  br label %73

48:                                               ; preds = %11
  %49 = load ptr, ptr %3, align 8
  call void @libusb_lock_events(ptr noundef %49)
  %50 = load ptr, ptr %3, align 8
  %51 = getelementptr inbounds %struct.libusb_context, ptr %50, i32 0, i32 2
  %52 = getelementptr inbounds [2 x i32], ptr %51, i64 0, i64 0
  %53 = load i32, ptr %52, align 8
  %54 = call i64 @"\01_read"(i32 noundef %53, ptr noundef %4, i64 noundef 1)
  store i64 %54, ptr %5, align 8
  %55 = load i64, ptr %5, align 8
  %56 = icmp sle i64 %55, 0
  br i1 %56, label %57, label %59

57:                                               ; preds = %48
  %58 = load ptr, ptr %3, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %58, i32 noundef 2, ptr noundef @__FUNCTION__.libusb_close, ptr noundef @.str.6)
  br label %59

59:                                               ; preds = %57, %48
  %60 = load ptr, ptr %3, align 8
  %61 = load ptr, ptr %2, align 8
  call void @do_close(ptr noundef %60, ptr noundef %61)
  %62 = load ptr, ptr %3, align 8
  %63 = getelementptr inbounds %struct.libusb_context, ptr %62, i32 0, i32 12
  %64 = call i32 @pthread_mutex_lock(ptr noundef %63)
  %65 = load ptr, ptr %3, align 8
  %66 = getelementptr inbounds %struct.libusb_context, ptr %65, i32 0, i32 11
  %67 = load i32, ptr %66, align 8
  %68 = add i32 %67, -1
  store i32 %68, ptr %66, align 8
  %69 = load ptr, ptr %3, align 8
  %70 = getelementptr inbounds %struct.libusb_context, ptr %69, i32 0, i32 12
  %71 = call i32 @pthread_mutex_unlock(ptr noundef %70)
  %72 = load ptr, ptr %3, align 8
  call void @libusb_unlock_events(ptr noundef %72)
  br label %73

73:                                               ; preds = %59, %34, %8
  ret void
}

; Function Attrs: noinline nounwind optnone uwtable
define internal void @do_close(ptr noundef %0, ptr noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
  store ptr %1, ptr %4, align 8
  %8 = load ptr, ptr %3, align 8
  call void @libusb_lock_events(ptr noundef %8)
  %9 = load ptr, ptr %3, align 8
  %10 = getelementptr inbounds %struct.libusb_context, ptr %9, i32 0, i32 8
  %11 = call i32 @pthread_mutex_lock(ptr noundef %10)
  %12 = load ptr, ptr %3, align 8
  %13 = getelementptr inbounds %struct.libusb_context, ptr %12, i32 0, i32 7
  %14 = getelementptr inbounds %struct.list_head, ptr %13, i32 0, i32 1
  %15 = load ptr, ptr %14, align 8
  %16 = ptrtoint ptr %15 to i64
  %17 = sub i64 %16, ptrtoint (ptr getelementptr inbounds (%struct.usbi_transfer, ptr null, i32 0, i32 1) to i64)
  %18 = inttoptr i64 %17 to ptr
  store ptr %18, ptr %5, align 8
  %19 = load ptr, ptr %5, align 8
  %20 = getelementptr inbounds %struct.usbi_transfer, ptr %19, i32 0, i32 1
  %21 = getelementptr inbounds %struct.list_head, ptr %20, i32 0, i32 1
  %22 = load ptr, ptr %21, align 8
  %23 = ptrtoint ptr %22 to i64
  %24 = sub i64 %23, ptrtoint (ptr getelementptr inbounds (%struct.usbi_transfer, ptr null, i32 0, i32 1) to i64)
  %25 = inttoptr i64 %24 to ptr
  store ptr %25, ptr %6, align 8
  br label %26

26:                                               ; preds = %74, %2
  %27 = load ptr, ptr %5, align 8
  %28 = getelementptr inbounds %struct.usbi_transfer, ptr %27, i32 0, i32 1
  %29 = load ptr, ptr %3, align 8
  %30 = getelementptr inbounds %struct.libusb_context, ptr %29, i32 0, i32 7
  %31 = icmp ne ptr %28, %30
  br i1 %31, label %32, label %83

32:                                               ; preds = %26
  %33 = load ptr, ptr %5, align 8
  %34 = getelementptr inbounds i8, ptr %33, i64 112
  store ptr %34, ptr %7, align 8
  %35 = load ptr, ptr %7, align 8
  %36 = getelementptr inbounds %struct.libusb_transfer, ptr %35, i32 0, i32 0
  %37 = load ptr, ptr %36, align 8
  %38 = load ptr, ptr %4, align 8
  %39 = icmp ne ptr %37, %38
  br i1 %39, label %40, label %41

40:                                               ; preds = %32
  br label %74

41:                                               ; preds = %32
  %42 = load ptr, ptr %5, align 8
  %43 = getelementptr inbounds %struct.usbi_transfer, ptr %42, i32 0, i32 4
  %44 = load i8, ptr %43, align 4
  %45 = zext i8 %44 to i32
  %46 = and i32 %45, 8
  %47 = icmp ne i32 %46, 0
  br i1 %47, label %61, label %48

48:                                               ; preds = %41
  %49 = load ptr, ptr %3, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %49, i32 noundef 3, ptr noundef @__FUNCTION__.do_close, ptr noundef @.str.32)
  %50 = load ptr, ptr %5, align 8
  %51 = getelementptr inbounds %struct.usbi_transfer, ptr %50, i32 0, i32 4
  %52 = load i8, ptr %51, align 4
  %53 = zext i8 %52 to i32
  %54 = and i32 %53, 4
  %55 = icmp ne i32 %54, 0
  br i1 %55, label %56, label %58

56:                                               ; preds = %48
  %57 = load ptr, ptr %3, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %57, i32 noundef 2, ptr noundef @__FUNCTION__.do_close, ptr noundef @.str.33)
  br label %60

58:                                               ; preds = %48
  %59 = load ptr, ptr %3, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %59, i32 noundef 3, ptr noundef @__FUNCTION__.do_close, ptr noundef @.str.34)
  br label %60

60:                                               ; preds = %58, %56
  br label %61

61:                                               ; preds = %60, %41
  %62 = load ptr, ptr %5, align 8
  %63 = getelementptr inbounds %struct.usbi_transfer, ptr %62, i32 0, i32 5
  %64 = call i32 @pthread_mutex_lock(ptr noundef %63)
  %65 = load ptr, ptr %5, align 8
  %66 = getelementptr inbounds %struct.usbi_transfer, ptr %65, i32 0, i32 1
  call void @list_del(ptr noundef %66)
  %67 = load ptr, ptr %7, align 8
  %68 = getelementptr inbounds %struct.libusb_transfer, ptr %67, i32 0, i32 0
  store ptr null, ptr %68, align 8
  %69 = load ptr, ptr %5, align 8
  %70 = getelementptr inbounds %struct.usbi_transfer, ptr %69, i32 0, i32 5
  %71 = call i32 @pthread_mutex_unlock(ptr noundef %70)
  br label %72

72:                                               ; preds = %61
  br label %73

73:                                               ; preds = %72
  br label %74

74:                                               ; preds = %73, %40
  %75 = load ptr, ptr %6, align 8
  store ptr %75, ptr %5, align 8
  %76 = load ptr, ptr %6, align 8
  %77 = getelementptr inbounds %struct.usbi_transfer, ptr %76, i32 0, i32 1
  %78 = getelementptr inbounds %struct.list_head, ptr %77, i32 0, i32 1
  %79 = load ptr, ptr %78, align 8
  %80 = ptrtoint ptr %79 to i64
  %81 = sub i64 %80, ptrtoint (ptr getelementptr inbounds (%struct.usbi_transfer, ptr null, i32 0, i32 1) to i64)
  %82 = inttoptr i64 %81 to ptr
  store ptr %82, ptr %6, align 8
  br label %26, !llvm.loop !15

83:                                               ; preds = %26
  %84 = load ptr, ptr %3, align 8
  %85 = getelementptr inbounds %struct.libusb_context, ptr %84, i32 0, i32 8
  %86 = call i32 @pthread_mutex_unlock(ptr noundef %85)
  %87 = load ptr, ptr %3, align 8
  call void @libusb_unlock_events(ptr noundef %87)
  %88 = load ptr, ptr %3, align 8
  %89 = getelementptr inbounds %struct.libusb_context, ptr %88, i32 0, i32 6
  %90 = call i32 @pthread_mutex_lock(ptr noundef %89)
  %91 = load ptr, ptr %4, align 8
  %92 = getelementptr inbounds %struct.libusb_device_handle, ptr %91, i32 0, i32 2
  call void @list_del(ptr noundef %92)
  %93 = load ptr, ptr %3, align 8
  %94 = getelementptr inbounds %struct.libusb_context, ptr %93, i32 0, i32 6
  %95 = call i32 @pthread_mutex_unlock(ptr noundef %94)
  %96 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 5), align 8
  %97 = load ptr, ptr %4, align 8
  call void %96(ptr noundef %97)
  %98 = load ptr, ptr %4, align 8
  %99 = getelementptr inbounds %struct.libusb_device_handle, ptr %98, i32 0, i32 3
  %100 = load ptr, ptr %99, align 8
  call void @libusb_unref_device(ptr noundef %100)
  %101 = load ptr, ptr %4, align 8
  %102 = getelementptr inbounds %struct.libusb_device_handle, ptr %101, i32 0, i32 0
  %103 = call i32 @pthread_mutex_destroy(ptr noundef %102)
  %104 = load ptr, ptr %4, align 8
  call void @free(ptr noundef %104)
  ret void
}

; Function Attrs: noinline nounwind optnone uwtable
define ptr @libusb_get_device(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds %struct.libusb_device_handle, ptr %3, i32 0, i32 3
  %5 = load ptr, ptr %4, align 8
  ret ptr %5
}

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_get_configuration(ptr noundef %0, ptr noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i8, align 1
  store ptr %0, ptr %3, align 8
  store ptr %1, ptr %4, align 8
  store i32 -12, ptr %5, align 4
  br label %7

7:                                                ; preds = %2
  br label %8

8:                                                ; preds = %7
  %9 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 9), align 8
  %10 = icmp ne ptr %9, null
  br i1 %10, label %11, label %16

11:                                               ; preds = %8
  %12 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 9), align 8
  %13 = load ptr, ptr %3, align 8
  %14 = load ptr, ptr %4, align 8
  %15 = call i32 %12(ptr noundef %13, ptr noundef %14)
  store i32 %15, ptr %5, align 4
  br label %16

16:                                               ; preds = %11, %8
  %17 = load i32, ptr %5, align 4
  %18 = icmp eq i32 %17, -12
  br i1 %18, label %19, label %44

19:                                               ; preds = %16
  store i8 0, ptr %6, align 1
  br label %20

20:                                               ; preds = %19
  br label %21

21:                                               ; preds = %20
  %22 = load ptr, ptr %3, align 8
  %23 = call i32 @libusb_control_transfer(ptr noundef %22, i8 noundef zeroext -128, i8 noundef zeroext 8, i16 noundef zeroext 0, i16 noundef zeroext 0, ptr noundef %6, i16 noundef zeroext 1, i32 noundef 1000)
  store i32 %23, ptr %5, align 4
  %24 = load i32, ptr %5, align 4
  %25 = icmp eq i32 %24, 0
  br i1 %25, label %26, label %32

26:                                               ; preds = %21
  %27 = load ptr, ptr %3, align 8
  %28 = getelementptr inbounds %struct.libusb_device_handle, ptr %27, i32 0, i32 3
  %29 = load ptr, ptr %28, align 8
  %30 = getelementptr inbounds %struct.libusb_device, ptr %29, i32 0, i32 2
  %31 = load ptr, ptr %30, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %31, i32 noundef 3, ptr noundef @__FUNCTION__.libusb_get_configuration, ptr noundef @.str.7)
  store i32 -1, ptr %5, align 4
  br label %43

32:                                               ; preds = %21
  %33 = load i32, ptr %5, align 4
  %34 = icmp eq i32 %33, 1
  br i1 %34, label %35, label %39

35:                                               ; preds = %32
  store i32 0, ptr %5, align 4
  %36 = load i8, ptr %6, align 1
  %37 = zext i8 %36 to i32
  %38 = load ptr, ptr %4, align 8
  store i32 %37, ptr %38, align 4
  br label %42

39:                                               ; preds = %32
  br label %40

40:                                               ; preds = %39
  br label %41

41:                                               ; preds = %40
  br label %42

42:                                               ; preds = %41, %35
  br label %43

43:                                               ; preds = %42, %26
  br label %44

44:                                               ; preds = %43, %16
  %45 = load i32, ptr %5, align 4
  %46 = icmp eq i32 %45, 0
  br i1 %46, label %47, label %50

47:                                               ; preds = %44
  br label %48

48:                                               ; preds = %47
  br label %49

49:                                               ; preds = %48
  br label %50

50:                                               ; preds = %49, %44
  %51 = load i32, ptr %5, align 4
  ret i32 %51
}

declare i32 @libusb_control_transfer(ptr noundef, i8 noundef zeroext, i8 noundef zeroext, i16 noundef zeroext, i16 noundef zeroext, ptr noundef, i16 noundef zeroext, i32 noundef) #3

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_set_configuration(ptr noundef %0, i32 noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
  store i32 %1, ptr %4, align 4
  br label %5

5:                                                ; preds = %2
  br label %6

6:                                                ; preds = %5
  %7 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 10), align 8
  %8 = load ptr, ptr %3, align 8
  %9 = load i32, ptr %4, align 4
  %10 = call i32 %7(ptr noundef %8, i32 noundef %9)
  ret i32 %10
}

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_claim_interface(ptr noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
  store i32 %1, ptr %5, align 4
  store i32 0, ptr %6, align 4
  br label %7

7:                                                ; preds = %2
  br label %8

8:                                                ; preds = %7
  %9 = load i32, ptr %5, align 4
  %10 = icmp sge i32 %9, 32
  br i1 %10, label %11, label %12

11:                                               ; preds = %8
  store i32 -2, ptr %3, align 4
  br label %46

12:                                               ; preds = %8
  %13 = load ptr, ptr %4, align 8
  %14 = getelementptr inbounds %struct.libusb_device_handle, ptr %13, i32 0, i32 0
  %15 = call i32 @pthread_mutex_lock(ptr noundef %14)
  %16 = load ptr, ptr %4, align 8
  %17 = getelementptr inbounds %struct.libusb_device_handle, ptr %16, i32 0, i32 1
  %18 = load i64, ptr %17, align 8
  %19 = load i32, ptr %5, align 4
  %20 = shl i32 1, %19
  %21 = sext i32 %20 to i64
  %22 = and i64 %18, %21
  %23 = icmp ne i64 %22, 0
  br i1 %23, label %24, label %25

24:                                               ; preds = %12
  br label %41

25:                                               ; preds = %12
  %26 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 11), align 8
  %27 = load ptr, ptr %4, align 8
  %28 = load i32, ptr %5, align 4
  %29 = call i32 %26(ptr noundef %27, i32 noundef %28)
  store i32 %29, ptr %6, align 4
  %30 = load i32, ptr %6, align 4
  %31 = icmp eq i32 %30, 0
  br i1 %31, label %32, label %40

32:                                               ; preds = %25
  %33 = load i32, ptr %5, align 4
  %34 = shl i32 1, %33
  %35 = sext i32 %34 to i64
  %36 = load ptr, ptr %4, align 8
  %37 = getelementptr inbounds %struct.libusb_device_handle, ptr %36, i32 0, i32 1
  %38 = load i64, ptr %37, align 8
  %39 = or i64 %38, %35
  store i64 %39, ptr %37, align 8
  br label %40

40:                                               ; preds = %32, %25
  br label %41

41:                                               ; preds = %40, %24
  %42 = load ptr, ptr %4, align 8
  %43 = getelementptr inbounds %struct.libusb_device_handle, ptr %42, i32 0, i32 0
  %44 = call i32 @pthread_mutex_unlock(ptr noundef %43)
  %45 = load i32, ptr %6, align 4
  store i32 %45, ptr %3, align 4
  br label %46

46:                                               ; preds = %41, %11
  %47 = load i32, ptr %3, align 4
  ret i32 %47
}

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_release_interface(ptr noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
  store i32 %1, ptr %5, align 4
  br label %7

7:                                                ; preds = %2
  br label %8

8:                                                ; preds = %7
  %9 = load i32, ptr %5, align 4
  %10 = icmp sge i32 %9, 32
  br i1 %10, label %11, label %12

11:                                               ; preds = %8
  store i32 -2, ptr %3, align 4
  br label %47

12:                                               ; preds = %8
  %13 = load ptr, ptr %4, align 8
  %14 = getelementptr inbounds %struct.libusb_device_handle, ptr %13, i32 0, i32 0
  %15 = call i32 @pthread_mutex_lock(ptr noundef %14)
  %16 = load ptr, ptr %4, align 8
  %17 = getelementptr inbounds %struct.libusb_device_handle, ptr %16, i32 0, i32 1
  %18 = load i64, ptr %17, align 8
  %19 = load i32, ptr %5, align 4
  %20 = shl i32 1, %19
  %21 = sext i32 %20 to i64
  %22 = and i64 %18, %21
  %23 = icmp ne i64 %22, 0
  br i1 %23, label %25, label %24

24:                                               ; preds = %12
  store i32 -5, ptr %6, align 4
  br label %42

25:                                               ; preds = %12
  %26 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 12), align 8
  %27 = load ptr, ptr %4, align 8
  %28 = load i32, ptr %5, align 4
  %29 = call i32 %26(ptr noundef %27, i32 noundef %28)
  store i32 %29, ptr %6, align 4
  %30 = load i32, ptr %6, align 4
  %31 = icmp eq i32 %30, 0
  br i1 %31, label %32, label %41

32:                                               ; preds = %25
  %33 = load i32, ptr %5, align 4
  %34 = shl i32 1, %33
  %35 = xor i32 %34, -1
  %36 = sext i32 %35 to i64
  %37 = load ptr, ptr %4, align 8
  %38 = getelementptr inbounds %struct.libusb_device_handle, ptr %37, i32 0, i32 1
  %39 = load i64, ptr %38, align 8
  %40 = and i64 %39, %36
  store i64 %40, ptr %38, align 8
  br label %41

41:                                               ; preds = %32, %25
  br label %42

42:                                               ; preds = %41, %24
  %43 = load ptr, ptr %4, align 8
  %44 = getelementptr inbounds %struct.libusb_device_handle, ptr %43, i32 0, i32 0
  %45 = call i32 @pthread_mutex_unlock(ptr noundef %44)
  %46 = load i32, ptr %6, align 4
  store i32 %46, ptr %3, align 4
  br label %47

47:                                               ; preds = %42, %11
  %48 = load i32, ptr %3, align 4
  ret i32 %48
}

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_set_interface_alt_setting(ptr noundef %0, i32 noundef %1, i32 noundef %2) #0 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store ptr %0, ptr %5, align 8
  store i32 %1, ptr %6, align 4
  store i32 %2, ptr %7, align 4
  br label %8

8:                                                ; preds = %3
  br label %9

9:                                                ; preds = %8
  %10 = load i32, ptr %6, align 4
  %11 = icmp sge i32 %10, 32
  br i1 %11, label %12, label %13

12:                                               ; preds = %9
  store i32 -2, ptr %4, align 4
  br label %38

13:                                               ; preds = %9
  %14 = load ptr, ptr %5, align 8
  %15 = getelementptr inbounds %struct.libusb_device_handle, ptr %14, i32 0, i32 0
  %16 = call i32 @pthread_mutex_lock(ptr noundef %15)
  %17 = load ptr, ptr %5, align 8
  %18 = getelementptr inbounds %struct.libusb_device_handle, ptr %17, i32 0, i32 1
  %19 = load i64, ptr %18, align 8
  %20 = load i32, ptr %6, align 4
  %21 = shl i32 1, %20
  %22 = sext i32 %21 to i64
  %23 = and i64 %19, %22
  %24 = icmp ne i64 %23, 0
  br i1 %24, label %29, label %25

25:                                               ; preds = %13
  %26 = load ptr, ptr %5, align 8
  %27 = getelementptr inbounds %struct.libusb_device_handle, ptr %26, i32 0, i32 0
  %28 = call i32 @pthread_mutex_unlock(ptr noundef %27)
  store i32 -5, ptr %4, align 4
  br label %38

29:                                               ; preds = %13
  %30 = load ptr, ptr %5, align 8
  %31 = getelementptr inbounds %struct.libusb_device_handle, ptr %30, i32 0, i32 0
  %32 = call i32 @pthread_mutex_unlock(ptr noundef %31)
  %33 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 13), align 8
  %34 = load ptr, ptr %5, align 8
  %35 = load i32, ptr %6, align 4
  %36 = load i32, ptr %7, align 4
  %37 = call i32 %33(ptr noundef %34, i32 noundef %35, i32 noundef %36)
  store i32 %37, ptr %4, align 4
  br label %38

38:                                               ; preds = %29, %25, %12
  %39 = load i32, ptr %4, align 4
  ret i32 %39
}

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_clear_halt(ptr noundef %0, i8 noundef zeroext %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca i8, align 1
  store ptr %0, ptr %3, align 8
  store i8 %1, ptr %4, align 1
  br label %5

5:                                                ; preds = %2
  br label %6

6:                                                ; preds = %5
  %7 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 14), align 8
  %8 = load ptr, ptr %3, align 8
  %9 = load i8, ptr %4, align 1
  %10 = call i32 %7(ptr noundef %8, i8 noundef zeroext %9)
  ret i32 %10
}

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_reset_device(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  br label %3

3:                                                ; preds = %1
  br label %4

4:                                                ; preds = %3
  %5 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 15), align 8
  %6 = load ptr, ptr %2, align 8
  %7 = call i32 %5(ptr noundef %6)
  ret i32 %7
}

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_kernel_driver_active(ptr noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
  store i32 %1, ptr %5, align 4
  br label %6

6:                                                ; preds = %2
  br label %7

7:                                                ; preds = %6
  %8 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 16), align 8
  %9 = icmp ne ptr %8, null
  br i1 %9, label %10, label %15

10:                                               ; preds = %7
  %11 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 16), align 8
  %12 = load ptr, ptr %4, align 8
  %13 = load i32, ptr %5, align 4
  %14 = call i32 %11(ptr noundef %12, i32 noundef %13)
  store i32 %14, ptr %3, align 4
  br label %16

15:                                               ; preds = %7
  store i32 -12, ptr %3, align 4
  br label %16

16:                                               ; preds = %15, %10
  %17 = load i32, ptr %3, align 4
  ret i32 %17
}

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_detach_kernel_driver(ptr noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
  store i32 %1, ptr %5, align 4
  br label %6

6:                                                ; preds = %2
  br label %7

7:                                                ; preds = %6
  %8 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 17), align 8
  %9 = icmp ne ptr %8, null
  br i1 %9, label %10, label %15

10:                                               ; preds = %7
  %11 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 17), align 8
  %12 = load ptr, ptr %4, align 8
  %13 = load i32, ptr %5, align 4
  %14 = call i32 %11(ptr noundef %12, i32 noundef %13)
  store i32 %14, ptr %3, align 4
  br label %16

15:                                               ; preds = %7
  store i32 -12, ptr %3, align 4
  br label %16

16:                                               ; preds = %15, %10
  %17 = load i32, ptr %3, align 4
  ret i32 %17
}

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_attach_kernel_driver(ptr noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
  store i32 %1, ptr %5, align 4
  br label %6

6:                                                ; preds = %2
  br label %7

7:                                                ; preds = %6
  %8 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 18), align 8
  %9 = icmp ne ptr %8, null
  br i1 %9, label %10, label %15

10:                                               ; preds = %7
  %11 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 18), align 8
  %12 = load ptr, ptr %4, align 8
  %13 = load i32, ptr %5, align 4
  %14 = call i32 %11(ptr noundef %12, i32 noundef %13)
  store i32 %14, ptr %3, align 4
  br label %16

15:                                               ; preds = %7
  store i32 -12, ptr %3, align 4
  br label %16

16:                                               ; preds = %15, %10
  %17 = load i32, ptr %3, align 4
  ret i32 %17
}

; Function Attrs: noinline nounwind optnone uwtable
define void @libusb_set_debug(ptr noundef %0, i32 noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
  store i32 %1, ptr %4, align 4
  %5 = load ptr, ptr %3, align 8
  %6 = icmp ne ptr %5, null
  br i1 %6, label %9, label %7

7:                                                ; preds = %2
  %8 = load ptr, ptr @usbi_default_context, align 8
  store ptr %8, ptr %3, align 8
  br label %9

9:                                                ; preds = %7, %2
  %10 = load ptr, ptr %3, align 8
  %11 = getelementptr inbounds %struct.libusb_context, ptr %10, i32 0, i32 1
  %12 = load i32, ptr %11, align 4
  %13 = icmp ne i32 %12, 0
  br i1 %13, label %18, label %14

14:                                               ; preds = %9
  %15 = load i32, ptr %4, align 4
  %16 = load ptr, ptr %3, align 8
  %17 = getelementptr inbounds %struct.libusb_context, ptr %16, i32 0, i32 0
  store i32 %15, ptr %17, align 8
  br label %18

18:                                               ; preds = %14, %9
  ret void
}

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_init(ptr noundef %0) #0 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
  %7 = call ptr @getenv(ptr noundef @.str.8)
  store ptr %7, ptr %4, align 8
  store i32 0, ptr %6, align 4
  %8 = call i32 @pthread_mutex_lock(ptr noundef @default_context_lock)
  %9 = load ptr, ptr %3, align 8
  %10 = icmp ne ptr %9, null
  br i1 %10, label %20, label %11

11:                                               ; preds = %1
  %12 = load ptr, ptr @usbi_default_context, align 8
  %13 = icmp ne ptr %12, null
  br i1 %13, label %14, label %20

14:                                               ; preds = %11
  br label %15

15:                                               ; preds = %14
  br label %16

16:                                               ; preds = %15
  %17 = load i32, ptr @default_context_refcnt, align 4
  %18 = add nsw i32 %17, 1
  store i32 %18, ptr @default_context_refcnt, align 4
  %19 = call i32 @pthread_mutex_unlock(ptr noundef @default_context_lock)
  store i32 0, ptr %2, align 4
  br label %109

20:                                               ; preds = %11, %1
  %21 = call ptr @malloc(i64 noundef 616) #11
  store ptr %21, ptr %5, align 8
  %22 = load ptr, ptr %5, align 8
  %23 = icmp ne ptr %22, null
  br i1 %23, label %25, label %24

24:                                               ; preds = %20
  store i32 -11, ptr %6, align 4
  br label %106

25:                                               ; preds = %20
  %26 = load ptr, ptr %5, align 8
  %27 = load ptr, ptr %5, align 8
  %28 = call i64 @llvm.objectsize.i64.p0(ptr %27, i1 false, i1 true, i1 false)
  %29 = call ptr @__memset_chk(ptr noundef %26, i32 noundef 0, i64 noundef 616, i64 noundef %28) #10
  %30 = load ptr, ptr %4, align 8
  %31 = icmp ne ptr %30, null
  br i1 %31, label %32, label %45

32:                                               ; preds = %25
  %33 = load ptr, ptr %4, align 8
  %34 = call i32 @atoi(ptr noundef %33)
  %35 = load ptr, ptr %5, align 8
  %36 = getelementptr inbounds %struct.libusb_context, ptr %35, i32 0, i32 0
  store i32 %34, ptr %36, align 8
  %37 = load ptr, ptr %5, align 8
  %38 = getelementptr inbounds %struct.libusb_context, ptr %37, i32 0, i32 0
  %39 = load i32, ptr %38, align 8
  %40 = icmp ne i32 %39, 0
  br i1 %40, label %41, label %44

41:                                               ; preds = %32
  %42 = load ptr, ptr %5, align 8
  %43 = getelementptr inbounds %struct.libusb_context, ptr %42, i32 0, i32 1
  store i32 1, ptr %43, align 4
  br label %44

44:                                               ; preds = %41, %32
  br label %45

45:                                               ; preds = %44, %25
  br label %46

46:                                               ; preds = %45
  br label %47

47:                                               ; preds = %46
  %48 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 1), align 8
  %49 = icmp ne ptr %48, null
  br i1 %49, label %50, label %58

50:                                               ; preds = %47
  %51 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 1), align 8
  %52 = load ptr, ptr %5, align 8
  %53 = call i32 %51(ptr noundef %52)
  store i32 %53, ptr %6, align 4
  %54 = load i32, ptr %6, align 4
  %55 = icmp ne i32 %54, 0
  br i1 %55, label %56, label %57

56:                                               ; preds = %50
  br label %104

57:                                               ; preds = %50
  br label %58

58:                                               ; preds = %57, %47
  %59 = load ptr, ptr %5, align 8
  %60 = getelementptr inbounds %struct.libusb_context, ptr %59, i32 0, i32 4
  %61 = call i32 @pthread_mutex_init(ptr noundef %60, ptr noundef null)
  %62 = load ptr, ptr %5, align 8
  %63 = getelementptr inbounds %struct.libusb_context, ptr %62, i32 0, i32 6
  %64 = call i32 @pthread_mutex_init(ptr noundef %63, ptr noundef null)
  %65 = load ptr, ptr %5, align 8
  %66 = getelementptr inbounds %struct.libusb_context, ptr %65, i32 0, i32 3
  call void @list_init(ptr noundef %66)
  %67 = load ptr, ptr %5, align 8
  %68 = getelementptr inbounds %struct.libusb_context, ptr %67, i32 0, i32 5
  call void @list_init(ptr noundef %68)
  %69 = load ptr, ptr %5, align 8
  %70 = call i32 @usbi_io_init(ptr noundef %69)
  store i32 %70, ptr %6, align 4
  %71 = load i32, ptr %6, align 4
  %72 = icmp slt i32 %71, 0
  br i1 %72, label %73, label %79

73:                                               ; preds = %58
  %74 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 2), align 8
  %75 = icmp ne ptr %74, null
  br i1 %75, label %76, label %78

76:                                               ; preds = %73
  %77 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 2), align 8
  call void %77()
  br label %78

78:                                               ; preds = %76, %73
  br label %97

79:                                               ; preds = %58
  %80 = load ptr, ptr %3, align 8
  %81 = icmp ne ptr %80, null
  br i1 %81, label %82, label %85

82:                                               ; preds = %79
  %83 = load ptr, ptr %5, align 8
  %84 = load ptr, ptr %3, align 8
  store ptr %83, ptr %84, align 8
  br label %95

85:                                               ; preds = %79
  %86 = load ptr, ptr @usbi_default_context, align 8
  %87 = icmp ne ptr %86, null
  br i1 %87, label %94, label %88

88:                                               ; preds = %85
  br label %89

89:                                               ; preds = %88
  br label %90

90:                                               ; preds = %89
  %91 = load ptr, ptr %5, align 8
  store ptr %91, ptr @usbi_default_context, align 8
  %92 = load i32, ptr @default_context_refcnt, align 4
  %93 = add nsw i32 %92, 1
  store i32 %93, ptr @default_context_refcnt, align 4
  br label %94

94:                                               ; preds = %90, %85
  br label %95

95:                                               ; preds = %94, %82
  %96 = call i32 @pthread_mutex_unlock(ptr noundef @default_context_lock)
  store i32 0, ptr %2, align 4
  br label %109

97:                                               ; preds = %78
  %98 = load ptr, ptr %5, align 8
  %99 = getelementptr inbounds %struct.libusb_context, ptr %98, i32 0, i32 6
  %100 = call i32 @pthread_mutex_destroy(ptr noundef %99)
  %101 = load ptr, ptr %5, align 8
  %102 = getelementptr inbounds %struct.libusb_context, ptr %101, i32 0, i32 4
  %103 = call i32 @pthread_mutex_destroy(ptr noundef %102)
  br label %104

104:                                              ; preds = %97, %56
  %105 = load ptr, ptr %5, align 8
  call void @free(ptr noundef %105)
  br label %106

106:                                              ; preds = %104, %24
  %107 = call i32 @pthread_mutex_unlock(ptr noundef @default_context_lock)
  %108 = load i32, ptr %6, align 4
  store i32 %108, ptr %2, align 4
  br label %109

109:                                              ; preds = %106, %95, %16
  %110 = load i32, ptr %2, align 4
  ret i32 %110
}

declare ptr @getenv(ptr noundef) #3

declare i32 @atoi(ptr noundef) #3

; Function Attrs: noinline nounwind optnone uwtable
define internal void @list_init(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  %3 = load ptr, ptr %2, align 8
  %4 = load ptr, ptr %2, align 8
  %5 = getelementptr inbounds %struct.list_head, ptr %4, i32 0, i32 1
  store ptr %3, ptr %5, align 8
  %6 = load ptr, ptr %2, align 8
  %7 = getelementptr inbounds %struct.list_head, ptr %6, i32 0, i32 0
  store ptr %3, ptr %7, align 8
  ret void
}

declare i32 @usbi_io_init(ptr noundef) #3

; Function Attrs: noinline nounwind optnone uwtable
define void @libusb_exit(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  br label %3

3:                                                ; preds = %1
  br label %4

4:                                                ; preds = %3
  %5 = load ptr, ptr %2, align 8
  %6 = icmp ne ptr %5, null
  br i1 %6, label %9, label %7

7:                                                ; preds = %4
  %8 = load ptr, ptr @usbi_default_context, align 8
  store ptr %8, ptr %2, align 8
  br label %9

9:                                                ; preds = %7, %4
  %10 = load ptr, ptr %2, align 8
  %11 = load ptr, ptr @usbi_default_context, align 8
  %12 = icmp eq ptr %10, %11
  br i1 %12, label %13, label %26

13:                                               ; preds = %9
  %14 = call i32 @pthread_mutex_lock(ptr noundef @default_context_lock)
  %15 = load i32, ptr @default_context_refcnt, align 4
  %16 = add nsw i32 %15, -1
  store i32 %16, ptr @default_context_refcnt, align 4
  %17 = icmp sgt i32 %16, 0
  br i1 %17, label %18, label %22

18:                                               ; preds = %13
  br label %19

19:                                               ; preds = %18
  br label %20

20:                                               ; preds = %19
  %21 = call i32 @pthread_mutex_unlock(ptr noundef @default_context_lock)
  br label %50

22:                                               ; preds = %13
  br label %23

23:                                               ; preds = %22
  br label %24

24:                                               ; preds = %23
  store ptr null, ptr @usbi_default_context, align 8
  %25 = call i32 @pthread_mutex_unlock(ptr noundef @default_context_lock)
  br label %26

26:                                               ; preds = %24, %9
  %27 = load ptr, ptr %2, align 8
  %28 = getelementptr inbounds %struct.libusb_context, ptr %27, i32 0, i32 5
  %29 = getelementptr inbounds %struct.list_head, ptr %28, i32 0, i32 1
  %30 = load ptr, ptr %29, align 8
  %31 = load ptr, ptr %2, align 8
  %32 = getelementptr inbounds %struct.libusb_context, ptr %31, i32 0, i32 5
  %33 = icmp eq ptr %30, %32
  br i1 %33, label %36, label %34

34:                                               ; preds = %26
  %35 = load ptr, ptr %2, align 8
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %35, i32 noundef 2, ptr noundef @__FUNCTION__.libusb_exit, ptr noundef @.str.9)
  br label %36

36:                                               ; preds = %34, %26
  %37 = load ptr, ptr %2, align 8
  call void @usbi_io_exit(ptr noundef %37)
  %38 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 2), align 8
  %39 = icmp ne ptr %38, null
  br i1 %39, label %40, label %42

40:                                               ; preds = %36
  %41 = load ptr, ptr getelementptr inbounds (%struct.usbi_os_backend, ptr @darwin_backend, i32 0, i32 2), align 8
  call void %41()
  br label %42

42:                                               ; preds = %40, %36
  %43 = load ptr, ptr %2, align 8
  %44 = getelementptr inbounds %struct.libusb_context, ptr %43, i32 0, i32 6
  %45 = call i32 @pthread_mutex_destroy(ptr noundef %44)
  %46 = load ptr, ptr %2, align 8
  %47 = getelementptr inbounds %struct.libusb_context, ptr %46, i32 0, i32 4
  %48 = call i32 @pthread_mutex_destroy(ptr noundef %47)
  %49 = load ptr, ptr %2, align 8
  call void @free(ptr noundef %49)
  br label %50

50:                                               ; preds = %42, %20
  ret void
}

declare void @usbi_io_exit(ptr noundef) #3

; Function Attrs: noinline nounwind optnone uwtable
define i32 @libusb_has_capability(i32 noundef %0) #0 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
  %5 = load i32, ptr %3, align 4
  store i32 %5, ptr %4, align 4
  %6 = load i32, ptr %4, align 4
  switch i32 %6, label %8 [
    i32 0, label %7
  ]

7:                                                ; preds = %1
  store i32 1, ptr %2, align 4
  br label %9

8:                                                ; preds = %1
  store i32 0, ptr %2, align 4
  br label %9

9:                                                ; preds = %8, %7
  %10 = load i32, ptr %2, align 4
  ret i32 %10
}

; Function Attrs: noinline nounwind optnone uwtable
define hidden void @usbi_log_v(ptr noundef %0, i32 noundef %1, ptr noundef %2, ptr noundef %3, ptr noundef %4) #0 {
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  %11 = alloca ptr, align 8
  %12 = alloca ptr, align 8
  %13 = alloca %struct.timeval, align 8
  store ptr %0, ptr %6, align 8
  store i32 %1, ptr %7, align 4
  store ptr %2, ptr %8, align 8
  store ptr %3, ptr %9, align 8
  store ptr %4, ptr %10, align 8
  %14 = load ptr, ptr @__stdoutp, align 8
  store ptr %14, ptr %11, align 8
  %15 = load ptr, ptr %6, align 8
  %16 = icmp ne ptr %15, null
  br i1 %16, label %19, label %17

17:                                               ; preds = %5
  %18 = load ptr, ptr @usbi_default_context, align 8
  store ptr %18, ptr %6, align 8
  br label %19

19:                                               ; preds = %17, %5
  %20 = load ptr, ptr %6, align 8
  %21 = getelementptr inbounds %struct.libusb_context, ptr %20, i32 0, i32 0
  %22 = load i32, ptr %21, align 8
  %23 = icmp ne i32 %22, 0
  br i1 %23, label %25, label %24

24:                                               ; preds = %19
  br label %99

25:                                               ; preds = %19
  %26 = load i32, ptr %7, align 4
  %27 = icmp eq i32 %26, 2
  br i1 %27, label %28, label %34

28:                                               ; preds = %25
  %29 = load ptr, ptr %6, align 8
  %30 = getelementptr inbounds %struct.libusb_context, ptr %29, i32 0, i32 0
  %31 = load i32, ptr %30, align 8
  %32 = icmp slt i32 %31, 2
  br i1 %32, label %33, label %34

33:                                               ; preds = %28
  br label %99

34:                                               ; preds = %28, %25
  %35 = load i32, ptr %7, align 4
  %36 = icmp eq i32 %35, 1
  br i1 %36, label %37, label %43

37:                                               ; preds = %34
  %38 = load ptr, ptr %6, align 8
  %39 = getelementptr inbounds %struct.libusb_context, ptr %38, i32 0, i32 0
  %40 = load i32, ptr %39, align 8
  %41 = icmp slt i32 %40, 3
  br i1 %41, label %42, label %43

42:                                               ; preds = %37
  br label %99

43:                                               ; preds = %37, %34
  %44 = call i32 @gettimeofday(ptr noundef %13, ptr noundef null)
  %45 = load i64, ptr @usbi_log_v.first, align 8
  %46 = icmp ne i64 %45, 0
  br i1 %46, label %52, label %47

47:                                               ; preds = %43
  %48 = getelementptr inbounds %struct.timeval, ptr %13, i32 0, i32 0
  %49 = load i64, ptr %48, align 8
  store i64 %49, ptr @usbi_log_v.first, align 8
  %50 = getelementptr inbounds %struct.timeval, ptr %13, i32 0, i32 1
  %51 = load i32, ptr %50, align 8
  store i32 %51, ptr getelementptr inbounds (%struct.timeval, ptr @usbi_log_v.first, i32 0, i32 1), align 8
  br label %52

52:                                               ; preds = %47, %43
  %53 = getelementptr inbounds %struct.timeval, ptr %13, i32 0, i32 1
  %54 = load i32, ptr %53, align 8
  %55 = load i32, ptr getelementptr inbounds (%struct.timeval, ptr @usbi_log_v.first, i32 0, i32 1), align 8
  %56 = icmp slt i32 %54, %55
  br i1 %56, label %57, label %64

57:                                               ; preds = %52
  %58 = getelementptr inbounds %struct.timeval, ptr %13, i32 0, i32 0
  %59 = load i64, ptr %58, align 8
  %60 = add nsw i64 %59, -1
  store i64 %60, ptr %58, align 8
  %61 = getelementptr inbounds %struct.timeval, ptr %13, i32 0, i32 1
  %62 = load i32, ptr %61, align 8
  %63 = add nsw i32 %62, 1000000
  store i32 %63, ptr %61, align 8
  br label %64

64:                                               ; preds = %57, %52
  %65 = load i64, ptr @usbi_log_v.first, align 8
  %66 = getelementptr inbounds %struct.timeval, ptr %13, i32 0, i32 0
  %67 = load i64, ptr %66, align 8
  %68 = sub nsw i64 %67, %65
  store i64 %68, ptr %66, align 8
  %69 = load i32, ptr getelementptr inbounds (%struct.timeval, ptr @usbi_log_v.first, i32 0, i32 1), align 8
  %70 = getelementptr inbounds %struct.timeval, ptr %13, i32 0, i32 1
  %71 = load i32, ptr %70, align 8
  %72 = sub nsw i32 %71, %69
  store i32 %72, ptr %70, align 8
  %73 = load i32, ptr %7, align 4
  switch i32 %73, label %81 [
    i32 1, label %74
    i32 2, label %75
    i32 3, label %77
    i32 0, label %79
  ]

74:                                               ; preds = %64
  store ptr @.str.10, ptr %12, align 8
  br label %83

75:                                               ; preds = %64
  %76 = load ptr, ptr @__stderrp, align 8
  store ptr %76, ptr %11, align 8
  store ptr @.str.11, ptr %12, align 8
  br label %83

77:                                               ; preds = %64
  %78 = load ptr, ptr @__stderrp, align 8
  store ptr %78, ptr %11, align 8
  store ptr @.str.12, ptr %12, align 8
  br label %83

79:                                               ; preds = %64
  %80 = load ptr, ptr @__stderrp, align 8
  store ptr %80, ptr %11, align 8
  store ptr @.str.13, ptr %12, align 8
  br label %83

81:                                               ; preds = %64
  %82 = load ptr, ptr @__stderrp, align 8
  store ptr %82, ptr %11, align 8
  store ptr @.str.14, ptr %12, align 8
  br label %83

83:                                               ; preds = %81, %79, %77, %75, %74
  %84 = load ptr, ptr %11, align 8
  %85 = getelementptr inbounds %struct.timeval, ptr %13, i32 0, i32 0
  %86 = load i64, ptr %85, align 8
  %87 = trunc i64 %86 to i32
  %88 = getelementptr inbounds %struct.timeval, ptr %13, i32 0, i32 1
  %89 = load i32, ptr %88, align 8
  %90 = load ptr, ptr %12, align 8
  %91 = load ptr, ptr %8, align 8
  %92 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %84, ptr noundef @.str.15, i32 noundef %87, i32 noundef %89, ptr noundef %90, ptr noundef %91) #10
  %93 = load ptr, ptr %11, align 8
  %94 = load ptr, ptr %9, align 8
  %95 = load ptr, ptr %10, align 8
  %96 = call i32 @vfprintf(ptr noundef %93, ptr noundef %94, ptr noundef %95) #10
  %97 = load ptr, ptr %11, align 8
  %98 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %97, ptr noundef @.str.16) #10
  br label %99

99:                                               ; preds = %83, %42, %33, %24
  ret void
}

declare i32 @gettimeofday(ptr noundef, ptr noundef) #3

; Function Attrs: nounwind
declare i32 @fprintf(ptr noundef, ptr noundef, ...) #4

; Function Attrs: nounwind
declare i32 @vfprintf(ptr noundef, ptr noundef, ptr noundef) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #7

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #7

; Function Attrs: noinline nounwind optnone uwtable
define ptr @libusb_error_name(i32 noundef %0) #0 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
  %5 = load i32, ptr %3, align 4
  store i32 %5, ptr %4, align 4
  %6 = load i32, ptr %4, align 4
  switch i32 %6, label %21 [
    i32 0, label %7
    i32 -1, label %8
    i32 -2, label %9
    i32 -3, label %10
    i32 -4, label %11
    i32 -5, label %12
    i32 -6, label %13
    i32 -7, label %14
    i32 -8, label %15
    i32 -9, label %16
    i32 -10, label %17
    i32 -11, label %18
    i32 -12, label %19
    i32 -99, label %20
  ]

7:                                                ; preds = %1
  store ptr @.str.17, ptr %2, align 8
  br label %22

8:                                                ; preds = %1
  store ptr @.str.18, ptr %2, align 8
  br label %22

9:                                                ; preds = %1
  store ptr @.str.19, ptr %2, align 8
  br label %22

10:                                               ; preds = %1
  store ptr @.str.20, ptr %2, align 8
  br label %22

11:                                               ; preds = %1
  store ptr @.str.21, ptr %2, align 8
  br label %22

12:                                               ; preds = %1
  store ptr @.str.22, ptr %2, align 8
  br label %22

13:                                               ; preds = %1
  store ptr @.str.23, ptr %2, align 8
  br label %22

14:                                               ; preds = %1
  store ptr @.str.24, ptr %2, align 8
  br label %22

15:                                               ; preds = %1
  store ptr @.str.25, ptr %2, align 8
  br label %22

16:                                               ; preds = %1
  store ptr @.str.26, ptr %2, align 8
  br label %22

17:                                               ; preds = %1
  store ptr @.str.27, ptr %2, align 8
  br label %22

18:                                               ; preds = %1
  store ptr @.str.28, ptr %2, align 8
  br label %22

19:                                               ; preds = %1
  store ptr @.str.29, ptr %2, align 8
  br label %22

20:                                               ; preds = %1
  store ptr @.str.30, ptr %2, align 8
  br label %22

21:                                               ; preds = %1
  store ptr @.str.31, ptr %2, align 8
  br label %22

22:                                               ; preds = %21, %20, %19, %18, %17, %16, %15, %14, %13, %12, %11, %10, %9, %8, %7
  %23 = load ptr, ptr %2, align 8
  ret ptr %23
}

; Function Attrs: noinline nounwind optnone uwtable
define ptr @libusb_get_version() #0 {
  ret ptr @libusb_version_internal
}

attributes #0 = { noinline nounwind optnone uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #1 = { allocsize(1) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #2 = { allocsize(0,1) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #3 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #5 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { allocsize(0) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #7 = { nocallback nofree nosync nounwind willreturn }
attributes #8 = { allocsize(1) }
attributes #9 = { allocsize(0,1) }
attributes #10 = { nounwind }
attributes #11 = { allocsize(0) }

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
