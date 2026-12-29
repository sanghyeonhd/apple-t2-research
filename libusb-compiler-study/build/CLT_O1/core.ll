; ModuleID = '/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/source/libusb-1.0.9/libusb/core.c'
source_filename = "/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/source/libusb-1.0.9/libusb/core.c"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-apple-macosx10.13.0"

%struct.usbi_os_backend = type { ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, i64, i64, i64, i64 }
%struct.libusb_version = type { i16, i16, i16, i16, ptr, ptr }
%struct._opaque_pthread_mutex_t = type { i64, [56 x i8] }
%struct.__va_list_tag = type { i32, i32, ptr, ptr }
%struct.libusb_interface = type { ptr, i32 }
%struct.libusb_interface_descriptor = type { i8, i8, i8, i8, i8, i8, i8, i8, i8, ptr, ptr, i32 }
%struct.libusb_endpoint_descriptor = type { i8, i8, i8, i8, i16, i8, i8, i8, ptr, i32 }
%struct.libusb_device_descriptor = type { i8, i8, i16, i8, i8, i8, i8, i16, i16, i16, i8, i8, i8, i8 }
%struct.timeval = type { i64, i32 }

@darwin_backend = external constant %struct.usbi_os_backend, align 8
@usbi_backend = hidden local_unnamed_addr constant ptr @darwin_backend, align 8
@.str = private unnamed_addr constant [1 x i8] zeroinitializer, align 1
@libusb_version_internal = hidden constant %struct.libusb_version { i16 1, i16 0, i16 9, i16 0, ptr @.str, ptr @.str }, align 8
@usbi_default_context = hidden local_unnamed_addr global ptr null, align 8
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
@default_context_refcnt = internal unnamed_addr global i32 0, align 4
@__FUNCTION__.libusb_exit = private unnamed_addr constant [12 x i8] c"libusb_exit\00", align 1
@.str.9 = private unnamed_addr constant [35 x i8] c"application left some devices open\00", align 1
@__stdoutp = external local_unnamed_addr global ptr, align 8
@usbi_log_v.first.0 = internal unnamed_addr global i64 0, align 8
@usbi_log_v.first.1 = internal unnamed_addr global i32 0, align 8
@.str.10 = private unnamed_addr constant [5 x i8] c"info\00", align 1
@__stderrp = external local_unnamed_addr global ptr, align 8
@.str.11 = private unnamed_addr constant [8 x i8] c"warning\00", align 1
@.str.12 = private unnamed_addr constant [6 x i8] c"error\00", align 1
@.str.13 = private unnamed_addr constant [6 x i8] c"debug\00", align 1
@.str.14 = private unnamed_addr constant [8 x i8] c"unknown\00", align 1
@.str.15 = private unnamed_addr constant [25 x i8] c"libusb: %d.%06d %s [%s] \00", align 1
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

; Function Attrs: nounwind uwtable
define hidden noundef ptr @discovered_devs_append(ptr noundef %0, ptr noundef %1) local_unnamed_addr #0 {
  %3 = load i64, ptr %0, align 8, !tbaa !6
  %4 = getelementptr inbounds i8, ptr %0, i64 8
  %5 = load i64, ptr %4, align 8, !tbaa !11
  %6 = icmp ult i64 %3, %5
  br i1 %6, label %15, label %7

7:                                                ; preds = %2
  %8 = add i64 %5, 8
  %9 = shl i64 %8, 3
  %10 = add i64 %9, 16
  %11 = tail call ptr @realloc(ptr noundef nonnull %0, i64 noundef %10) #17
  %12 = icmp eq ptr %11, null
  br i1 %12, label %26, label %13

13:                                               ; preds = %7
  %14 = getelementptr inbounds i8, ptr %11, i64 8
  store i64 %8, ptr %14, align 8, !tbaa !11
  br label %15

15:                                               ; preds = %2, %13
  %16 = phi ptr [ %11, %13 ], [ %0, %2 ]
  %17 = tail call i32 @pthread_mutex_lock(ptr noundef %1) #18
  %18 = getelementptr inbounds i8, ptr %1, i64 64
  %19 = load i32, ptr %18, align 8, !tbaa !12
  %20 = add nsw i32 %19, 1
  store i32 %20, ptr %18, align 8, !tbaa !12
  %21 = tail call i32 @pthread_mutex_unlock(ptr noundef %1) #18
  %22 = getelementptr inbounds i8, ptr %16, i64 16
  %23 = getelementptr inbounds [0 x ptr], ptr %22, i64 0, i64 %3
  store ptr %1, ptr %23, align 8, !tbaa !18
  %24 = load i64, ptr %16, align 8, !tbaa !6
  %25 = add i64 %24, 1
  store i64 %25, ptr %16, align 8, !tbaa !6
  br label %26

26:                                               ; preds = %15, %7
  %27 = phi ptr [ %11, %7 ], [ %16, %15 ]
  ret ptr %27
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(i64 immarg, ptr nocapture) #1

; Function Attrs: nounwind uwtable
define noundef ptr @libusb_ref_device(ptr noundef returned %0) local_unnamed_addr #0 {
  %2 = tail call i32 @pthread_mutex_lock(ptr noundef %0) #18
  %3 = getelementptr inbounds i8, ptr %0, i64 64
  %4 = load i32, ptr %3, align 8, !tbaa !12
  %5 = add nsw i32 %4, 1
  store i32 %5, ptr %3, align 8, !tbaa !12
  %6 = tail call i32 @pthread_mutex_unlock(ptr noundef %0) #18
  ret ptr %0
}

; Function Attrs: mustprogress nounwind willreturn allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite)
declare noalias noundef ptr @realloc(ptr allocptr nocapture noundef, i64 noundef) local_unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(i64 immarg, ptr nocapture) #1

; Function Attrs: nounwind uwtable
define hidden noundef ptr @usbi_alloc_device(ptr noundef %0, i64 noundef %1) local_unnamed_addr #0 {
  %3 = load i64, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 200), align 8, !tbaa !19
  %4 = add i64 %3, 112
  %5 = tail call ptr @calloc(i64 noundef 1, i64 noundef %4) #19
  %6 = icmp eq ptr %5, null
  br i1 %6, label %25, label %7

7:                                                ; preds = %2
  %8 = tail call i32 @pthread_mutex_init(ptr noundef nonnull %5, ptr noundef null) #18
  %9 = icmp eq i32 %8, 0
  br i1 %9, label %11, label %10

10:                                               ; preds = %7
  tail call void @free(ptr noundef %5)
  br label %25

11:                                               ; preds = %7
  %12 = getelementptr inbounds i8, ptr %5, i64 72
  store ptr %0, ptr %12, align 8, !tbaa !21
  %13 = getelementptr inbounds i8, ptr %5, i64 64
  store i32 1, ptr %13, align 8, !tbaa !12
  %14 = getelementptr inbounds i8, ptr %5, i64 104
  store i64 %1, ptr %14, align 8, !tbaa !22
  %15 = getelementptr inbounds i8, ptr %5, i64 84
  store i32 0, ptr %15, align 4, !tbaa !23
  %16 = getelementptr inbounds i8, ptr %5, i64 112
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %16, i8 noundef 0, i64 noundef %3, i1 noundef false) #18
  %17 = getelementptr inbounds i8, ptr %0, i64 32
  %18 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %17) #18
  %19 = getelementptr inbounds i8, ptr %5, i64 88
  %20 = getelementptr inbounds i8, ptr %0, i64 16
  %21 = getelementptr inbounds i8, ptr %0, i64 24
  %22 = load ptr, ptr %21, align 8, !tbaa !24
  %23 = getelementptr inbounds i8, ptr %5, i64 96
  store ptr %22, ptr %23, align 8, !tbaa !24
  store ptr %20, ptr %19, align 8, !tbaa !25
  store ptr %19, ptr %22, align 8, !tbaa !25
  store ptr %19, ptr %21, align 8, !tbaa !24
  %24 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %17) #18
  br label %25

25:                                               ; preds = %2, %11, %10
  %26 = phi ptr [ null, %10 ], [ %5, %11 ], [ null, %2 ]
  ret ptr %26
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @calloc(i64 noundef, i64 noundef) local_unnamed_addr #3

declare i32 @pthread_mutex_init(ptr noundef, ptr noundef) local_unnamed_addr #4

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr nocapture noundef) local_unnamed_addr #5

declare i32 @pthread_mutex_lock(ptr noundef) local_unnamed_addr #4

declare i32 @pthread_mutex_unlock(ptr noundef) local_unnamed_addr #4

; Function Attrs: nounwind uwtable
define hidden range(i32 -2147483648, 1) i32 @usbi_sanitize_device(ptr noundef %0) local_unnamed_addr #0 {
  %2 = alloca [18 x i8], align 16
  %3 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(i64 18, ptr nonnull %2) #18
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %3) #18
  %4 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 48), align 8, !tbaa !26
  %5 = call i32 %4(ptr noundef %0, ptr noundef nonnull %2, ptr noundef nonnull %3) #18
  %6 = icmp slt i32 %5, 0
  br i1 %6, label %16, label %7

7:                                                ; preds = %1
  %8 = getelementptr inbounds i8, ptr %2, i64 17
  %9 = load i8, ptr %8, align 1, !tbaa !27
  %10 = icmp ugt i8 %9, 8
  br i1 %10, label %11, label %14

11:                                               ; preds = %7
  %12 = getelementptr inbounds i8, ptr %0, i64 72
  %13 = load ptr, ptr %12, align 8, !tbaa !21
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %13, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.usbi_sanitize_device, ptr noundef nonnull @.str.1)
  br label %16

14:                                               ; preds = %7
  %15 = getelementptr inbounds i8, ptr %0, i64 82
  store i8 %9, ptr %15, align 2, !tbaa !28
  br label %16

16:                                               ; preds = %1, %14, %11
  %17 = phi i32 [ -1, %11 ], [ 0, %14 ], [ %5, %1 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %3) #18
  call void @llvm.lifetime.end.p0(i64 18, ptr nonnull %2) #18
  ret i32 %17
}

; Function Attrs: nofree nounwind uwtable
define hidden void @usbi_log(ptr noundef %0, i32 noundef %1, ptr noundef %2, ptr nocapture noundef readonly %3, ...) local_unnamed_addr #6 {
  %5 = alloca [1 x %struct.__va_list_tag], align 16
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %5) #18
  call void @llvm.va_start.p0(ptr nonnull %5)
  call void @usbi_log_v(ptr noundef %0, i32 noundef %1, ptr noundef %2, ptr noundef %3, ptr noundef nonnull %5)
  call void @llvm.va_end.p0(ptr %5)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %5) #18
  ret void
}

; Function Attrs: nounwind uwtable
define hidden ptr @usbi_get_device_by_session_id(ptr noundef %0, i64 noundef %1) local_unnamed_addr #0 {
  %3 = getelementptr inbounds i8, ptr %0, i64 32
  %4 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %3) #18
  %5 = getelementptr inbounds i8, ptr %0, i64 16
  %6 = getelementptr inbounds i8, ptr %0, i64 24
  %7 = load ptr, ptr %6, align 8, !tbaa !18
  %8 = ptrtoint ptr %7 to i64
  %9 = add i64 %8, -88
  %10 = inttoptr i64 %9 to ptr
  %11 = getelementptr inbounds i8, ptr %10, i64 88
  %12 = icmp eq ptr %11, %5
  br i1 %12, label %26, label %13

13:                                               ; preds = %2, %18
  %14 = phi ptr [ %23, %18 ], [ %10, %2 ]
  %15 = getelementptr inbounds i8, ptr %14, i64 104
  %16 = load i64, ptr %15, align 8, !tbaa !22
  %17 = icmp eq i64 %16, %1
  br i1 %17, label %26, label %18

18:                                               ; preds = %13
  %19 = getelementptr inbounds i8, ptr %14, i64 96
  %20 = load ptr, ptr %19, align 8, !tbaa !18
  %21 = ptrtoint ptr %20 to i64
  %22 = add i64 %21, -88
  %23 = inttoptr i64 %22 to ptr
  %24 = getelementptr inbounds i8, ptr %23, i64 88
  %25 = icmp eq ptr %24, %5
  br i1 %25, label %26, label %13, !llvm.loop !29

26:                                               ; preds = %18, %13, %2
  %27 = phi ptr [ null, %2 ], [ null, %18 ], [ %14, %13 ]
  %28 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %3) #18
  ret ptr %27
}

; Function Attrs: nounwind uwtable
define i64 @libusb_get_device_list(ptr noundef %0, ptr nocapture noundef writeonly %1) local_unnamed_addr #0 {
  %3 = alloca ptr, align 8
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %3) #18
  %4 = tail call dereferenceable_or_null(80) ptr @malloc(i64 noundef 80) #20
  %5 = icmp eq ptr %4, null
  br i1 %5, label %56, label %6

6:                                                ; preds = %2
  store i64 0, ptr %4, align 8, !tbaa !6
  %7 = getelementptr inbounds i8, ptr %4, i64 8
  store i64 8, ptr %7, align 8, !tbaa !11
  store ptr %4, ptr %3, align 8, !tbaa !18
  %8 = icmp eq ptr %0, null
  %9 = load ptr, ptr @usbi_default_context, align 8
  %10 = select i1 %8, ptr %9, ptr %0
  %11 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 24), align 8, !tbaa !32
  %12 = call i32 %11(ptr noundef %10, ptr noundef nonnull %3) #18
  %13 = icmp slt i32 %12, 0
  br i1 %13, label %14, label %16

14:                                               ; preds = %6
  %15 = sext i32 %12 to i64
  br label %41

16:                                               ; preds = %6
  %17 = load ptr, ptr %3, align 8, !tbaa !18
  %18 = load i64, ptr %17, align 8, !tbaa !6
  %19 = shl i64 %18, 3
  %20 = add i64 %19, 8
  %21 = call ptr @malloc(i64 noundef %20) #20
  %22 = icmp eq ptr %21, null
  br i1 %22, label %41, label %23

23:                                               ; preds = %16
  %24 = getelementptr inbounds ptr, ptr %21, i64 %18
  store ptr null, ptr %24, align 8, !tbaa !18
  %25 = icmp sgt i64 %18, 0
  br i1 %25, label %26, label %40

26:                                               ; preds = %23, %26
  %27 = phi i64 [ %38, %26 ], [ 0, %23 ]
  %28 = load ptr, ptr %3, align 8, !tbaa !18
  %29 = getelementptr inbounds i8, ptr %28, i64 16
  %30 = getelementptr inbounds [0 x ptr], ptr %29, i64 0, i64 %27
  %31 = load ptr, ptr %30, align 8, !tbaa !18
  %32 = call i32 @pthread_mutex_lock(ptr noundef %31) #18
  %33 = getelementptr inbounds i8, ptr %31, i64 64
  %34 = load i32, ptr %33, align 8, !tbaa !12
  %35 = add nsw i32 %34, 1
  store i32 %35, ptr %33, align 8, !tbaa !12
  %36 = call i32 @pthread_mutex_unlock(ptr noundef %31) #18
  %37 = getelementptr inbounds ptr, ptr %21, i64 %27
  store ptr %31, ptr %37, align 8, !tbaa !18
  %38 = add nuw nsw i64 %27, 1
  %39 = icmp eq i64 %38, %18
  br i1 %39, label %40, label %26, !llvm.loop !33

40:                                               ; preds = %26, %23
  store ptr %21, ptr %1, align 8, !tbaa !18
  br label %41

41:                                               ; preds = %16, %40, %14
  %42 = phi i64 [ %15, %14 ], [ %18, %40 ], [ -11, %16 ]
  %43 = load ptr, ptr %3, align 8, !tbaa !18
  %44 = load i64, ptr %43, align 8, !tbaa !6
  %45 = icmp eq i64 %44, 0
  br i1 %45, label %55, label %46

46:                                               ; preds = %41
  %47 = getelementptr inbounds i8, ptr %43, i64 16
  br label %48

48:                                               ; preds = %48, %46
  %49 = phi i64 [ 0, %46 ], [ %52, %48 ]
  %50 = getelementptr inbounds [0 x ptr], ptr %47, i64 0, i64 %49
  %51 = load ptr, ptr %50, align 8, !tbaa !18
  call void @libusb_unref_device(ptr noundef %51)
  %52 = add nuw i64 %49, 1
  %53 = load i64, ptr %43, align 8, !tbaa !6
  %54 = icmp ult i64 %52, %53
  br i1 %54, label %48, label %55, !llvm.loop !34

55:                                               ; preds = %48, %41
  call void @free(ptr noundef %43)
  br label %57

56:                                               ; preds = %2
  store ptr %4, ptr %3, align 8, !tbaa !18
  br label %57

57:                                               ; preds = %56, %55
  %58 = phi i64 [ %42, %55 ], [ -11, %56 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3) #18
  ret i64 %58
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #7

; Function Attrs: nounwind uwtable
define void @libusb_free_device_list(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = icmp eq ptr %0, null
  br i1 %3, label %17, label %4

4:                                                ; preds = %2
  %5 = icmp eq i32 %1, 0
  br i1 %5, label %16, label %6

6:                                                ; preds = %4
  %7 = load ptr, ptr %0, align 8, !tbaa !18
  %8 = icmp eq ptr %7, null
  br i1 %8, label %16, label %9

9:                                                ; preds = %6, %9
  %10 = phi i64 [ %12, %9 ], [ 0, %6 ]
  %11 = phi ptr [ %14, %9 ], [ %7, %6 ]
  %12 = add nuw nsw i64 %10, 1
  tail call void @libusb_unref_device(ptr noundef nonnull %11)
  %13 = getelementptr inbounds ptr, ptr %0, i64 %12
  %14 = load ptr, ptr %13, align 8, !tbaa !18
  %15 = icmp eq ptr %14, null
  br i1 %15, label %16, label %9, !llvm.loop !35

16:                                               ; preds = %9, %6, %4
  tail call void @free(ptr noundef %0)
  br label %17

17:                                               ; preds = %2, %16
  ret void
}

; Function Attrs: nounwind uwtable
define void @libusb_unref_device(ptr noundef %0) local_unnamed_addr #0 {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %29, label %3

3:                                                ; preds = %1
  %4 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %0) #18
  %5 = getelementptr inbounds i8, ptr %0, i64 64
  %6 = load i32, ptr %5, align 8, !tbaa !12
  %7 = add nsw i32 %6, -1
  store i32 %7, ptr %5, align 8, !tbaa !12
  %8 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %0) #18
  %9 = icmp eq i32 %7, 0
  br i1 %9, label %10, label %29

10:                                               ; preds = %3
  %11 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 152), align 8, !tbaa !36
  %12 = icmp eq ptr %11, null
  br i1 %12, label %14, label %13

13:                                               ; preds = %10
  tail call void %11(ptr noundef nonnull %0) #18
  br label %14

14:                                               ; preds = %13, %10
  %15 = getelementptr inbounds i8, ptr %0, i64 72
  %16 = load ptr, ptr %15, align 8, !tbaa !21
  %17 = getelementptr inbounds i8, ptr %16, i64 32
  %18 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %17) #18
  %19 = getelementptr inbounds i8, ptr %0, i64 88
  %20 = load ptr, ptr %19, align 8, !tbaa !25
  %21 = getelementptr inbounds i8, ptr %0, i64 96
  %22 = load ptr, ptr %21, align 8, !tbaa !24
  store ptr %20, ptr %22, align 8, !tbaa !25
  %23 = load ptr, ptr %19, align 8, !tbaa !25
  %24 = getelementptr inbounds i8, ptr %23, i64 8
  store ptr %22, ptr %24, align 8, !tbaa !24
  %25 = load ptr, ptr %15, align 8, !tbaa !21
  %26 = getelementptr inbounds i8, ptr %25, i64 32
  %27 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %26) #18
  %28 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %0) #18
  tail call void @free(ptr noundef %0)
  br label %29

29:                                               ; preds = %3, %14, %1
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define zeroext i8 @libusb_get_bus_number(ptr nocapture noundef readonly %0) local_unnamed_addr #8 {
  %2 = getelementptr inbounds i8, ptr %0, i64 80
  %3 = load i8, ptr %2, align 8, !tbaa !37
  ret i8 %3
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define zeroext i8 @libusb_get_device_address(ptr nocapture noundef readonly %0) local_unnamed_addr #8 {
  %2 = getelementptr inbounds i8, ptr %0, i64 81
  %3 = load i8, ptr %2, align 1, !tbaa !38
  ret i8 %3
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define i32 @libusb_get_device_speed(ptr nocapture noundef readonly %0) local_unnamed_addr #8 {
  %2 = getelementptr inbounds i8, ptr %0, i64 84
  %3 = load i32, ptr %2, align 4, !tbaa !23
  ret i32 %3
}

; Function Attrs: nounwind uwtable
define range(i32 -99, 65536) i32 @libusb_get_max_packet_size(ptr noundef %0, i8 noundef zeroext %1) local_unnamed_addr #0 {
  %3 = alloca ptr, align 8
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %3) #18
  %4 = call i32 @libusb_get_active_config_descriptor(ptr noundef %0, ptr noundef nonnull %3) #18
  %5 = icmp slt i32 %4, 0
  br i1 %5, label %6, label %9

6:                                                ; preds = %2
  %7 = getelementptr inbounds i8, ptr %0, i64 72
  %8 = load ptr, ptr %7, align 8, !tbaa !21
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %8, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_max_packet_size, ptr noundef nonnull @.str.2)
  br label %78

9:                                                ; preds = %2
  %10 = load ptr, ptr %3, align 8, !tbaa !18
  %11 = getelementptr inbounds i8, ptr %10, i64 4
  %12 = load i8, ptr %11, align 4, !tbaa !39
  %13 = icmp eq i8 %12, 0
  br i1 %13, label %71, label %14

14:                                               ; preds = %9
  %15 = getelementptr inbounds i8, ptr %10, i64 16
  %16 = load ptr, ptr %15, align 8, !tbaa !42
  %17 = zext i8 %12 to i64
  br label %21

18:                                               ; preds = %68
  %19 = add nuw nsw i64 %22, 1
  %20 = icmp eq i64 %19, %17
  br i1 %20, label %71, label %21, !llvm.loop !43

21:                                               ; preds = %18, %14
  %22 = phi i64 [ 0, %14 ], [ %19, %18 ]
  %23 = phi ptr [ undef, %14 ], [ %70, %18 ]
  %24 = getelementptr inbounds %struct.libusb_interface, ptr %16, i64 %22
  %25 = getelementptr inbounds i8, ptr %24, i64 8
  %26 = load i32, ptr %25, align 8, !tbaa !44
  %27 = icmp sgt i32 %26, 0
  br i1 %27, label %28, label %68

28:                                               ; preds = %21
  %29 = load ptr, ptr %24, align 8, !tbaa !46
  %30 = zext nneg i32 %26 to i64
  br label %35

31:                                               ; preds = %65
  %32 = add nuw nsw i64 %36, 1
  %33 = icmp ult i64 %32, %30
  %34 = icmp eq i64 %32, %30
  br i1 %34, label %68, label %35, !llvm.loop !47

35:                                               ; preds = %31, %28
  %36 = phi i64 [ 0, %28 ], [ %32, %31 ]
  %37 = phi i1 [ true, %28 ], [ %33, %31 ]
  %38 = phi ptr [ %23, %28 ], [ %67, %31 ]
  %39 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %29, i64 %36
  %40 = getelementptr inbounds i8, ptr %39, i64 4
  %41 = load i8, ptr %40, align 4, !tbaa !48
  %42 = icmp ne i8 %41, 0
  br i1 %42, label %43, label %65

43:                                               ; preds = %35
  %44 = getelementptr inbounds i8, ptr %39, i64 16
  %45 = load ptr, ptr %44, align 8, !tbaa !50
  %46 = zext i8 %41 to i64
  %47 = getelementptr inbounds i8, ptr %45, i64 2
  %48 = load i8, ptr %47, align 2, !tbaa !51
  %49 = icmp eq i8 %48, %1
  %50 = select i1 %49, ptr %45, ptr %38
  br i1 %49, label %65, label %51

51:                                               ; preds = %43, %56
  %52 = phi ptr [ %61, %56 ], [ %50, %43 ]
  %53 = phi i64 [ %54, %56 ], [ 0, %43 ]
  %54 = add nuw nsw i64 %53, 1
  %55 = icmp eq i64 %54, %46
  br i1 %55, label %62, label %56, !llvm.loop !53

56:                                               ; preds = %51
  %57 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %45, i64 %54
  %58 = getelementptr inbounds i8, ptr %57, i64 2
  %59 = load i8, ptr %58, align 2, !tbaa !51
  %60 = icmp eq i8 %59, %1
  %61 = select i1 %60, ptr %57, ptr %52
  br i1 %60, label %62, label %51, !llvm.loop !53

62:                                               ; preds = %56, %51
  %63 = phi ptr [ %52, %51 ], [ %61, %56 ]
  %64 = icmp ult i64 %54, %46
  br label %65

65:                                               ; preds = %62, %43, %35
  %66 = phi i1 [ %42, %35 ], [ true, %43 ], [ %64, %62 ]
  %67 = phi ptr [ %38, %35 ], [ %50, %43 ], [ %63, %62 ]
  br i1 %66, label %68, label %31

68:                                               ; preds = %65, %31, %21
  %69 = phi i1 [ %27, %21 ], [ %37, %65 ], [ %33, %31 ]
  %70 = phi ptr [ %23, %21 ], [ %67, %31 ], [ %67, %65 ]
  br i1 %69, label %71, label %18

71:                                               ; preds = %18, %68, %9
  %72 = phi ptr [ null, %9 ], [ %70, %68 ], [ null, %18 ]
  %73 = icmp eq ptr %72, null
  br i1 %73, label %78, label %74

74:                                               ; preds = %71
  %75 = getelementptr inbounds i8, ptr %72, i64 4
  %76 = load i16, ptr %75, align 4, !tbaa !54
  %77 = zext i16 %76 to i32
  call void @libusb_free_config_descriptor(ptr noundef %10) #18
  br label %78

78:                                               ; preds = %71, %74, %6
  %79 = phi i32 [ -99, %6 ], [ %77, %74 ], [ -5, %71 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3) #18
  ret i32 %79
}

declare i32 @libusb_get_active_config_descriptor(ptr noundef, ptr noundef) local_unnamed_addr #4

declare void @libusb_free_config_descriptor(ptr noundef) local_unnamed_addr #4

; Function Attrs: nounwind uwtable
define range(i32 -99, 8189) i32 @libusb_get_max_iso_packet_size(ptr noundef %0, i8 noundef zeroext %1) local_unnamed_addr #0 {
  %3 = alloca ptr, align 8
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %3) #18
  %4 = call i32 @libusb_get_active_config_descriptor(ptr noundef %0, ptr noundef nonnull %3) #18
  %5 = icmp slt i32 %4, 0
  br i1 %5, label %6, label %9

6:                                                ; preds = %2
  %7 = getelementptr inbounds i8, ptr %0, i64 72
  %8 = load ptr, ptr %7, align 8, !tbaa !21
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %8, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_max_iso_packet_size, ptr noundef nonnull @.str.2)
  br label %88

9:                                                ; preds = %2
  %10 = load ptr, ptr %3, align 8, !tbaa !18
  %11 = getelementptr inbounds i8, ptr %10, i64 4
  %12 = load i8, ptr %11, align 4, !tbaa !39
  %13 = icmp eq i8 %12, 0
  br i1 %13, label %71, label %14

14:                                               ; preds = %9
  %15 = getelementptr inbounds i8, ptr %10, i64 16
  %16 = load ptr, ptr %15, align 8, !tbaa !42
  %17 = zext i8 %12 to i64
  br label %21

18:                                               ; preds = %68
  %19 = add nuw nsw i64 %22, 1
  %20 = icmp eq i64 %19, %17
  br i1 %20, label %71, label %21, !llvm.loop !43

21:                                               ; preds = %18, %14
  %22 = phi i64 [ 0, %14 ], [ %19, %18 ]
  %23 = phi ptr [ undef, %14 ], [ %70, %18 ]
  %24 = getelementptr inbounds %struct.libusb_interface, ptr %16, i64 %22
  %25 = getelementptr inbounds i8, ptr %24, i64 8
  %26 = load i32, ptr %25, align 8, !tbaa !44
  %27 = icmp sgt i32 %26, 0
  br i1 %27, label %28, label %68

28:                                               ; preds = %21
  %29 = load ptr, ptr %24, align 8, !tbaa !46
  %30 = zext nneg i32 %26 to i64
  br label %35

31:                                               ; preds = %65
  %32 = add nuw nsw i64 %36, 1
  %33 = icmp ult i64 %32, %30
  %34 = icmp eq i64 %32, %30
  br i1 %34, label %68, label %35, !llvm.loop !47

35:                                               ; preds = %31, %28
  %36 = phi i64 [ 0, %28 ], [ %32, %31 ]
  %37 = phi i1 [ true, %28 ], [ %33, %31 ]
  %38 = phi ptr [ %23, %28 ], [ %67, %31 ]
  %39 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %29, i64 %36
  %40 = getelementptr inbounds i8, ptr %39, i64 4
  %41 = load i8, ptr %40, align 4, !tbaa !48
  %42 = icmp ne i8 %41, 0
  br i1 %42, label %43, label %65

43:                                               ; preds = %35
  %44 = getelementptr inbounds i8, ptr %39, i64 16
  %45 = load ptr, ptr %44, align 8, !tbaa !50
  %46 = zext i8 %41 to i64
  %47 = getelementptr inbounds i8, ptr %45, i64 2
  %48 = load i8, ptr %47, align 2, !tbaa !51
  %49 = icmp eq i8 %48, %1
  %50 = select i1 %49, ptr %45, ptr %38
  br i1 %49, label %65, label %51

51:                                               ; preds = %43, %56
  %52 = phi ptr [ %61, %56 ], [ %50, %43 ]
  %53 = phi i64 [ %54, %56 ], [ 0, %43 ]
  %54 = add nuw nsw i64 %53, 1
  %55 = icmp eq i64 %54, %46
  br i1 %55, label %62, label %56, !llvm.loop !53

56:                                               ; preds = %51
  %57 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %45, i64 %54
  %58 = getelementptr inbounds i8, ptr %57, i64 2
  %59 = load i8, ptr %58, align 2, !tbaa !51
  %60 = icmp eq i8 %59, %1
  %61 = select i1 %60, ptr %57, ptr %52
  br i1 %60, label %62, label %51, !llvm.loop !53

62:                                               ; preds = %56, %51
  %63 = phi ptr [ %52, %51 ], [ %61, %56 ]
  %64 = icmp ult i64 %54, %46
  br label %65

65:                                               ; preds = %62, %43, %35
  %66 = phi i1 [ %42, %35 ], [ true, %43 ], [ %64, %62 ]
  %67 = phi ptr [ %38, %35 ], [ %50, %43 ], [ %63, %62 ]
  br i1 %66, label %68, label %31

68:                                               ; preds = %65, %31, %21
  %69 = phi i1 [ %27, %21 ], [ %37, %65 ], [ %33, %31 ]
  %70 = phi ptr [ %23, %21 ], [ %67, %31 ], [ %67, %65 ]
  br i1 %69, label %71, label %18

71:                                               ; preds = %18, %68, %9
  %72 = phi ptr [ null, %9 ], [ %70, %68 ], [ null, %18 ]
  %73 = icmp eq ptr %72, null
  br i1 %73, label %88, label %74

74:                                               ; preds = %71
  %75 = getelementptr inbounds i8, ptr %72, i64 4
  %76 = load i16, ptr %75, align 4, !tbaa !54
  %77 = getelementptr inbounds i8, ptr %72, i64 3
  %78 = load i8, ptr %77, align 1, !tbaa !55
  call void @libusb_free_config_descriptor(ptr noundef %10) #18
  %79 = zext i16 %76 to i32
  %80 = and i32 %79, 2047
  %81 = and i8 %78, 1
  %82 = icmp eq i8 %81, 0
  %83 = lshr i32 %79, 11
  %84 = and i32 %83, 3
  %85 = add nuw nsw i32 %84, 1
  %86 = select i1 %82, i32 1, i32 %85
  %87 = mul nuw nsw i32 %86, %80
  br label %88

88:                                               ; preds = %71, %74, %6
  %89 = phi i32 [ -99, %6 ], [ %87, %74 ], [ -5, %71 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3) #18
  ret i32 %89
}

declare i32 @pthread_mutex_destroy(ptr noundef) local_unnamed_addr #4

; Function Attrs: nounwind uwtable
define hidden void @usbi_fd_notification(ptr noundef %0) local_unnamed_addr #0 {
  %2 = alloca i8, align 1
  call void @llvm.lifetime.start.p0(i64 1, ptr nonnull %2) #18
  store i8 1, ptr %2, align 1, !tbaa !27
  %3 = icmp eq ptr %0, null
  br i1 %3, label %31, label %4

4:                                                ; preds = %1
  %5 = getelementptr inbounds i8, ptr %0, i64 344
  %6 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %5) #18
  %7 = getelementptr inbounds i8, ptr %0, i64 336
  %8 = load i32, ptr %7, align 8, !tbaa !56
  %9 = add i32 %8, 1
  store i32 %9, ptr %7, align 8, !tbaa !56
  %10 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %5) #18
  %11 = getelementptr inbounds i8, ptr %0, i64 12
  %12 = load i32, ptr %11, align 4, !tbaa !59
  %13 = call i64 @"\01_write"(i32 noundef %12, ptr noundef nonnull %2, i64 noundef 1) #18
  %14 = icmp slt i64 %13, 1
  br i1 %14, label %15, label %20

15:                                               ; preds = %4
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef nonnull %0, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.usbi_fd_notification, ptr noundef nonnull @.str.3)
  %16 = call i32 @pthread_mutex_lock(ptr noundef nonnull %5) #18
  %17 = load i32, ptr %7, align 8, !tbaa !56
  %18 = add i32 %17, -1
  store i32 %18, ptr %7, align 8, !tbaa !56
  %19 = call i32 @pthread_mutex_unlock(ptr noundef nonnull %5) #18
  br label %31

20:                                               ; preds = %4
  %21 = getelementptr inbounds i8, ptr %0, i64 8
  call void @libusb_lock_events(ptr noundef nonnull %0) #18
  %22 = load i32, ptr %21, align 8, !tbaa !59
  %23 = call i64 @"\01_read"(i32 noundef %22, ptr noundef nonnull %2, i64 noundef 1) #18
  %24 = icmp slt i64 %23, 1
  br i1 %24, label %25, label %26

25:                                               ; preds = %20
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef nonnull %0, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.usbi_fd_notification, ptr noundef nonnull @.str.4)
  br label %26

26:                                               ; preds = %25, %20
  %27 = call i32 @pthread_mutex_lock(ptr noundef nonnull %5) #18
  %28 = load i32, ptr %7, align 8, !tbaa !56
  %29 = add i32 %28, -1
  store i32 %29, ptr %7, align 8, !tbaa !56
  %30 = call i32 @pthread_mutex_unlock(ptr noundef nonnull %5) #18
  call void @libusb_unlock_events(ptr noundef nonnull %0) #18
  br label %31

31:                                               ; preds = %1, %26, %15
  call void @llvm.lifetime.end.p0(i64 1, ptr nonnull %2) #18
  ret void
}

declare i64 @"\01_write"(i32 noundef, ptr noundef, i64 noundef) local_unnamed_addr #4

declare void @libusb_lock_events(ptr noundef) local_unnamed_addr #4

declare i64 @"\01_read"(i32 noundef, ptr noundef, i64 noundef) local_unnamed_addr #4

declare void @libusb_unlock_events(ptr noundef) local_unnamed_addr #4

; Function Attrs: nounwind uwtable
define range(i32 -2147483648, 1) i32 @libusb_open(ptr noundef %0, ptr nocapture noundef writeonly %1) local_unnamed_addr #0 {
  %3 = getelementptr inbounds i8, ptr %0, i64 72
  %4 = load ptr, ptr %3, align 8, !tbaa !21
  %5 = load i64, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 208), align 8, !tbaa !60
  %6 = add i64 %5, 96
  %7 = tail call ptr @malloc(i64 noundef %6) #20
  %8 = icmp eq ptr %7, null
  br i1 %8, label %37, label %9

9:                                                ; preds = %2
  %10 = tail call i32 @pthread_mutex_init(ptr noundef nonnull %7, ptr noundef null) #18
  %11 = icmp eq i32 %10, 0
  br i1 %11, label %13, label %12

12:                                               ; preds = %9
  tail call void @free(ptr noundef %7)
  br label %37

13:                                               ; preds = %9
  %14 = tail call i32 @pthread_mutex_lock(ptr noundef %0) #18
  %15 = getelementptr inbounds i8, ptr %0, i64 64
  %16 = load i32, ptr %15, align 8, !tbaa !12
  %17 = add nsw i32 %16, 1
  store i32 %17, ptr %15, align 8, !tbaa !12
  %18 = tail call i32 @pthread_mutex_unlock(ptr noundef %0) #18
  %19 = getelementptr inbounds i8, ptr %7, i64 88
  store ptr %0, ptr %19, align 8, !tbaa !61
  %20 = getelementptr inbounds i8, ptr %7, i64 64
  store i64 0, ptr %20, align 8, !tbaa !63
  %21 = getelementptr inbounds i8, ptr %7, i64 96
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %21, i8 noundef 0, i64 noundef %5, i1 noundef false) #18
  %22 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 32), align 8, !tbaa !64
  %23 = tail call i32 %22(ptr noundef nonnull %7) #18
  %24 = icmp slt i32 %23, 0
  br i1 %24, label %25, label %27

25:                                               ; preds = %13
  tail call void @libusb_unref_device(ptr noundef %0)
  %26 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %7) #18
  tail call void @free(ptr noundef %7)
  br label %37

27:                                               ; preds = %13
  %28 = getelementptr inbounds i8, ptr %4, i64 112
  %29 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %28) #18
  %30 = getelementptr inbounds i8, ptr %7, i64 72
  %31 = getelementptr inbounds i8, ptr %4, i64 96
  %32 = getelementptr inbounds i8, ptr %4, i64 104
  %33 = load ptr, ptr %32, align 8, !tbaa !24
  %34 = getelementptr inbounds i8, ptr %7, i64 80
  store ptr %33, ptr %34, align 8, !tbaa !24
  store ptr %31, ptr %30, align 8, !tbaa !25
  %35 = load ptr, ptr %32, align 8, !tbaa !24
  store ptr %30, ptr %35, align 8, !tbaa !25
  store ptr %30, ptr %32, align 8, !tbaa !24
  %36 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %28) #18
  store ptr %7, ptr %1, align 8, !tbaa !18
  tail call void @usbi_fd_notification(ptr noundef %4)
  br label %37

37:                                               ; preds = %2, %27, %25, %12
  %38 = phi i32 [ -99, %12 ], [ %23, %25 ], [ 0, %27 ], [ -11, %2 ]
  ret i32 %38
}

; Function Attrs: nounwind uwtable
define ptr @libusb_open_device_with_vid_pid(ptr noundef %0, i16 noundef zeroext %1, i16 noundef zeroext %2) local_unnamed_addr #0 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca %struct.libusb_device_descriptor, align 2
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %4) #18
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %5) #18
  store ptr null, ptr %5, align 8, !tbaa !18
  %7 = call i64 @libusb_get_device_list(ptr noundef %0, ptr noundef nonnull %4)
  %8 = icmp slt i64 %7, 0
  br i1 %8, label %57, label %9

9:                                                ; preds = %3
  %10 = load ptr, ptr %4, align 8, !tbaa !18
  %11 = getelementptr inbounds i8, ptr %6, i64 8
  %12 = getelementptr inbounds i8, ptr %6, i64 10
  br label %13

13:                                               ; preds = %9, %31
  %14 = phi ptr [ %32, %31 ], [ null, %9 ]
  %15 = phi i64 [ %16, %31 ], [ 0, %9 ]
  %16 = add i64 %15, 1
  %17 = getelementptr inbounds ptr, ptr %10, i64 %15
  %18 = load ptr, ptr %17, align 8, !tbaa !18
  %19 = icmp eq ptr %18, null
  br i1 %19, label %34, label %20

20:                                               ; preds = %13
  call void @llvm.lifetime.start.p0(i64 18, ptr nonnull %6) #18
  %21 = call i32 @libusb_get_device_descriptor(ptr noundef nonnull %18, ptr noundef nonnull %6) #18
  %22 = icmp slt i32 %21, 0
  br i1 %22, label %31, label %23

23:                                               ; preds = %20
  %24 = load i16, ptr %11, align 2, !tbaa !65
  %25 = icmp eq i16 %24, %1
  %26 = load i16, ptr %12, align 2
  %27 = icmp eq i16 %26, %2
  %28 = select i1 %25, i1 %27, i1 false
  %29 = select i1 %28, ptr %18, ptr %14
  %30 = select i1 %28, i32 3, i32 0
  br label %31

31:                                               ; preds = %23, %20
  %32 = phi ptr [ %14, %20 ], [ %29, %23 ]
  %33 = phi i32 [ 4, %20 ], [ %30, %23 ]
  call void @llvm.lifetime.end.p0(i64 18, ptr nonnull %6) #18
  switch i32 %33, label %57 [
    i32 0, label %13
    i32 3, label %34
    i32 4, label %41
  ], !llvm.loop !67

34:                                               ; preds = %31, %13
  %35 = phi ptr [ %32, %31 ], [ %14, %13 ]
  %36 = icmp eq ptr %35, null
  br i1 %36, label %41, label %37

37:                                               ; preds = %34
  %38 = call i32 @libusb_open(ptr noundef nonnull %35, ptr noundef nonnull %5)
  %39 = icmp slt i32 %38, 0
  br i1 %39, label %40, label %41

40:                                               ; preds = %37
  store ptr null, ptr %5, align 8, !tbaa !18
  br label %41

41:                                               ; preds = %31, %34, %40, %37
  %42 = load ptr, ptr %4, align 8, !tbaa !18
  %43 = icmp eq ptr %42, null
  br i1 %43, label %55, label %44

44:                                               ; preds = %41
  %45 = load ptr, ptr %42, align 8, !tbaa !18
  %46 = icmp eq ptr %45, null
  br i1 %46, label %54, label %47

47:                                               ; preds = %44, %47
  %48 = phi i64 [ %50, %47 ], [ 0, %44 ]
  %49 = phi ptr [ %52, %47 ], [ %45, %44 ]
  %50 = add nuw nsw i64 %48, 1
  call void @libusb_unref_device(ptr noundef nonnull %49)
  %51 = getelementptr inbounds ptr, ptr %42, i64 %50
  %52 = load ptr, ptr %51, align 8, !tbaa !18
  %53 = icmp eq ptr %52, null
  br i1 %53, label %54, label %47, !llvm.loop !35

54:                                               ; preds = %47, %44
  call void @free(ptr noundef %42)
  br label %55

55:                                               ; preds = %41, %54
  %56 = load ptr, ptr %5, align 8, !tbaa !18
  br label %57

57:                                               ; preds = %31, %3, %55
  %58 = phi ptr [ %56, %55 ], [ null, %3 ], [ undef, %31 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %5) #18
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %4) #18
  ret ptr %58
}

declare i32 @libusb_get_device_descriptor(ptr noundef, ptr noundef) local_unnamed_addr #4

; Function Attrs: nounwind uwtable
define void @libusb_close(ptr noundef %0) local_unnamed_addr #0 {
  %2 = alloca i8, align 1
  call void @llvm.lifetime.start.p0(i64 1, ptr nonnull %2) #18
  store i8 1, ptr %2, align 1, !tbaa !27
  %3 = icmp eq ptr %0, null
  br i1 %3, label %35, label %4

4:                                                ; preds = %1
  %5 = getelementptr inbounds i8, ptr %0, i64 88
  %6 = load ptr, ptr %5, align 8, !tbaa !61
  %7 = getelementptr inbounds i8, ptr %6, i64 72
  %8 = load ptr, ptr %7, align 8, !tbaa !21
  %9 = getelementptr inbounds i8, ptr %8, i64 344
  %10 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %9) #18
  %11 = getelementptr inbounds i8, ptr %8, i64 336
  %12 = load i32, ptr %11, align 8, !tbaa !56
  %13 = add i32 %12, 1
  store i32 %13, ptr %11, align 8, !tbaa !56
  %14 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %9) #18
  %15 = getelementptr inbounds i8, ptr %8, i64 12
  %16 = load i32, ptr %15, align 4, !tbaa !59
  %17 = call i64 @"\01_write"(i32 noundef %16, ptr noundef nonnull %2, i64 noundef 1) #18
  %18 = icmp slt i64 %17, 1
  br i1 %18, label %19, label %24

19:                                               ; preds = %4
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %8, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_close, ptr noundef nonnull @.str.5)
  call fastcc void @do_close(ptr noundef %8, ptr noundef nonnull %0)
  %20 = call i32 @pthread_mutex_lock(ptr noundef nonnull %9) #18
  %21 = load i32, ptr %11, align 8, !tbaa !56
  %22 = add i32 %21, -1
  store i32 %22, ptr %11, align 8, !tbaa !56
  %23 = call i32 @pthread_mutex_unlock(ptr noundef nonnull %9) #18
  br label %35

24:                                               ; preds = %4
  %25 = getelementptr inbounds i8, ptr %8, i64 8
  call void @libusb_lock_events(ptr noundef %8) #18
  %26 = load i32, ptr %25, align 8, !tbaa !59
  %27 = call i64 @"\01_read"(i32 noundef %26, ptr noundef nonnull %2, i64 noundef 1) #18
  %28 = icmp slt i64 %27, 1
  br i1 %28, label %29, label %30

29:                                               ; preds = %24
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %8, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_close, ptr noundef nonnull @.str.6)
  br label %30

30:                                               ; preds = %29, %24
  call fastcc void @do_close(ptr noundef %8, ptr noundef nonnull %0)
  %31 = call i32 @pthread_mutex_lock(ptr noundef nonnull %9) #18
  %32 = load i32, ptr %11, align 8, !tbaa !56
  %33 = add i32 %32, -1
  store i32 %33, ptr %11, align 8, !tbaa !56
  %34 = call i32 @pthread_mutex_unlock(ptr noundef nonnull %9) #18
  call void @libusb_unlock_events(ptr noundef %8) #18
  br label %35

35:                                               ; preds = %1, %30, %19
  call void @llvm.lifetime.end.p0(i64 1, ptr nonnull %2) #18
  ret void
}

; Function Attrs: nounwind uwtable
define internal fastcc void @do_close(ptr noundef %0, ptr noundef %1) unnamed_addr #0 {
  tail call void @libusb_lock_events(ptr noundef %0) #18
  %3 = getelementptr inbounds i8, ptr %0, i64 192
  %4 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %3) #18
  %5 = getelementptr inbounds i8, ptr %0, i64 176
  %6 = getelementptr inbounds i8, ptr %0, i64 184
  %7 = load ptr, ptr %6, align 8, !tbaa !68
  %8 = ptrtoint ptr %7 to i64
  %9 = add i64 %8, -8
  %10 = inttoptr i64 %9 to ptr
  %11 = getelementptr inbounds i8, ptr %10, i64 8
  %12 = icmp eq ptr %11, %5
  br i1 %12, label %46, label %13

13:                                               ; preds = %2, %40
  %14 = phi ptr [ %44, %40 ], [ %11, %2 ]
  %15 = phi ptr [ %43, %40 ], [ %10, %2 ]
  %16 = getelementptr inbounds i8, ptr %15, i64 16
  %17 = load ptr, ptr %16, align 8, !tbaa !69
  %18 = getelementptr inbounds i8, ptr %15, i64 112
  %19 = load ptr, ptr %18, align 8, !tbaa !18
  %20 = icmp eq ptr %19, %1
  br i1 %20, label %21, label %40

21:                                               ; preds = %13
  %22 = getelementptr inbounds i8, ptr %15, i64 44
  %23 = load i8, ptr %22, align 4, !tbaa !72
  %24 = and i8 %23, 8
  %25 = icmp eq i8 %24, 0
  br i1 %25, label %26, label %32

26:                                               ; preds = %21
  tail call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.do_close, ptr noundef nonnull @.str.32)
  %27 = load i8, ptr %22, align 4, !tbaa !72
  %28 = and i8 %27, 4
  %29 = icmp eq i8 %28, 0
  br i1 %29, label %31, label %30

30:                                               ; preds = %26
  tail call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.do_close, ptr noundef nonnull @.str.33)
  br label %32

31:                                               ; preds = %26
  tail call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.do_close, ptr noundef nonnull @.str.34)
  br label %32

32:                                               ; preds = %30, %31, %21
  %33 = getelementptr inbounds i8, ptr %15, i64 48
  %34 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %33) #18
  %35 = load ptr, ptr %14, align 8, !tbaa !25
  %36 = load ptr, ptr %16, align 8, !tbaa !24
  store ptr %35, ptr %36, align 8, !tbaa !25
  %37 = load ptr, ptr %14, align 8, !tbaa !25
  %38 = getelementptr inbounds i8, ptr %37, i64 8
  store ptr %36, ptr %38, align 8, !tbaa !24
  store ptr null, ptr %18, align 8, !tbaa !18
  %39 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %33) #18
  br label %40

40:                                               ; preds = %13, %32
  %41 = ptrtoint ptr %17 to i64
  %42 = add i64 %41, -8
  %43 = inttoptr i64 %42 to ptr
  %44 = getelementptr inbounds i8, ptr %43, i64 8
  %45 = icmp eq ptr %44, %5
  br i1 %45, label %46, label %13, !llvm.loop !73

46:                                               ; preds = %40, %2
  %47 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %3) #18
  tail call void @libusb_unlock_events(ptr noundef %0) #18
  %48 = getelementptr inbounds i8, ptr %0, i64 112
  %49 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %48) #18
  %50 = getelementptr inbounds i8, ptr %1, i64 72
  %51 = load ptr, ptr %50, align 8, !tbaa !25
  %52 = getelementptr inbounds i8, ptr %1, i64 80
  %53 = load ptr, ptr %52, align 8, !tbaa !24
  store ptr %51, ptr %53, align 8, !tbaa !25
  %54 = load ptr, ptr %50, align 8, !tbaa !25
  %55 = getelementptr inbounds i8, ptr %54, i64 8
  store ptr %53, ptr %55, align 8, !tbaa !24
  %56 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %48) #18
  %57 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 40), align 8, !tbaa !74
  tail call void %57(ptr noundef %1) #18
  %58 = getelementptr inbounds i8, ptr %1, i64 88
  %59 = load ptr, ptr %58, align 8, !tbaa !61
  tail call void @libusb_unref_device(ptr noundef %59)
  %60 = tail call i32 @pthread_mutex_destroy(ptr noundef %1) #18
  tail call void @free(ptr noundef %1)
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define ptr @libusb_get_device(ptr nocapture noundef readonly %0) local_unnamed_addr #8 {
  %2 = getelementptr inbounds i8, ptr %0, i64 88
  %3 = load ptr, ptr %2, align 8, !tbaa !61
  ret ptr %3
}

; Function Attrs: nounwind uwtable
define i32 @libusb_get_configuration(ptr noundef %0, ptr noundef %1) local_unnamed_addr #0 {
  %3 = alloca i8, align 1
  %4 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 72), align 8, !tbaa !75
  %5 = icmp eq ptr %4, null
  br i1 %5, label %8, label %6

6:                                                ; preds = %2
  %7 = tail call i32 %4(ptr noundef %0, ptr noundef %1) #18
  br label %8

8:                                                ; preds = %6, %2
  %9 = phi i32 [ %7, %6 ], [ -12, %2 ]
  %10 = icmp eq i32 %9, -12
  br i1 %10, label %11, label %23

11:                                               ; preds = %8
  call void @llvm.lifetime.start.p0(i64 1, ptr nonnull %3) #18
  store i8 0, ptr %3, align 1, !tbaa !27
  %12 = call i32 @libusb_control_transfer(ptr noundef %0, i8 noundef zeroext -128, i8 noundef zeroext 8, i16 noundef zeroext 0, i16 noundef zeroext 0, ptr noundef nonnull %3, i16 noundef zeroext 1, i32 noundef 1000) #18
  switch i32 %12, label %21 [
    i32 0, label %13
    i32 1, label %18
  ]

13:                                               ; preds = %11
  %14 = getelementptr inbounds i8, ptr %0, i64 88
  %15 = load ptr, ptr %14, align 8, !tbaa !61
  %16 = getelementptr inbounds i8, ptr %15, i64 72
  %17 = load ptr, ptr %16, align 8, !tbaa !21
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %17, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_configuration, ptr noundef nonnull @.str.7)
  br label %21

18:                                               ; preds = %11
  %19 = load i8, ptr %3, align 1, !tbaa !27
  %20 = zext i8 %19 to i32
  store i32 %20, ptr %1, align 4, !tbaa !59
  br label %21

21:                                               ; preds = %11, %18, %13
  %22 = phi i32 [ -1, %13 ], [ 0, %18 ], [ %12, %11 ]
  call void @llvm.lifetime.end.p0(i64 1, ptr nonnull %3) #18
  br label %23

23:                                               ; preds = %21, %8
  %24 = phi i32 [ %22, %21 ], [ %9, %8 ]
  ret i32 %24
}

declare i32 @libusb_control_transfer(ptr noundef, i8 noundef zeroext, i8 noundef zeroext, i16 noundef zeroext, i16 noundef zeroext, ptr noundef, i16 noundef zeroext, i32 noundef) local_unnamed_addr #4

; Function Attrs: nounwind uwtable
define i32 @libusb_set_configuration(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 80), align 8, !tbaa !76
  %4 = tail call i32 %3(ptr noundef %0, i32 noundef %1) #18
  ret i32 %4
}

; Function Attrs: nounwind uwtable
define i32 @libusb_claim_interface(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = icmp sgt i32 %1, 31
  br i1 %3, label %22, label %4

4:                                                ; preds = %2
  %5 = tail call i32 @pthread_mutex_lock(ptr noundef %0) #18
  %6 = getelementptr inbounds i8, ptr %0, i64 64
  %7 = load i64, ptr %6, align 8, !tbaa !63
  %8 = shl nuw i32 1, %1
  %9 = sext i32 %8 to i64
  %10 = and i64 %7, %9
  %11 = icmp eq i64 %10, 0
  br i1 %11, label %12, label %19

12:                                               ; preds = %4
  %13 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 88), align 8, !tbaa !77
  %14 = tail call i32 %13(ptr noundef %0, i32 noundef %1) #18
  %15 = icmp eq i32 %14, 0
  br i1 %15, label %16, label %19

16:                                               ; preds = %12
  %17 = load i64, ptr %6, align 8, !tbaa !63
  %18 = or i64 %17, %9
  store i64 %18, ptr %6, align 8, !tbaa !63
  br label %19

19:                                               ; preds = %12, %16, %4
  %20 = phi i32 [ 0, %4 ], [ 0, %16 ], [ %14, %12 ]
  %21 = tail call i32 @pthread_mutex_unlock(ptr noundef %0) #18
  br label %22

22:                                               ; preds = %2, %19
  %23 = phi i32 [ %20, %19 ], [ -2, %2 ]
  ret i32 %23
}

; Function Attrs: nounwind uwtable
define i32 @libusb_release_interface(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = icmp sgt i32 %1, 31
  br i1 %3, label %24, label %4

4:                                                ; preds = %2
  %5 = tail call i32 @pthread_mutex_lock(ptr noundef %0) #18
  %6 = getelementptr inbounds i8, ptr %0, i64 64
  %7 = load i64, ptr %6, align 8, !tbaa !63
  %8 = shl nuw i32 1, %1
  %9 = sext i32 %8 to i64
  %10 = and i64 %7, %9
  %11 = icmp eq i64 %10, 0
  br i1 %11, label %21, label %12

12:                                               ; preds = %4
  %13 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 96), align 8, !tbaa !78
  %14 = tail call i32 %13(ptr noundef %0, i32 noundef %1) #18
  %15 = icmp eq i32 %14, 0
  br i1 %15, label %16, label %21

16:                                               ; preds = %12
  %17 = xor i32 %8, -1
  %18 = sext i32 %17 to i64
  %19 = load i64, ptr %6, align 8, !tbaa !63
  %20 = and i64 %19, %18
  store i64 %20, ptr %6, align 8, !tbaa !63
  br label %21

21:                                               ; preds = %4, %12, %16
  %22 = phi i32 [ 0, %16 ], [ %14, %12 ], [ -5, %4 ]
  %23 = tail call i32 @pthread_mutex_unlock(ptr noundef %0) #18
  br label %24

24:                                               ; preds = %2, %21
  %25 = phi i32 [ %22, %21 ], [ -2, %2 ]
  ret i32 %25
}

; Function Attrs: nounwind uwtable
define i32 @libusb_set_interface_alt_setting(ptr noundef %0, i32 noundef %1, i32 noundef %2) local_unnamed_addr #0 {
  %4 = icmp sgt i32 %1, 31
  br i1 %4, label %17, label %5

5:                                                ; preds = %3
  %6 = tail call i32 @pthread_mutex_lock(ptr noundef %0) #18
  %7 = getelementptr inbounds i8, ptr %0, i64 64
  %8 = load i64, ptr %7, align 8, !tbaa !63
  %9 = shl nuw i32 1, %1
  %10 = sext i32 %9 to i64
  %11 = and i64 %8, %10
  %12 = icmp eq i64 %11, 0
  %13 = tail call i32 @pthread_mutex_unlock(ptr noundef %0) #18
  br i1 %12, label %17, label %14

14:                                               ; preds = %5
  %15 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 104), align 8, !tbaa !79
  %16 = tail call i32 %15(ptr noundef %0, i32 noundef %1, i32 noundef %2) #18
  br label %17

17:                                               ; preds = %5, %3, %14
  %18 = phi i32 [ %16, %14 ], [ -2, %3 ], [ -5, %5 ]
  ret i32 %18
}

; Function Attrs: nounwind uwtable
define i32 @libusb_clear_halt(ptr noundef %0, i8 noundef zeroext %1) local_unnamed_addr #0 {
  %3 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 112), align 8, !tbaa !80
  %4 = tail call i32 %3(ptr noundef %0, i8 noundef zeroext %1) #18
  ret i32 %4
}

; Function Attrs: nounwind uwtable
define i32 @libusb_reset_device(ptr noundef %0) local_unnamed_addr #0 {
  %2 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 120), align 8, !tbaa !81
  %3 = tail call i32 %2(ptr noundef %0) #18
  ret i32 %3
}

; Function Attrs: nounwind uwtable
define i32 @libusb_kernel_driver_active(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 128), align 8, !tbaa !82
  %4 = icmp eq ptr %3, null
  br i1 %4, label %7, label %5

5:                                                ; preds = %2
  %6 = tail call i32 %3(ptr noundef %0, i32 noundef %1) #18
  br label %7

7:                                                ; preds = %2, %5
  %8 = phi i32 [ %6, %5 ], [ -12, %2 ]
  ret i32 %8
}

; Function Attrs: nounwind uwtable
define i32 @libusb_detach_kernel_driver(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 136), align 8, !tbaa !83
  %4 = icmp eq ptr %3, null
  br i1 %4, label %7, label %5

5:                                                ; preds = %2
  %6 = tail call i32 %3(ptr noundef %0, i32 noundef %1) #18
  br label %7

7:                                                ; preds = %2, %5
  %8 = phi i32 [ %6, %5 ], [ -12, %2 ]
  ret i32 %8
}

; Function Attrs: nounwind uwtable
define i32 @libusb_attach_kernel_driver(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 144), align 8, !tbaa !84
  %4 = icmp eq ptr %3, null
  br i1 %4, label %7, label %5

5:                                                ; preds = %2
  %6 = tail call i32 %3(ptr noundef %0, i32 noundef %1) #18
  br label %7

7:                                                ; preds = %2, %5
  %8 = phi i32 [ %6, %5 ], [ -12, %2 ]
  ret i32 %8
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(readwrite, inaccessiblemem: none) uwtable
define void @libusb_set_debug(ptr noundef %0, i32 noundef %1) local_unnamed_addr #9 {
  %3 = icmp eq ptr %0, null
  %4 = load ptr, ptr @usbi_default_context, align 8
  %5 = select i1 %3, ptr %4, ptr %0
  %6 = getelementptr inbounds i8, ptr %5, i64 4
  %7 = load i32, ptr %6, align 4, !tbaa !85
  %8 = icmp eq i32 %7, 0
  br i1 %8, label %9, label %10

9:                                                ; preds = %2
  store i32 %1, ptr %5, align 8, !tbaa !86
  br label %10

10:                                               ; preds = %9, %2
  ret void
}

; Function Attrs: nounwind uwtable
define i32 @libusb_init(ptr noundef writeonly %0) local_unnamed_addr #0 {
  %2 = tail call ptr @getenv(ptr noundef nonnull @.str.8)
  %3 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull @default_context_lock) #18
  %4 = icmp eq ptr %0, null
  %5 = load ptr, ptr @usbi_default_context, align 8
  %6 = icmp ne ptr %5, null
  %7 = select i1 %4, i1 %6, i1 false
  br i1 %7, label %8, label %11

8:                                                ; preds = %1
  %9 = load i32, ptr @default_context_refcnt, align 4, !tbaa !59
  %10 = add nsw i32 %9, 1
  store i32 %10, ptr @default_context_refcnt, align 4, !tbaa !59
  br label %55

11:                                               ; preds = %1
  %12 = tail call dereferenceable_or_null(616) ptr @malloc(i64 noundef 616) #20
  %13 = icmp eq ptr %12, null
  br i1 %13, label %55, label %14

14:                                               ; preds = %11
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 dereferenceable(616) %12, i8 noundef 0, i64 noundef 616, i1 noundef false) #18
  %15 = icmp eq ptr %2, null
  br i1 %15, label %21, label %16

16:                                               ; preds = %14
  %17 = tail call i32 @atoi(ptr nocapture noundef nonnull %2)
  store i32 %17, ptr %12, align 8, !tbaa !86
  %18 = icmp eq i32 %17, 0
  br i1 %18, label %21, label %19

19:                                               ; preds = %16
  %20 = getelementptr inbounds i8, ptr %12, i64 4
  store i32 1, ptr %20, align 4, !tbaa !85
  br label %21

21:                                               ; preds = %14, %19, %16
  %22 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 8), align 8, !tbaa !87
  %23 = icmp eq ptr %22, null
  br i1 %23, label %27, label %24

24:                                               ; preds = %21
  %25 = tail call i32 %22(ptr noundef nonnull %12) #18
  %26 = icmp eq i32 %25, 0
  br i1 %26, label %27, label %53

27:                                               ; preds = %24, %21
  %28 = getelementptr inbounds i8, ptr %12, i64 32
  %29 = tail call i32 @pthread_mutex_init(ptr noundef nonnull %28, ptr noundef null) #18
  %30 = getelementptr inbounds i8, ptr %12, i64 112
  %31 = tail call i32 @pthread_mutex_init(ptr noundef nonnull %30, ptr noundef null) #18
  %32 = getelementptr inbounds i8, ptr %12, i64 16
  %33 = getelementptr inbounds i8, ptr %12, i64 24
  store ptr %32, ptr %33, align 8, !tbaa !24
  store ptr %32, ptr %32, align 8, !tbaa !25
  %34 = getelementptr inbounds i8, ptr %12, i64 96
  %35 = getelementptr inbounds i8, ptr %12, i64 104
  store ptr %34, ptr %35, align 8, !tbaa !24
  store ptr %34, ptr %34, align 8, !tbaa !25
  %36 = tail call i32 @usbi_io_init(ptr noundef nonnull %12) #18
  %37 = icmp slt i32 %36, 0
  br i1 %37, label %38, label %42

38:                                               ; preds = %27
  %39 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 16), align 8, !tbaa !88
  %40 = icmp eq ptr %39, null
  br i1 %40, label %50, label %41

41:                                               ; preds = %38
  tail call void %39() #18
  br label %50

42:                                               ; preds = %27
  br i1 %4, label %44, label %43

43:                                               ; preds = %42
  store ptr %12, ptr %0, align 8, !tbaa !18
  br label %55

44:                                               ; preds = %42
  %45 = load ptr, ptr @usbi_default_context, align 8, !tbaa !18
  %46 = icmp eq ptr %45, null
  br i1 %46, label %47, label %55

47:                                               ; preds = %44
  store ptr %12, ptr @usbi_default_context, align 8, !tbaa !18
  %48 = load i32, ptr @default_context_refcnt, align 4, !tbaa !59
  %49 = add nsw i32 %48, 1
  store i32 %49, ptr @default_context_refcnt, align 4, !tbaa !59
  br label %55

50:                                               ; preds = %38, %41
  %51 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %30) #18
  %52 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %28) #18
  br label %53

53:                                               ; preds = %24, %50
  %54 = phi i32 [ %25, %24 ], [ %36, %50 ]
  tail call void @free(ptr noundef %12)
  br label %55

55:                                               ; preds = %53, %11, %43, %47, %44, %8
  %56 = phi i32 [ 0, %8 ], [ 0, %44 ], [ 0, %47 ], [ 0, %43 ], [ %54, %53 ], [ -11, %11 ]
  %57 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull @default_context_lock) #18
  ret i32 %56
}

; Function Attrs: nofree nounwind memory(read)
declare noundef ptr @getenv(ptr nocapture noundef) local_unnamed_addr #10

; Function Attrs: mustprogress nofree nounwind willreturn memory(read)
declare i32 @atoi(ptr nocapture noundef) local_unnamed_addr #11

declare i32 @usbi_io_init(ptr noundef) local_unnamed_addr #4

; Function Attrs: nounwind uwtable
define void @libusb_exit(ptr noundef %0) local_unnamed_addr #0 {
  %2 = icmp eq ptr %0, null
  %3 = load ptr, ptr @usbi_default_context, align 8
  %4 = select i1 %2, ptr %3, ptr %0
  %5 = icmp eq ptr %4, %3
  br i1 %5, label %6, label %15

6:                                                ; preds = %1
  %7 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull @default_context_lock) #18
  %8 = load i32, ptr @default_context_refcnt, align 4, !tbaa !59
  %9 = add nsw i32 %8, -1
  store i32 %9, ptr @default_context_refcnt, align 4, !tbaa !59
  %10 = icmp sgt i32 %8, 1
  br i1 %10, label %11, label %13

11:                                               ; preds = %6
  %12 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull @default_context_lock) #18
  br label %30

13:                                               ; preds = %6
  store ptr null, ptr @usbi_default_context, align 8, !tbaa !18
  %14 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull @default_context_lock) #18
  br label %15

15:                                               ; preds = %13, %1
  %16 = getelementptr inbounds i8, ptr %4, i64 96
  %17 = getelementptr inbounds i8, ptr %4, i64 104
  %18 = load ptr, ptr %17, align 8, !tbaa !89
  %19 = icmp eq ptr %18, %16
  br i1 %19, label %21, label %20

20:                                               ; preds = %15
  tail call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %4, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_exit, ptr noundef nonnull @.str.9)
  br label %21

21:                                               ; preds = %20, %15
  tail call void @usbi_io_exit(ptr noundef %4) #18
  %22 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 16), align 8, !tbaa !88
  %23 = icmp eq ptr %22, null
  br i1 %23, label %25, label %24

24:                                               ; preds = %21
  tail call void %22() #18
  br label %25

25:                                               ; preds = %24, %21
  %26 = getelementptr inbounds i8, ptr %4, i64 112
  %27 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %26) #18
  %28 = getelementptr inbounds i8, ptr %4, i64 32
  %29 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %28) #18
  tail call void @free(ptr noundef %4)
  br label %30

30:                                               ; preds = %25, %11
  ret void
}

declare void @usbi_io_exit(ptr noundef) local_unnamed_addr #4

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define range(i32 0, 2) i32 @libusb_has_capability(i32 noundef %0) local_unnamed_addr #12 {
  %2 = icmp eq i32 %0, 0
  %3 = zext i1 %2 to i32
  ret i32 %3
}

; Function Attrs: nofree nounwind uwtable
define hidden void @usbi_log_v(ptr noundef readonly %0, i32 noundef %1, ptr noundef %2, ptr nocapture noundef readonly %3, ptr noundef %4) local_unnamed_addr #6 {
  %6 = alloca %struct.timeval, align 8
  %7 = load ptr, ptr @__stdoutp, align 8, !tbaa !18
  call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %6) #18
  %8 = icmp eq ptr %0, null
  %9 = load ptr, ptr @usbi_default_context, align 8
  %10 = select i1 %8, ptr %9, ptr %0
  %11 = load i32, ptr %10, align 8, !tbaa !86
  %12 = icmp eq i32 %11, 0
  br i1 %12, label %59, label %13

13:                                               ; preds = %5
  %14 = icmp eq i32 %1, 2
  %15 = icmp slt i32 %11, 2
  %16 = and i1 %14, %15
  br i1 %16, label %59, label %17

17:                                               ; preds = %13
  %18 = icmp eq i32 %1, 1
  %19 = icmp slt i32 %11, 3
  %20 = and i1 %18, %19
  br i1 %20, label %59, label %21

21:                                               ; preds = %17
  %22 = call i32 @gettimeofday(ptr noundef nonnull %6, ptr noundef null)
  %23 = load i64, ptr @usbi_log_v.first.0, align 8, !tbaa !90
  %24 = icmp eq i64 %23, 0
  br i1 %24, label %25, label %29

25:                                               ; preds = %21
  %26 = load i64, ptr %6, align 8, !tbaa !90
  store i64 %26, ptr @usbi_log_v.first.0, align 8, !tbaa !90
  %27 = getelementptr inbounds i8, ptr %6, i64 8
  %28 = load i32, ptr %27, align 8, !tbaa !91
  store i32 %28, ptr @usbi_log_v.first.1, align 8, !tbaa !91
  br label %29

29:                                               ; preds = %25, %21
  %30 = getelementptr inbounds i8, ptr %6, i64 8
  %31 = load i32, ptr %30, align 8, !tbaa !91
  %32 = load i32, ptr @usbi_log_v.first.1, align 8, !tbaa !91
  %33 = icmp slt i32 %31, %32
  br i1 %33, label %34, label %38

34:                                               ; preds = %29
  %35 = load i64, ptr %6, align 8, !tbaa !90
  %36 = add nsw i64 %35, -1
  store i64 %36, ptr %6, align 8, !tbaa !90
  %37 = add nsw i32 %31, 1000000
  store i32 %37, ptr %30, align 8, !tbaa !91
  br label %38

38:                                               ; preds = %34, %29
  %39 = load i64, ptr @usbi_log_v.first.0, align 8, !tbaa !90
  %40 = load i64, ptr %6, align 8, !tbaa !90
  %41 = sub nsw i64 %40, %39
  store i64 %41, ptr %6, align 8, !tbaa !90
  %42 = load i32, ptr %30, align 8, !tbaa !91
  %43 = sub nsw i32 %42, %32
  store i32 %43, ptr %30, align 8, !tbaa !91
  switch i32 %1, label %50 [
    i32 1, label %52
    i32 2, label %44
    i32 3, label %46
    i32 0, label %48
  ]

44:                                               ; preds = %38
  %45 = load ptr, ptr @__stderrp, align 8, !tbaa !18
  br label %52

46:                                               ; preds = %38
  %47 = load ptr, ptr @__stderrp, align 8, !tbaa !18
  br label %52

48:                                               ; preds = %38
  %49 = load ptr, ptr @__stderrp, align 8, !tbaa !18
  br label %52

50:                                               ; preds = %38
  %51 = load ptr, ptr @__stderrp, align 8, !tbaa !18
  br label %52

52:                                               ; preds = %38, %50, %48, %46, %44
  %53 = phi ptr [ %51, %50 ], [ %49, %48 ], [ %47, %46 ], [ %45, %44 ], [ %7, %38 ]
  %54 = phi ptr [ @.str.14, %50 ], [ @.str.13, %48 ], [ @.str.12, %46 ], [ @.str.11, %44 ], [ @.str.10, %38 ]
  %55 = trunc i64 %41 to i32
  %56 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %53, ptr noundef nonnull @.str.15, i32 noundef %55, i32 noundef %43, ptr noundef nonnull %54, ptr noundef %2) #18
  %57 = tail call i32 @vfprintf(ptr noundef %53, ptr noundef %3, ptr noundef %4) #18
  %58 = tail call i32 @fputc(i32 10, ptr %53)
  br label %59

59:                                               ; preds = %17, %13, %5, %52
  call void @llvm.lifetime.end.p0(i64 16, ptr nonnull %6) #18
  ret void
}

; Function Attrs: nofree nounwind
declare noundef i32 @gettimeofday(ptr nocapture noundef, ptr nocapture noundef) local_unnamed_addr #13

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr nocapture noundef, ptr nocapture noundef readonly, ...) local_unnamed_addr #13

; Function Attrs: nofree nounwind
declare noundef i32 @vfprintf(ptr nocapture noundef, ptr nocapture noundef readonly, ptr noundef) local_unnamed_addr #13

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #14

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #14

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define noundef nonnull ptr @libusb_error_name(i32 noundef %0) local_unnamed_addr #12 {
  switch i32 %0, label %15 [
    i32 0, label %16
    i32 -1, label %2
    i32 -2, label %3
    i32 -3, label %4
    i32 -4, label %5
    i32 -5, label %6
    i32 -6, label %7
    i32 -7, label %8
    i32 -8, label %9
    i32 -9, label %10
    i32 -10, label %11
    i32 -11, label %12
    i32 -12, label %13
    i32 -99, label %14
  ]

2:                                                ; preds = %1
  br label %16

3:                                                ; preds = %1
  br label %16

4:                                                ; preds = %1
  br label %16

5:                                                ; preds = %1
  br label %16

6:                                                ; preds = %1
  br label %16

7:                                                ; preds = %1
  br label %16

8:                                                ; preds = %1
  br label %16

9:                                                ; preds = %1
  br label %16

10:                                               ; preds = %1
  br label %16

11:                                               ; preds = %1
  br label %16

12:                                               ; preds = %1
  br label %16

13:                                               ; preds = %1
  br label %16

14:                                               ; preds = %1
  br label %16

15:                                               ; preds = %1
  br label %16

16:                                               ; preds = %1, %15, %14, %13, %12, %11, %10, %9, %8, %7, %6, %5, %4, %3, %2
  %17 = phi ptr [ @.str.31, %15 ], [ @.str.30, %14 ], [ @.str.29, %13 ], [ @.str.28, %12 ], [ @.str.27, %11 ], [ @.str.26, %10 ], [ @.str.25, %9 ], [ @.str.24, %8 ], [ @.str.23, %7 ], [ @.str.22, %6 ], [ @.str.21, %5 ], [ @.str.20, %4 ], [ @.str.19, %3 ], [ @.str.18, %2 ], [ @.str.17, %1 ]
  ret ptr %17
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define noundef nonnull ptr @libusb_get_version() local_unnamed_addr #12 {
  ret ptr @libusb_version_internal
}

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg) #15

; Function Attrs: nofree nounwind
declare noundef i32 @fputc(i32 noundef, ptr nocapture noundef) local_unnamed_addr #16

attributes #0 = { nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { mustprogress nounwind willreturn allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #3 = { mustprogress nofree nounwind willreturn allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #4 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #6 = { nofree nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #7 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #8 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #9 = { mustprogress nofree norecurse nosync nounwind willreturn memory(readwrite, inaccessiblemem: none) uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #10 = { nofree nounwind memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #11 = { mustprogress nofree nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #12 = { mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #13 = { nofree nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #14 = { mustprogress nocallback nofree nosync nounwind willreturn }
attributes #15 = { nocallback nofree nounwind willreturn memory(argmem: write) }
attributes #16 = { nofree nounwind }
attributes #17 = { allocsize(1) }
attributes #18 = { nounwind }
attributes #19 = { allocsize(0,1) }
attributes #20 = { allocsize(0) }

!llvm.module.flags = !{!0, !1, !2, !3, !4}
!llvm.ident = !{!5}

!0 = !{i32 2, !"SDK Version", [2 x i32] [i32 15, i32 5]}
!1 = !{i32 1, !"wchar_size", i32 4}
!2 = !{i32 8, !"PIC Level", i32 2}
!3 = !{i32 7, !"uwtable", i32 2}
!4 = !{i32 7, !"frame-pointer", i32 2}
!5 = !{!"Apple clang version 17.0.0 (clang-1700.0.13.5)"}
!6 = !{!7, !8, i64 0}
!7 = !{!"discovered_devs", !8, i64 0, !8, i64 8, !9, i64 16}
!8 = !{!"long", !9, i64 0}
!9 = !{!"omnipotent char", !10, i64 0}
!10 = !{!"Simple C/C++ TBAA"}
!11 = !{!7, !8, i64 8}
!12 = !{!13, !15, i64 64}
!13 = !{!"libusb_device", !14, i64 0, !15, i64 64, !16, i64 72, !9, i64 80, !9, i64 81, !9, i64 82, !15, i64 84, !17, i64 88, !8, i64 104, !9, i64 112}
!14 = !{!"_opaque_pthread_mutex_t", !8, i64 0, !9, i64 8}
!15 = !{!"int", !9, i64 0}
!16 = !{!"any pointer", !9, i64 0}
!17 = !{!"list_head", !16, i64 0, !16, i64 8}
!18 = !{!16, !16, i64 0}
!19 = !{!20, !8, i64 200}
!20 = !{!"usbi_os_backend", !16, i64 0, !16, i64 8, !16, i64 16, !16, i64 24, !16, i64 32, !16, i64 40, !16, i64 48, !16, i64 56, !16, i64 64, !16, i64 72, !16, i64 80, !16, i64 88, !16, i64 96, !16, i64 104, !16, i64 112, !16, i64 120, !16, i64 128, !16, i64 136, !16, i64 144, !16, i64 152, !16, i64 160, !16, i64 168, !16, i64 176, !16, i64 184, !16, i64 192, !8, i64 200, !8, i64 208, !8, i64 216, !8, i64 224}
!21 = !{!13, !16, i64 72}
!22 = !{!13, !8, i64 104}
!23 = !{!13, !15, i64 84}
!24 = !{!17, !16, i64 8}
!25 = !{!17, !16, i64 0}
!26 = !{!20, !16, i64 48}
!27 = !{!9, !9, i64 0}
!28 = !{!13, !9, i64 82}
!29 = distinct !{!29, !30, !31}
!30 = !{!"llvm.loop.mustprogress"}
!31 = !{!"llvm.loop.unroll.disable"}
!32 = !{!20, !16, i64 24}
!33 = distinct !{!33, !30, !31}
!34 = distinct !{!34, !30, !31}
!35 = distinct !{!35, !30, !31}
!36 = !{!20, !16, i64 152}
!37 = !{!13, !9, i64 80}
!38 = !{!13, !9, i64 81}
!39 = !{!40, !9, i64 4}
!40 = !{!"libusb_config_descriptor", !9, i64 0, !9, i64 1, !41, i64 2, !9, i64 4, !9, i64 5, !9, i64 6, !9, i64 7, !9, i64 8, !16, i64 16, !16, i64 24, !15, i64 32}
!41 = !{!"short", !9, i64 0}
!42 = !{!40, !16, i64 16}
!43 = distinct !{!43, !30, !31}
!44 = !{!45, !15, i64 8}
!45 = !{!"libusb_interface", !16, i64 0, !15, i64 8}
!46 = !{!45, !16, i64 0}
!47 = distinct !{!47, !30, !31}
!48 = !{!49, !9, i64 4}
!49 = !{!"libusb_interface_descriptor", !9, i64 0, !9, i64 1, !9, i64 2, !9, i64 3, !9, i64 4, !9, i64 5, !9, i64 6, !9, i64 7, !9, i64 8, !16, i64 16, !16, i64 24, !15, i64 32}
!50 = !{!49, !16, i64 16}
!51 = !{!52, !9, i64 2}
!52 = !{!"libusb_endpoint_descriptor", !9, i64 0, !9, i64 1, !9, i64 2, !9, i64 3, !41, i64 4, !9, i64 6, !9, i64 7, !9, i64 8, !16, i64 16, !15, i64 24}
!53 = distinct !{!53, !30, !31}
!54 = !{!52, !41, i64 4}
!55 = !{!52, !9, i64 3}
!56 = !{!57, !15, i64 336}
!57 = !{!"libusb_context", !15, i64 0, !15, i64 4, !9, i64 8, !17, i64 16, !14, i64 32, !17, i64 96, !14, i64 112, !17, i64 176, !14, i64 192, !17, i64 256, !14, i64 272, !15, i64 336, !14, i64 344, !16, i64 408, !16, i64 416, !16, i64 424, !14, i64 432, !15, i64 496, !14, i64 504, !58, i64 568}
!58 = !{!"_opaque_pthread_cond_t", !8, i64 0, !9, i64 8}
!59 = !{!15, !15, i64 0}
!60 = !{!20, !8, i64 208}
!61 = !{!62, !16, i64 88}
!62 = !{!"libusb_device_handle", !14, i64 0, !8, i64 64, !17, i64 72, !16, i64 88, !9, i64 96}
!63 = !{!62, !8, i64 64}
!64 = !{!20, !16, i64 32}
!65 = !{!66, !41, i64 8}
!66 = !{!"libusb_device_descriptor", !9, i64 0, !9, i64 1, !41, i64 2, !9, i64 4, !9, i64 5, !9, i64 6, !9, i64 7, !41, i64 8, !41, i64 10, !41, i64 12, !9, i64 14, !9, i64 15, !9, i64 16, !9, i64 17}
!67 = distinct !{!67, !30, !31}
!68 = !{!57, !16, i64 184}
!69 = !{!70, !16, i64 16}
!70 = !{!"usbi_transfer", !15, i64 0, !17, i64 8, !71, i64 24, !15, i64 40, !9, i64 44, !14, i64 48}
!71 = !{!"timeval", !8, i64 0, !15, i64 8}
!72 = !{!70, !9, i64 44}
!73 = distinct !{!73, !30, !31}
!74 = !{!20, !16, i64 40}
!75 = !{!20, !16, i64 72}
!76 = !{!20, !16, i64 80}
!77 = !{!20, !16, i64 88}
!78 = !{!20, !16, i64 96}
!79 = !{!20, !16, i64 104}
!80 = !{!20, !16, i64 112}
!81 = !{!20, !16, i64 120}
!82 = !{!20, !16, i64 128}
!83 = !{!20, !16, i64 136}
!84 = !{!20, !16, i64 144}
!85 = !{!57, !15, i64 4}
!86 = !{!57, !15, i64 0}
!87 = !{!20, !16, i64 8}
!88 = !{!20, !16, i64 16}
!89 = !{!57, !16, i64 104}
!90 = !{!71, !8, i64 0}
!91 = !{!71, !15, i64 8}
