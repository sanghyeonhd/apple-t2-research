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
  store ptr %1, ptr %23, align 8, !tbaa !20
  %24 = load i64, ptr %16, align 8, !tbaa !6
  %25 = add i64 %24, 1
  store i64 %25, ptr %16, align 8, !tbaa !6
  br label %26

26:                                               ; preds = %15, %7
  %27 = phi ptr [ null, %7 ], [ %16, %15 ]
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
  %3 = load i64, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 200), align 8, !tbaa !22
  %4 = add i64 %3, 112
  %5 = tail call ptr @calloc(i64 noundef 1, i64 noundef %4) #19
  %6 = icmp eq ptr %5, null
  br i1 %6, label %25, label %7

7:                                                ; preds = %2
  %8 = tail call i32 @pthread_mutex_init(ptr noundef nonnull %5, ptr noundef null) #18
  %9 = icmp eq i32 %8, 0
  br i1 %9, label %11, label %10

10:                                               ; preds = %7
  tail call void @free(ptr noundef nonnull %5)
  br label %25

11:                                               ; preds = %7
  %12 = getelementptr inbounds i8, ptr %5, i64 72
  store ptr %0, ptr %12, align 8, !tbaa !25
  %13 = getelementptr inbounds i8, ptr %5, i64 64
  store i32 1, ptr %13, align 8, !tbaa !12
  %14 = getelementptr inbounds i8, ptr %5, i64 104
  store i64 %1, ptr %14, align 8, !tbaa !26
  %15 = getelementptr inbounds i8, ptr %5, i64 84
  store i32 0, ptr %15, align 4, !tbaa !27
  %16 = getelementptr inbounds i8, ptr %5, i64 112
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %16, i8 noundef 0, i64 noundef %3, i1 noundef false) #18
  %17 = getelementptr inbounds i8, ptr %0, i64 32
  %18 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %17) #18
  %19 = getelementptr inbounds i8, ptr %5, i64 88
  %20 = getelementptr inbounds i8, ptr %0, i64 16
  %21 = getelementptr inbounds i8, ptr %0, i64 24
  %22 = load ptr, ptr %21, align 8, !tbaa !28
  %23 = getelementptr inbounds i8, ptr %5, i64 96
  store ptr %22, ptr %23, align 8, !tbaa !28
  store ptr %20, ptr %19, align 8, !tbaa !29
  store ptr %19, ptr %22, align 8, !tbaa !29
  store ptr %19, ptr %21, align 8, !tbaa !28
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
  %4 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 48), align 8, !tbaa !30
  %5 = call i32 %4(ptr noundef %0, ptr noundef nonnull %2, ptr noundef nonnull %3) #18
  %6 = icmp slt i32 %5, 0
  br i1 %6, label %16, label %7

7:                                                ; preds = %1
  %8 = getelementptr inbounds i8, ptr %2, i64 17
  %9 = load i8, ptr %8, align 1, !tbaa !31
  %10 = icmp ugt i8 %9, 8
  br i1 %10, label %11, label %14

11:                                               ; preds = %7
  %12 = getelementptr inbounds i8, ptr %0, i64 72
  %13 = load ptr, ptr %12, align 8, !tbaa !25
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %13, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.usbi_sanitize_device, ptr noundef nonnull @.str.1)
  br label %16

14:                                               ; preds = %7
  %15 = getelementptr inbounds i8, ptr %0, i64 82
  store i8 %9, ptr %15, align 2, !tbaa !32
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
  call void @llvm.va_end.p0(ptr nonnull %5)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %5) #18
  ret void
}

; Function Attrs: nounwind uwtable
define hidden ptr @usbi_get_device_by_session_id(ptr noundef %0, i64 noundef %1) local_unnamed_addr #0 {
  %3 = getelementptr inbounds i8, ptr %0, i64 32
  %4 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %3) #18
  %5 = getelementptr inbounds i8, ptr %0, i64 16
  %6 = getelementptr inbounds i8, ptr %0, i64 24
  %7 = load ptr, ptr %6, align 8, !tbaa !33
  %8 = ptrtoint ptr %7 to i64
  %9 = add i64 %8, -88
  %10 = inttoptr i64 %9 to ptr
  %11 = getelementptr inbounds i8, ptr %10, i64 88
  %12 = icmp eq ptr %11, %5
  br i1 %12, label %26, label %13

13:                                               ; preds = %2, %18
  %14 = phi ptr [ %23, %18 ], [ %10, %2 ]
  %15 = getelementptr inbounds i8, ptr %14, i64 104
  %16 = load i64, ptr %15, align 8, !tbaa !26
  %17 = icmp eq i64 %16, %1
  br i1 %17, label %26, label %18

18:                                               ; preds = %13
  %19 = getelementptr inbounds i8, ptr %14, i64 96
  %20 = load ptr, ptr %19, align 8, !tbaa !33
  %21 = ptrtoint ptr %20 to i64
  %22 = add i64 %21, -88
  %23 = inttoptr i64 %22 to ptr
  %24 = getelementptr inbounds i8, ptr %23, i64 88
  %25 = icmp eq ptr %24, %5
  br i1 %25, label %26, label %13, !llvm.loop !34

26:                                               ; preds = %18, %13, %2
  %27 = phi ptr [ null, %2 ], [ %14, %13 ], [ null, %18 ]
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
  store ptr %4, ptr %3, align 8, !tbaa !36
  %8 = icmp eq ptr %0, null
  %9 = load ptr, ptr @usbi_default_context, align 8
  %10 = select i1 %8, ptr %9, ptr %0
  %11 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 24), align 8, !tbaa !38
  %12 = call i32 %11(ptr noundef %10, ptr noundef nonnull %3) #18
  %13 = icmp slt i32 %12, 0
  br i1 %13, label %14, label %16

14:                                               ; preds = %6
  %15 = sext i32 %12 to i64
  br label %41

16:                                               ; preds = %6
  %17 = load ptr, ptr %3, align 8, !tbaa !36
  %18 = load i64, ptr %17, align 8, !tbaa !6
  %19 = shl i64 %18, 3
  %20 = add i64 %19, 8
  %21 = call ptr @malloc(i64 noundef %20) #20
  %22 = icmp eq ptr %21, null
  br i1 %22, label %41, label %23

23:                                               ; preds = %16
  %24 = getelementptr inbounds ptr, ptr %21, i64 %18
  store ptr null, ptr %24, align 8, !tbaa !20
  %25 = icmp sgt i64 %18, 0
  br i1 %25, label %26, label %40

26:                                               ; preds = %23, %26
  %27 = phi i64 [ %38, %26 ], [ 0, %23 ]
  %28 = load ptr, ptr %3, align 8, !tbaa !36
  %29 = getelementptr inbounds i8, ptr %28, i64 16
  %30 = getelementptr inbounds [0 x ptr], ptr %29, i64 0, i64 %27
  %31 = load ptr, ptr %30, align 8, !tbaa !20
  %32 = call i32 @pthread_mutex_lock(ptr noundef %31) #18
  %33 = getelementptr inbounds i8, ptr %31, i64 64
  %34 = load i32, ptr %33, align 8, !tbaa !12
  %35 = add nsw i32 %34, 1
  store i32 %35, ptr %33, align 8, !tbaa !12
  %36 = call i32 @pthread_mutex_unlock(ptr noundef %31) #18
  %37 = getelementptr inbounds ptr, ptr %21, i64 %27
  store ptr %31, ptr %37, align 8, !tbaa !20
  %38 = add nuw nsw i64 %27, 1
  %39 = icmp eq i64 %38, %18
  br i1 %39, label %40, label %26, !llvm.loop !39

40:                                               ; preds = %26, %23
  store ptr %21, ptr %1, align 8, !tbaa !40
  br label %41

41:                                               ; preds = %16, %40, %14
  %42 = phi i64 [ %15, %14 ], [ %18, %40 ], [ -11, %16 ]
  %43 = load ptr, ptr %3, align 8, !tbaa !36
  %44 = load i64, ptr %43, align 8, !tbaa !6
  %45 = icmp eq i64 %44, 0
  br i1 %45, label %55, label %46

46:                                               ; preds = %41
  %47 = getelementptr inbounds i8, ptr %43, i64 16
  br label %48

48:                                               ; preds = %48, %46
  %49 = phi i64 [ 0, %46 ], [ %52, %48 ]
  %50 = getelementptr inbounds [0 x ptr], ptr %47, i64 0, i64 %49
  %51 = load ptr, ptr %50, align 8, !tbaa !20
  call void @libusb_unref_device(ptr noundef %51)
  %52 = add nuw i64 %49, 1
  %53 = load i64, ptr %43, align 8, !tbaa !6
  %54 = icmp ult i64 %52, %53
  br i1 %54, label %48, label %55, !llvm.loop !42

55:                                               ; preds = %48, %41
  call void @free(ptr noundef nonnull %43)
  br label %56

56:                                               ; preds = %2, %55
  %57 = phi i64 [ %42, %55 ], [ -11, %2 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3) #18
  ret i64 %57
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
  %7 = load ptr, ptr %0, align 8, !tbaa !20
  %8 = icmp eq ptr %7, null
  br i1 %8, label %16, label %9

9:                                                ; preds = %6, %9
  %10 = phi i64 [ %12, %9 ], [ 0, %6 ]
  %11 = phi ptr [ %14, %9 ], [ %7, %6 ]
  %12 = add nuw nsw i64 %10, 1
  tail call void @libusb_unref_device(ptr noundef nonnull %11)
  %13 = getelementptr inbounds ptr, ptr %0, i64 %12
  %14 = load ptr, ptr %13, align 8, !tbaa !20
  %15 = icmp eq ptr %14, null
  br i1 %15, label %16, label %9, !llvm.loop !43

16:                                               ; preds = %9, %6, %4
  tail call void @free(ptr noundef nonnull %0)
  br label %17

17:                                               ; preds = %2, %16
  ret void
}

; Function Attrs: nounwind uwtable
define void @libusb_unref_device(ptr noundef %0) local_unnamed_addr #0 {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %28, label %3

3:                                                ; preds = %1
  %4 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %0) #18
  %5 = getelementptr inbounds i8, ptr %0, i64 64
  %6 = load i32, ptr %5, align 8, !tbaa !12
  %7 = add nsw i32 %6, -1
  store i32 %7, ptr %5, align 8, !tbaa !12
  %8 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %0) #18
  %9 = icmp eq i32 %7, 0
  br i1 %9, label %10, label %28

10:                                               ; preds = %3
  %11 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 152), align 8, !tbaa !44
  %12 = icmp eq ptr %11, null
  br i1 %12, label %14, label %13

13:                                               ; preds = %10
  tail call void %11(ptr noundef nonnull %0) #18
  br label %14

14:                                               ; preds = %13, %10
  %15 = getelementptr inbounds i8, ptr %0, i64 72
  %16 = load ptr, ptr %15, align 8, !tbaa !25
  %17 = getelementptr inbounds i8, ptr %16, i64 32
  %18 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %17) #18
  %19 = getelementptr inbounds i8, ptr %0, i64 88
  %20 = load ptr, ptr %19, align 8, !tbaa !29
  %21 = getelementptr inbounds i8, ptr %0, i64 96
  %22 = load ptr, ptr %21, align 8, !tbaa !28
  store ptr %20, ptr %22, align 8, !tbaa !29
  %23 = getelementptr inbounds i8, ptr %20, i64 8
  store ptr %22, ptr %23, align 8, !tbaa !28
  %24 = load ptr, ptr %15, align 8, !tbaa !25
  %25 = getelementptr inbounds i8, ptr %24, i64 32
  %26 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %25) #18
  %27 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %0) #18
  tail call void @free(ptr noundef nonnull %0)
  br label %28

28:                                               ; preds = %3, %14, %1
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define zeroext i8 @libusb_get_bus_number(ptr nocapture noundef readonly %0) local_unnamed_addr #8 {
  %2 = getelementptr inbounds i8, ptr %0, i64 80
  %3 = load i8, ptr %2, align 8, !tbaa !45
  ret i8 %3
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define zeroext i8 @libusb_get_device_address(ptr nocapture noundef readonly %0) local_unnamed_addr #8 {
  %2 = getelementptr inbounds i8, ptr %0, i64 81
  %3 = load i8, ptr %2, align 1, !tbaa !46
  ret i8 %3
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define i32 @libusb_get_device_speed(ptr nocapture noundef readonly %0) local_unnamed_addr #8 {
  %2 = getelementptr inbounds i8, ptr %0, i64 84
  %3 = load i32, ptr %2, align 4, !tbaa !27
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
  %8 = load ptr, ptr %7, align 8, !tbaa !25
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %8, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_max_packet_size, ptr noundef nonnull @.str.2)
  br label %56

9:                                                ; preds = %2
  %10 = load ptr, ptr %3, align 8, !tbaa !47
  %11 = getelementptr inbounds i8, ptr %10, i64 4
  %12 = load i8, ptr %11, align 4, !tbaa !49
  %13 = icmp eq i8 %12, 0
  br i1 %13, label %56, label %14

14:                                               ; preds = %9
  %15 = getelementptr inbounds i8, ptr %10, i64 16
  %16 = load ptr, ptr %15, align 8, !tbaa !53
  %17 = zext i8 %12 to i64
  br label %18

18:                                               ; preds = %49, %14
  %19 = phi i64 [ 0, %14 ], [ %50, %49 ]
  %20 = getelementptr inbounds %struct.libusb_interface, ptr %16, i64 %19
  %21 = getelementptr inbounds i8, ptr %20, i64 8
  %22 = load i32, ptr %21, align 8, !tbaa !54
  %23 = icmp sgt i32 %22, 0
  br i1 %23, label %24, label %49

24:                                               ; preds = %18
  %25 = load ptr, ptr %20, align 8, !tbaa !57
  %26 = zext nneg i32 %22 to i64
  br label %27

27:                                               ; preds = %46, %24
  %28 = phi i64 [ 0, %24 ], [ %47, %46 ]
  %29 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %25, i64 %28
  %30 = getelementptr inbounds i8, ptr %29, i64 4
  %31 = load i8, ptr %30, align 4, !tbaa !58
  %32 = icmp eq i8 %31, 0
  br i1 %32, label %46, label %33

33:                                               ; preds = %27
  %34 = getelementptr inbounds i8, ptr %29, i64 16
  %35 = load ptr, ptr %34, align 8, !tbaa !61
  %36 = zext i8 %31 to i64
  br label %40

37:                                               ; preds = %40
  %38 = add nuw nsw i64 %41, 1
  %39 = icmp eq i64 %38, %36
  br i1 %39, label %46, label %40, !llvm.loop !62

40:                                               ; preds = %37, %33
  %41 = phi i64 [ 0, %33 ], [ %38, %37 ]
  %42 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %35, i64 %41
  %43 = getelementptr inbounds i8, ptr %42, i64 2
  %44 = load i8, ptr %43, align 2, !tbaa !63
  %45 = icmp eq i8 %44, %1
  br i1 %45, label %52, label %37

46:                                               ; preds = %37, %27
  %47 = add nuw nsw i64 %28, 1
  %48 = icmp eq i64 %47, %26
  br i1 %48, label %49, label %27, !llvm.loop !65

49:                                               ; preds = %46, %18
  %50 = add nuw nsw i64 %19, 1
  %51 = icmp eq i64 %50, %17
  br i1 %51, label %56, label %18, !llvm.loop !66

52:                                               ; preds = %40
  %53 = getelementptr inbounds i8, ptr %42, i64 4
  %54 = load i16, ptr %53, align 4, !tbaa !67
  %55 = zext i16 %54 to i32
  call void @libusb_free_config_descriptor(ptr noundef %10) #18
  br label %56

56:                                               ; preds = %49, %9, %52, %6
  %57 = phi i32 [ -99, %6 ], [ %55, %52 ], [ -5, %9 ], [ -5, %49 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3) #18
  ret i32 %57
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
  %8 = load ptr, ptr %7, align 8, !tbaa !25
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %8, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_max_iso_packet_size, ptr noundef nonnull @.str.2)
  br label %66

9:                                                ; preds = %2
  %10 = load ptr, ptr %3, align 8, !tbaa !47
  %11 = getelementptr inbounds i8, ptr %10, i64 4
  %12 = load i8, ptr %11, align 4, !tbaa !49
  %13 = icmp eq i8 %12, 0
  br i1 %13, label %66, label %14

14:                                               ; preds = %9
  %15 = getelementptr inbounds i8, ptr %10, i64 16
  %16 = load ptr, ptr %15, align 8, !tbaa !53
  %17 = zext i8 %12 to i64
  br label %18

18:                                               ; preds = %49, %14
  %19 = phi i64 [ 0, %14 ], [ %50, %49 ]
  %20 = getelementptr inbounds %struct.libusb_interface, ptr %16, i64 %19
  %21 = getelementptr inbounds i8, ptr %20, i64 8
  %22 = load i32, ptr %21, align 8, !tbaa !54
  %23 = icmp sgt i32 %22, 0
  br i1 %23, label %24, label %49

24:                                               ; preds = %18
  %25 = load ptr, ptr %20, align 8, !tbaa !57
  %26 = zext nneg i32 %22 to i64
  br label %27

27:                                               ; preds = %46, %24
  %28 = phi i64 [ 0, %24 ], [ %47, %46 ]
  %29 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %25, i64 %28
  %30 = getelementptr inbounds i8, ptr %29, i64 4
  %31 = load i8, ptr %30, align 4, !tbaa !58
  %32 = icmp eq i8 %31, 0
  br i1 %32, label %46, label %33

33:                                               ; preds = %27
  %34 = getelementptr inbounds i8, ptr %29, i64 16
  %35 = load ptr, ptr %34, align 8, !tbaa !61
  %36 = zext i8 %31 to i64
  br label %40

37:                                               ; preds = %40
  %38 = add nuw nsw i64 %41, 1
  %39 = icmp eq i64 %38, %36
  br i1 %39, label %46, label %40, !llvm.loop !62

40:                                               ; preds = %37, %33
  %41 = phi i64 [ 0, %33 ], [ %38, %37 ]
  %42 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %35, i64 %41
  %43 = getelementptr inbounds i8, ptr %42, i64 2
  %44 = load i8, ptr %43, align 2, !tbaa !63
  %45 = icmp eq i8 %44, %1
  br i1 %45, label %52, label %37

46:                                               ; preds = %37, %27
  %47 = add nuw nsw i64 %28, 1
  %48 = icmp eq i64 %47, %26
  br i1 %48, label %49, label %27, !llvm.loop !65

49:                                               ; preds = %46, %18
  %50 = add nuw nsw i64 %19, 1
  %51 = icmp eq i64 %50, %17
  br i1 %51, label %66, label %18, !llvm.loop !66

52:                                               ; preds = %40
  %53 = getelementptr inbounds i8, ptr %42, i64 4
  %54 = load i16, ptr %53, align 4, !tbaa !67
  %55 = getelementptr inbounds i8, ptr %42, i64 3
  %56 = load i8, ptr %55, align 1, !tbaa !68
  call void @libusb_free_config_descriptor(ptr noundef %10) #18
  %57 = zext i16 %54 to i32
  %58 = and i32 %57, 2047
  %59 = and i8 %56, 1
  %60 = icmp eq i8 %59, 0
  %61 = lshr i32 %57, 11
  %62 = and i32 %61, 3
  %63 = add nuw nsw i32 %62, 1
  %64 = select i1 %60, i32 1, i32 %63
  %65 = mul nuw nsw i32 %64, %58
  br label %66

66:                                               ; preds = %49, %9, %52, %6
  %67 = phi i32 [ -99, %6 ], [ %65, %52 ], [ -5, %9 ], [ -5, %49 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3) #18
  ret i32 %67
}

declare i32 @pthread_mutex_destroy(ptr noundef) local_unnamed_addr #4

; Function Attrs: nounwind uwtable
define hidden void @usbi_fd_notification(ptr noundef %0) local_unnamed_addr #0 {
  %2 = alloca i8, align 1
  call void @llvm.lifetime.start.p0(i64 1, ptr nonnull %2) #18
  store i8 1, ptr %2, align 1, !tbaa !31
  %3 = icmp eq ptr %0, null
  br i1 %3, label %31, label %4

4:                                                ; preds = %1
  %5 = getelementptr inbounds i8, ptr %0, i64 344
  %6 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %5) #18
  %7 = getelementptr inbounds i8, ptr %0, i64 336
  %8 = load i32, ptr %7, align 8, !tbaa !69
  %9 = add i32 %8, 1
  store i32 %9, ptr %7, align 8, !tbaa !69
  %10 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %5) #18
  %11 = getelementptr inbounds i8, ptr %0, i64 12
  %12 = load i32, ptr %11, align 4, !tbaa !72
  %13 = call i64 @"\01_write"(i32 noundef %12, ptr noundef nonnull %2, i64 noundef 1) #18
  %14 = icmp slt i64 %13, 1
  br i1 %14, label %15, label %20

15:                                               ; preds = %4
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef nonnull %0, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.usbi_fd_notification, ptr noundef nonnull @.str.3)
  %16 = call i32 @pthread_mutex_lock(ptr noundef nonnull %5) #18
  %17 = load i32, ptr %7, align 8, !tbaa !69
  %18 = add i32 %17, -1
  store i32 %18, ptr %7, align 8, !tbaa !69
  %19 = call i32 @pthread_mutex_unlock(ptr noundef nonnull %5) #18
  br label %31

20:                                               ; preds = %4
  %21 = getelementptr inbounds i8, ptr %0, i64 8
  call void @libusb_lock_events(ptr noundef nonnull %0) #18
  %22 = load i32, ptr %21, align 8, !tbaa !72
  %23 = call i64 @"\01_read"(i32 noundef %22, ptr noundef nonnull %2, i64 noundef 1) #18
  %24 = icmp slt i64 %23, 1
  br i1 %24, label %25, label %26

25:                                               ; preds = %20
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef nonnull %0, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.usbi_fd_notification, ptr noundef nonnull @.str.4)
  br label %26

26:                                               ; preds = %25, %20
  %27 = call i32 @pthread_mutex_lock(ptr noundef nonnull %5) #18
  %28 = load i32, ptr %7, align 8, !tbaa !69
  %29 = add i32 %28, -1
  store i32 %29, ptr %7, align 8, !tbaa !69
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
  %4 = load ptr, ptr %3, align 8, !tbaa !25
  %5 = load i64, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 208), align 8, !tbaa !73
  %6 = add i64 %5, 96
  %7 = tail call ptr @malloc(i64 noundef %6) #20
  %8 = icmp eq ptr %7, null
  br i1 %8, label %36, label %9

9:                                                ; preds = %2
  %10 = tail call i32 @pthread_mutex_init(ptr noundef nonnull %7, ptr noundef null) #18
  %11 = icmp eq i32 %10, 0
  br i1 %11, label %13, label %12

12:                                               ; preds = %9
  tail call void @free(ptr noundef nonnull %7)
  br label %36

13:                                               ; preds = %9
  %14 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %0) #18
  %15 = getelementptr inbounds i8, ptr %0, i64 64
  %16 = load i32, ptr %15, align 8, !tbaa !12
  %17 = add nsw i32 %16, 1
  store i32 %17, ptr %15, align 8, !tbaa !12
  %18 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %0) #18
  %19 = getelementptr inbounds i8, ptr %7, i64 88
  store ptr %0, ptr %19, align 8, !tbaa !74
  %20 = getelementptr inbounds i8, ptr %7, i64 64
  store i64 0, ptr %20, align 8, !tbaa !76
  %21 = getelementptr inbounds i8, ptr %7, i64 96
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %21, i8 noundef 0, i64 noundef %5, i1 noundef false) #18
  %22 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 32), align 8, !tbaa !77
  %23 = tail call i32 %22(ptr noundef nonnull %7) #18
  %24 = icmp slt i32 %23, 0
  br i1 %24, label %25, label %27

25:                                               ; preds = %13
  tail call void @libusb_unref_device(ptr noundef nonnull %0)
  %26 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %7) #18
  tail call void @free(ptr noundef nonnull %7)
  br label %36

27:                                               ; preds = %13
  %28 = getelementptr inbounds i8, ptr %4, i64 112
  %29 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %28) #18
  %30 = getelementptr inbounds i8, ptr %7, i64 72
  %31 = getelementptr inbounds i8, ptr %4, i64 96
  %32 = getelementptr inbounds i8, ptr %4, i64 104
  %33 = load ptr, ptr %32, align 8, !tbaa !28
  %34 = getelementptr inbounds i8, ptr %7, i64 80
  store ptr %33, ptr %34, align 8, !tbaa !28
  store ptr %31, ptr %30, align 8, !tbaa !29
  store ptr %30, ptr %33, align 8, !tbaa !29
  store ptr %30, ptr %32, align 8, !tbaa !28
  %35 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %28) #18
  store ptr %7, ptr %1, align 8, !tbaa !78
  tail call void @usbi_fd_notification(ptr noundef %4)
  br label %36

36:                                               ; preds = %2, %27, %25, %12
  %37 = phi i32 [ -99, %12 ], [ %23, %25 ], [ 0, %27 ], [ -11, %2 ]
  ret i32 %37
}

; Function Attrs: nounwind uwtable
define ptr @libusb_open_device_with_vid_pid(ptr noundef %0, i16 noundef zeroext %1, i16 noundef zeroext %2) local_unnamed_addr #0 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca %struct.libusb_device_descriptor, align 2
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %4) #18
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %5) #18
  store ptr null, ptr %5, align 8, !tbaa !78
  %7 = call i64 @libusb_get_device_list(ptr noundef %0, ptr noundef nonnull %4)
  %8 = icmp slt i64 %7, 0
  br i1 %8, label %55, label %9

9:                                                ; preds = %3
  %10 = load ptr, ptr %4, align 8, !tbaa !40
  %11 = load ptr, ptr %10, align 8, !tbaa !20
  %12 = icmp eq ptr %11, null
  br i1 %12, label %39, label %13

13:                                               ; preds = %9
  %14 = getelementptr inbounds i8, ptr %6, i64 8
  %15 = getelementptr inbounds i8, ptr %6, i64 10
  br label %16

16:                                               ; preds = %13, %28
  %17 = phi ptr [ %11, %13 ], [ %31, %28 ]
  %18 = phi i64 [ 1, %13 ], [ %29, %28 ]
  call void @llvm.lifetime.start.p0(i64 18, ptr nonnull %6) #18
  %19 = call i32 @libusb_get_device_descriptor(ptr noundef nonnull %17, ptr noundef nonnull %6) #18
  %20 = icmp slt i32 %19, 0
  br i1 %20, label %21, label %22

21:                                               ; preds = %16
  call void @llvm.lifetime.end.p0(i64 18, ptr nonnull %6) #18
  br label %37

22:                                               ; preds = %16
  %23 = load i16, ptr %14, align 2, !tbaa !80
  %24 = icmp eq i16 %23, %1
  %25 = load i16, ptr %15, align 2
  %26 = icmp eq i16 %25, %2
  %27 = select i1 %24, i1 %26, i1 false
  call void @llvm.lifetime.end.p0(i64 18, ptr nonnull %6) #18
  br i1 %27, label %33, label %28

28:                                               ; preds = %22
  %29 = add i64 %18, 1
  %30 = getelementptr inbounds ptr, ptr %10, i64 %18
  %31 = load ptr, ptr %30, align 8, !tbaa !20
  %32 = icmp eq ptr %31, null
  br i1 %32, label %37, label %16

33:                                               ; preds = %22
  %34 = call i32 @libusb_open(ptr noundef nonnull %17, ptr noundef nonnull %5)
  %35 = icmp slt i32 %34, 0
  br i1 %35, label %36, label %37

36:                                               ; preds = %33
  store ptr null, ptr %5, align 8, !tbaa !78
  br label %37

37:                                               ; preds = %28, %33, %36, %21
  %38 = load ptr, ptr %4, align 8, !tbaa !40
  br label %39

39:                                               ; preds = %37, %9
  %40 = phi ptr [ %38, %37 ], [ %10, %9 ]
  %41 = icmp eq ptr %40, null
  br i1 %41, label %53, label %42

42:                                               ; preds = %39
  %43 = load ptr, ptr %40, align 8, !tbaa !20
  %44 = icmp eq ptr %43, null
  br i1 %44, label %52, label %45

45:                                               ; preds = %42, %45
  %46 = phi i64 [ %48, %45 ], [ 0, %42 ]
  %47 = phi ptr [ %50, %45 ], [ %43, %42 ]
  %48 = add nuw nsw i64 %46, 1
  call void @libusb_unref_device(ptr noundef nonnull %47)
  %49 = getelementptr inbounds ptr, ptr %40, i64 %48
  %50 = load ptr, ptr %49, align 8, !tbaa !20
  %51 = icmp eq ptr %50, null
  br i1 %51, label %52, label %45, !llvm.loop !43

52:                                               ; preds = %45, %42
  call void @free(ptr noundef nonnull %40)
  br label %53

53:                                               ; preds = %39, %52
  %54 = load ptr, ptr %5, align 8, !tbaa !78
  br label %55

55:                                               ; preds = %3, %53
  %56 = phi ptr [ %54, %53 ], [ null, %3 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %5) #18
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %4) #18
  ret ptr %56
}

declare i32 @libusb_get_device_descriptor(ptr noundef, ptr noundef) local_unnamed_addr #4

; Function Attrs: nounwind uwtable
define void @libusb_close(ptr noundef %0) local_unnamed_addr #0 {
  %2 = alloca i8, align 1
  call void @llvm.lifetime.start.p0(i64 1, ptr nonnull %2) #18
  store i8 1, ptr %2, align 1, !tbaa !31
  %3 = icmp eq ptr %0, null
  br i1 %3, label %35, label %4

4:                                                ; preds = %1
  %5 = getelementptr inbounds i8, ptr %0, i64 88
  %6 = load ptr, ptr %5, align 8, !tbaa !74
  %7 = getelementptr inbounds i8, ptr %6, i64 72
  %8 = load ptr, ptr %7, align 8, !tbaa !25
  %9 = getelementptr inbounds i8, ptr %8, i64 344
  %10 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %9) #18
  %11 = getelementptr inbounds i8, ptr %8, i64 336
  %12 = load i32, ptr %11, align 8, !tbaa !69
  %13 = add i32 %12, 1
  store i32 %13, ptr %11, align 8, !tbaa !69
  %14 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %9) #18
  %15 = getelementptr inbounds i8, ptr %8, i64 12
  %16 = load i32, ptr %15, align 4, !tbaa !72
  %17 = call i64 @"\01_write"(i32 noundef %16, ptr noundef nonnull %2, i64 noundef 1) #18
  %18 = icmp slt i64 %17, 1
  br i1 %18, label %19, label %24

19:                                               ; preds = %4
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef nonnull %8, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_close, ptr noundef nonnull @.str.5)
  call fastcc void @do_close(ptr noundef nonnull %8, ptr noundef nonnull %0)
  %20 = call i32 @pthread_mutex_lock(ptr noundef nonnull %9) #18
  %21 = load i32, ptr %11, align 8, !tbaa !69
  %22 = add i32 %21, -1
  store i32 %22, ptr %11, align 8, !tbaa !69
  %23 = call i32 @pthread_mutex_unlock(ptr noundef nonnull %9) #18
  br label %35

24:                                               ; preds = %4
  %25 = getelementptr inbounds i8, ptr %8, i64 8
  call void @libusb_lock_events(ptr noundef nonnull %8) #18
  %26 = load i32, ptr %25, align 8, !tbaa !72
  %27 = call i64 @"\01_read"(i32 noundef %26, ptr noundef nonnull %2, i64 noundef 1) #18
  %28 = icmp slt i64 %27, 1
  br i1 %28, label %29, label %30

29:                                               ; preds = %24
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef nonnull %8, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_close, ptr noundef nonnull @.str.6)
  br label %30

30:                                               ; preds = %29, %24
  call fastcc void @do_close(ptr noundef nonnull %8, ptr noundef nonnull %0)
  %31 = call i32 @pthread_mutex_lock(ptr noundef nonnull %9) #18
  %32 = load i32, ptr %11, align 8, !tbaa !69
  %33 = add i32 %32, -1
  store i32 %33, ptr %11, align 8, !tbaa !69
  %34 = call i32 @pthread_mutex_unlock(ptr noundef nonnull %9) #18
  call void @libusb_unlock_events(ptr noundef nonnull %8) #18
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
  %7 = load ptr, ptr %6, align 8, !tbaa !82
  %8 = ptrtoint ptr %7 to i64
  %9 = add i64 %8, -8
  %10 = inttoptr i64 %9 to ptr
  %11 = getelementptr inbounds i8, ptr %10, i64 8
  %12 = icmp eq ptr %11, %5
  br i1 %12, label %45, label %13

13:                                               ; preds = %2, %39
  %14 = phi ptr [ %43, %39 ], [ %11, %2 ]
  %15 = phi ptr [ %42, %39 ], [ %10, %2 ]
  %16 = getelementptr inbounds i8, ptr %15, i64 16
  %17 = load ptr, ptr %16, align 8, !tbaa !83
  %18 = getelementptr inbounds i8, ptr %15, i64 112
  %19 = load ptr, ptr %18, align 8, !tbaa !78
  %20 = icmp eq ptr %19, %1
  br i1 %20, label %21, label %39

21:                                               ; preds = %13
  %22 = getelementptr inbounds i8, ptr %15, i64 44
  %23 = load i8, ptr %22, align 4, !tbaa !86
  %24 = and i8 %23, 8
  %25 = icmp eq i8 %24, 0
  br i1 %25, label %26, label %32

26:                                               ; preds = %21
  tail call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.do_close, ptr noundef nonnull @.str.32)
  %27 = load i8, ptr %22, align 4, !tbaa !86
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
  %35 = load ptr, ptr %14, align 8, !tbaa !29
  %36 = load ptr, ptr %16, align 8, !tbaa !28
  store ptr %35, ptr %36, align 8, !tbaa !29
  %37 = getelementptr inbounds i8, ptr %35, i64 8
  store ptr %36, ptr %37, align 8, !tbaa !28
  store ptr null, ptr %18, align 8, !tbaa !78
  %38 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %33) #18
  br label %39

39:                                               ; preds = %13, %32
  %40 = ptrtoint ptr %17 to i64
  %41 = add i64 %40, -8
  %42 = inttoptr i64 %41 to ptr
  %43 = getelementptr inbounds i8, ptr %42, i64 8
  %44 = icmp eq ptr %43, %5
  br i1 %44, label %45, label %13, !llvm.loop !87

45:                                               ; preds = %39, %2
  %46 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %3) #18
  tail call void @libusb_unlock_events(ptr noundef %0) #18
  %47 = getelementptr inbounds i8, ptr %0, i64 112
  %48 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %47) #18
  %49 = getelementptr inbounds i8, ptr %1, i64 72
  %50 = load ptr, ptr %49, align 8, !tbaa !29
  %51 = getelementptr inbounds i8, ptr %1, i64 80
  %52 = load ptr, ptr %51, align 8, !tbaa !28
  store ptr %50, ptr %52, align 8, !tbaa !29
  %53 = getelementptr inbounds i8, ptr %50, i64 8
  store ptr %52, ptr %53, align 8, !tbaa !28
  %54 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %47) #18
  %55 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 40), align 8, !tbaa !88
  tail call void %55(ptr noundef %1) #18
  %56 = getelementptr inbounds i8, ptr %1, i64 88
  %57 = load ptr, ptr %56, align 8, !tbaa !74
  tail call void @libusb_unref_device(ptr noundef %57)
  %58 = tail call i32 @pthread_mutex_destroy(ptr noundef %1) #18
  tail call void @free(ptr noundef %1)
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define ptr @libusb_get_device(ptr nocapture noundef readonly %0) local_unnamed_addr #8 {
  %2 = getelementptr inbounds i8, ptr %0, i64 88
  %3 = load ptr, ptr %2, align 8, !tbaa !74
  ret ptr %3
}

; Function Attrs: nounwind uwtable
define i32 @libusb_get_configuration(ptr noundef %0, ptr noundef %1) local_unnamed_addr #0 {
  %3 = alloca i8, align 1
  %4 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 72), align 8, !tbaa !89
  %5 = icmp eq ptr %4, null
  br i1 %5, label %9, label %6

6:                                                ; preds = %2
  %7 = tail call i32 %4(ptr noundef %0, ptr noundef %1) #18
  %8 = icmp eq i32 %7, -12
  br i1 %8, label %9, label %21

9:                                                ; preds = %2, %6
  call void @llvm.lifetime.start.p0(i64 1, ptr nonnull %3) #18
  store i8 0, ptr %3, align 1, !tbaa !31
  %10 = call i32 @libusb_control_transfer(ptr noundef %0, i8 noundef zeroext -128, i8 noundef zeroext 8, i16 noundef zeroext 0, i16 noundef zeroext 0, ptr noundef nonnull %3, i16 noundef zeroext 1, i32 noundef 1000) #18
  switch i32 %10, label %19 [
    i32 0, label %11
    i32 1, label %16
  ]

11:                                               ; preds = %9
  %12 = getelementptr inbounds i8, ptr %0, i64 88
  %13 = load ptr, ptr %12, align 8, !tbaa !74
  %14 = getelementptr inbounds i8, ptr %13, i64 72
  %15 = load ptr, ptr %14, align 8, !tbaa !25
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %15, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_configuration, ptr noundef nonnull @.str.7)
  br label %19

16:                                               ; preds = %9
  %17 = load i8, ptr %3, align 1, !tbaa !31
  %18 = zext i8 %17 to i32
  store i32 %18, ptr %1, align 4, !tbaa !72
  br label %19

19:                                               ; preds = %9, %16, %11
  %20 = phi i32 [ -1, %11 ], [ 0, %16 ], [ %10, %9 ]
  call void @llvm.lifetime.end.p0(i64 1, ptr nonnull %3) #18
  br label %21

21:                                               ; preds = %19, %6
  %22 = phi i32 [ %20, %19 ], [ %7, %6 ]
  ret i32 %22
}

declare i32 @libusb_control_transfer(ptr noundef, i8 noundef zeroext, i8 noundef zeroext, i16 noundef zeroext, i16 noundef zeroext, ptr noundef, i16 noundef zeroext, i32 noundef) local_unnamed_addr #4

; Function Attrs: nounwind uwtable
define i32 @libusb_set_configuration(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 80), align 8, !tbaa !90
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
  %7 = load i64, ptr %6, align 8, !tbaa !76
  %8 = shl nuw i32 1, %1
  %9 = sext i32 %8 to i64
  %10 = and i64 %7, %9
  %11 = icmp eq i64 %10, 0
  br i1 %11, label %12, label %19

12:                                               ; preds = %4
  %13 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 88), align 8, !tbaa !91
  %14 = tail call i32 %13(ptr noundef nonnull %0, i32 noundef %1) #18
  %15 = icmp eq i32 %14, 0
  br i1 %15, label %16, label %19

16:                                               ; preds = %12
  %17 = load i64, ptr %6, align 8, !tbaa !76
  %18 = or i64 %17, %9
  store i64 %18, ptr %6, align 8, !tbaa !76
  br label %19

19:                                               ; preds = %12, %16, %4
  %20 = phi i32 [ 0, %4 ], [ 0, %16 ], [ %14, %12 ]
  %21 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %0) #18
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
  %7 = load i64, ptr %6, align 8, !tbaa !76
  %8 = shl nuw i32 1, %1
  %9 = sext i32 %8 to i64
  %10 = and i64 %7, %9
  %11 = icmp eq i64 %10, 0
  br i1 %11, label %21, label %12

12:                                               ; preds = %4
  %13 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 96), align 8, !tbaa !92
  %14 = tail call i32 %13(ptr noundef nonnull %0, i32 noundef %1) #18
  %15 = icmp eq i32 %14, 0
  br i1 %15, label %16, label %21

16:                                               ; preds = %12
  %17 = xor i32 %8, -1
  %18 = sext i32 %17 to i64
  %19 = load i64, ptr %6, align 8, !tbaa !76
  %20 = and i64 %19, %18
  store i64 %20, ptr %6, align 8, !tbaa !76
  br label %21

21:                                               ; preds = %4, %12, %16
  %22 = phi i32 [ 0, %16 ], [ %14, %12 ], [ -5, %4 ]
  %23 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %0) #18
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
  %8 = load i64, ptr %7, align 8, !tbaa !76
  %9 = shl nuw i32 1, %1
  %10 = sext i32 %9 to i64
  %11 = and i64 %8, %10
  %12 = icmp eq i64 %11, 0
  %13 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %0) #18
  br i1 %12, label %17, label %14

14:                                               ; preds = %5
  %15 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 104), align 8, !tbaa !93
  %16 = tail call i32 %15(ptr noundef nonnull %0, i32 noundef %1, i32 noundef %2) #18
  br label %17

17:                                               ; preds = %5, %3, %14
  %18 = phi i32 [ %16, %14 ], [ -2, %3 ], [ -5, %5 ]
  ret i32 %18
}

; Function Attrs: nounwind uwtable
define i32 @libusb_clear_halt(ptr noundef %0, i8 noundef zeroext %1) local_unnamed_addr #0 {
  %3 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 112), align 8, !tbaa !94
  %4 = tail call i32 %3(ptr noundef %0, i8 noundef zeroext %1) #18
  ret i32 %4
}

; Function Attrs: nounwind uwtable
define i32 @libusb_reset_device(ptr noundef %0) local_unnamed_addr #0 {
  %2 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 120), align 8, !tbaa !95
  %3 = tail call i32 %2(ptr noundef %0) #18
  ret i32 %3
}

; Function Attrs: nounwind uwtable
define i32 @libusb_kernel_driver_active(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 128), align 8, !tbaa !96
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
  %3 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 136), align 8, !tbaa !97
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
  %3 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 144), align 8, !tbaa !98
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
  %7 = load i32, ptr %6, align 4, !tbaa !99
  %8 = icmp eq i32 %7, 0
  br i1 %8, label %9, label %10

9:                                                ; preds = %2
  store i32 %1, ptr %5, align 8, !tbaa !100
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
  %9 = load i32, ptr @default_context_refcnt, align 4, !tbaa !72
  %10 = add nsw i32 %9, 1
  store i32 %10, ptr @default_context_refcnt, align 4, !tbaa !72
  br label %55

11:                                               ; preds = %1
  %12 = tail call dereferenceable_or_null(616) ptr @calloc(i64 1, i64 616)
  %13 = icmp eq ptr %12, null
  br i1 %13, label %55, label %14

14:                                               ; preds = %11
  %15 = icmp eq ptr %2, null
  br i1 %15, label %21, label %16

16:                                               ; preds = %14
  %17 = tail call i32 @atoi(ptr nocapture noundef nonnull %2)
  store i32 %17, ptr %12, align 8, !tbaa !100
  %18 = icmp eq i32 %17, 0
  br i1 %18, label %21, label %19

19:                                               ; preds = %16
  %20 = getelementptr inbounds i8, ptr %12, i64 4
  store i32 1, ptr %20, align 4, !tbaa !99
  br label %21

21:                                               ; preds = %14, %19, %16
  %22 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 8), align 8, !tbaa !101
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
  store ptr %32, ptr %33, align 8, !tbaa !28
  store ptr %32, ptr %32, align 8, !tbaa !29
  %34 = getelementptr inbounds i8, ptr %12, i64 96
  %35 = getelementptr inbounds i8, ptr %12, i64 104
  store ptr %34, ptr %35, align 8, !tbaa !28
  store ptr %34, ptr %34, align 8, !tbaa !29
  %36 = tail call i32 @usbi_io_init(ptr noundef nonnull %12) #18
  %37 = icmp slt i32 %36, 0
  br i1 %37, label %38, label %42

38:                                               ; preds = %27
  %39 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 16), align 8, !tbaa !102
  %40 = icmp eq ptr %39, null
  br i1 %40, label %50, label %41

41:                                               ; preds = %38
  tail call void %39() #18
  br label %50

42:                                               ; preds = %27
  br i1 %4, label %44, label %43

43:                                               ; preds = %42
  store ptr %12, ptr %0, align 8, !tbaa !103
  br label %55

44:                                               ; preds = %42
  %45 = load ptr, ptr @usbi_default_context, align 8, !tbaa !103
  %46 = icmp eq ptr %45, null
  br i1 %46, label %47, label %55

47:                                               ; preds = %44
  store ptr %12, ptr @usbi_default_context, align 8, !tbaa !103
  %48 = load i32, ptr @default_context_refcnt, align 4, !tbaa !72
  %49 = add nsw i32 %48, 1
  store i32 %49, ptr @default_context_refcnt, align 4, !tbaa !72
  br label %55

50:                                               ; preds = %38, %41
  %51 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %30) #18
  %52 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %28) #18
  br label %53

53:                                               ; preds = %24, %50
  %54 = phi i32 [ %25, %24 ], [ %36, %50 ]
  tail call void @free(ptr noundef nonnull %12)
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
  %8 = load i32, ptr @default_context_refcnt, align 4, !tbaa !72
  %9 = add nsw i32 %8, -1
  store i32 %9, ptr @default_context_refcnt, align 4, !tbaa !72
  %10 = icmp sgt i32 %8, 1
  br i1 %10, label %11, label %13

11:                                               ; preds = %6
  %12 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull @default_context_lock) #18
  br label %30

13:                                               ; preds = %6
  store ptr null, ptr @usbi_default_context, align 8, !tbaa !103
  %14 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull @default_context_lock) #18
  br label %15

15:                                               ; preds = %13, %1
  %16 = getelementptr inbounds i8, ptr %4, i64 96
  %17 = getelementptr inbounds i8, ptr %4, i64 104
  %18 = load ptr, ptr %17, align 8, !tbaa !104
  %19 = icmp eq ptr %18, %16
  br i1 %19, label %21, label %20

20:                                               ; preds = %15
  tail call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef nonnull %4, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_exit, ptr noundef nonnull @.str.9)
  br label %21

21:                                               ; preds = %20, %15
  tail call void @usbi_io_exit(ptr noundef nonnull %4) #18
  %22 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 16), align 8, !tbaa !102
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
  tail call void @free(ptr noundef nonnull %4)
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
  %7 = load ptr, ptr @__stdoutp, align 8, !tbaa !105
  call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %6) #18
  %8 = icmp eq ptr %0, null
  %9 = load ptr, ptr @usbi_default_context, align 8
  %10 = select i1 %8, ptr %9, ptr %0
  %11 = load i32, ptr %10, align 8, !tbaa !100
  %12 = icmp eq i32 %11, 0
  br i1 %12, label %61, label %13

13:                                               ; preds = %5
  %14 = icmp eq i32 %1, 2
  %15 = icmp slt i32 %11, 2
  %16 = and i1 %14, %15
  br i1 %16, label %61, label %17

17:                                               ; preds = %13
  %18 = icmp eq i32 %1, 1
  %19 = icmp slt i32 %11, 3
  %20 = and i1 %18, %19
  br i1 %20, label %61, label %21

21:                                               ; preds = %17
  %22 = call i32 @gettimeofday(ptr noundef nonnull %6, ptr noundef null)
  %23 = load i64, ptr @usbi_log_v.first.0, align 8, !tbaa !107
  %24 = icmp eq i64 %23, 0
  br i1 %24, label %25, label %29

25:                                               ; preds = %21
  %26 = load i64, ptr %6, align 8, !tbaa !107
  store i64 %26, ptr @usbi_log_v.first.0, align 8, !tbaa !107
  %27 = getelementptr inbounds i8, ptr %6, i64 8
  %28 = load i32, ptr %27, align 8, !tbaa !108
  store i32 %28, ptr @usbi_log_v.first.1, align 8, !tbaa !108
  br label %38

29:                                               ; preds = %21
  %30 = getelementptr inbounds i8, ptr %6, i64 8
  %31 = load i32, ptr %30, align 8, !tbaa !108
  %32 = load i32, ptr @usbi_log_v.first.1, align 8, !tbaa !108
  %33 = load i64, ptr %6, align 8, !tbaa !107
  %34 = icmp slt i32 %31, %32
  br i1 %34, label %35, label %38

35:                                               ; preds = %29
  %36 = add nsw i64 %33, -1
  %37 = add nsw i32 %31, 1000000
  br label %38

38:                                               ; preds = %25, %35, %29
  %39 = phi ptr [ %30, %35 ], [ %30, %29 ], [ %27, %25 ]
  %40 = phi i32 [ %32, %35 ], [ %32, %29 ], [ %28, %25 ]
  %41 = phi i64 [ %23, %35 ], [ %23, %29 ], [ %26, %25 ]
  %42 = phi i32 [ %37, %35 ], [ %31, %29 ], [ %28, %25 ]
  %43 = phi i64 [ %36, %35 ], [ %33, %29 ], [ %26, %25 ]
  %44 = sub nsw i64 %43, %41
  %45 = sub nsw i32 %42, %40
  store i32 %45, ptr %39, align 8, !tbaa !108
  switch i32 %1, label %52 [
    i32 1, label %54
    i32 2, label %46
    i32 3, label %48
    i32 0, label %50
  ]

46:                                               ; preds = %38
  %47 = load ptr, ptr @__stderrp, align 8, !tbaa !105
  br label %54

48:                                               ; preds = %38
  %49 = load ptr, ptr @__stderrp, align 8, !tbaa !105
  br label %54

50:                                               ; preds = %38
  %51 = load ptr, ptr @__stderrp, align 8, !tbaa !105
  br label %54

52:                                               ; preds = %38
  %53 = load ptr, ptr @__stderrp, align 8, !tbaa !105
  br label %54

54:                                               ; preds = %38, %52, %50, %48, %46
  %55 = phi ptr [ %53, %52 ], [ %51, %50 ], [ %49, %48 ], [ %47, %46 ], [ %7, %38 ]
  %56 = phi ptr [ @.str.14, %52 ], [ @.str.13, %50 ], [ @.str.12, %48 ], [ @.str.11, %46 ], [ @.str.10, %38 ]
  %57 = trunc i64 %44 to i32
  %58 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %55, ptr noundef nonnull @.str.15, i32 noundef %57, i32 noundef %45, ptr noundef nonnull %56, ptr noundef %2) #18
  %59 = tail call i32 @vfprintf(ptr noundef %55, ptr noundef %3, ptr noundef %4) #18
  %60 = tail call i32 @fputc(i32 10, ptr %55)
  br label %61

61:                                               ; preds = %17, %13, %5, %54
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

; Function Attrs: nofree nounwind
declare noundef i32 @fputc(i32 noundef, ptr nocapture noundef) local_unnamed_addr #15

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg) #16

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
attributes #15 = { nofree nounwind }
attributes #16 = { nocallback nofree nounwind willreturn memory(argmem: write) }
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
!5 = !{!"Apple clang version 17.0.0 (clang-1700.6.4.2)"}
!6 = !{!7, !8, i64 0}
!7 = !{!"discovered_devs", !8, i64 0, !8, i64 8, !9, i64 16}
!8 = !{!"long", !9, i64 0}
!9 = !{!"omnipotent char", !10, i64 0}
!10 = !{!"Simple C/C++ TBAA"}
!11 = !{!7, !8, i64 8}
!12 = !{!13, !15, i64 64}
!13 = !{!"libusb_device", !14, i64 0, !15, i64 64, !16, i64 72, !9, i64 80, !9, i64 81, !9, i64 82, !15, i64 84, !18, i64 88, !8, i64 104, !9, i64 112}
!14 = !{!"_opaque_pthread_mutex_t", !8, i64 0, !9, i64 8}
!15 = !{!"int", !9, i64 0}
!16 = !{!"p1 _ZTS14libusb_context", !17, i64 0}
!17 = !{!"any pointer", !9, i64 0}
!18 = !{!"list_head", !19, i64 0, !19, i64 8}
!19 = !{!"p1 _ZTS9list_head", !17, i64 0}
!20 = !{!21, !21, i64 0}
!21 = !{!"p1 _ZTS13libusb_device", !17, i64 0}
!22 = !{!23, !8, i64 200}
!23 = !{!"usbi_os_backend", !24, i64 0, !17, i64 8, !17, i64 16, !17, i64 24, !17, i64 32, !17, i64 40, !17, i64 48, !17, i64 56, !17, i64 64, !17, i64 72, !17, i64 80, !17, i64 88, !17, i64 96, !17, i64 104, !17, i64 112, !17, i64 120, !17, i64 128, !17, i64 136, !17, i64 144, !17, i64 152, !17, i64 160, !17, i64 168, !17, i64 176, !17, i64 184, !17, i64 192, !8, i64 200, !8, i64 208, !8, i64 216, !8, i64 224}
!24 = !{!"p1 omnipotent char", !17, i64 0}
!25 = !{!13, !16, i64 72}
!26 = !{!13, !8, i64 104}
!27 = !{!13, !15, i64 84}
!28 = !{!18, !19, i64 8}
!29 = !{!18, !19, i64 0}
!30 = !{!23, !17, i64 48}
!31 = !{!9, !9, i64 0}
!32 = !{!13, !9, i64 82}
!33 = !{!19, !19, i64 0}
!34 = distinct !{!34, !35}
!35 = !{!"llvm.loop.mustprogress"}
!36 = !{!37, !37, i64 0}
!37 = !{!"p1 _ZTS15discovered_devs", !17, i64 0}
!38 = !{!23, !17, i64 24}
!39 = distinct !{!39, !35}
!40 = !{!41, !41, i64 0}
!41 = !{!"p2 _ZTS13libusb_device", !17, i64 0}
!42 = distinct !{!42, !35}
!43 = distinct !{!43, !35}
!44 = !{!23, !17, i64 152}
!45 = !{!13, !9, i64 80}
!46 = !{!13, !9, i64 81}
!47 = !{!48, !48, i64 0}
!48 = !{!"p1 _ZTS24libusb_config_descriptor", !17, i64 0}
!49 = !{!50, !9, i64 4}
!50 = !{!"libusb_config_descriptor", !9, i64 0, !9, i64 1, !51, i64 2, !9, i64 4, !9, i64 5, !9, i64 6, !9, i64 7, !9, i64 8, !52, i64 16, !24, i64 24, !15, i64 32}
!51 = !{!"short", !9, i64 0}
!52 = !{!"p1 _ZTS16libusb_interface", !17, i64 0}
!53 = !{!50, !52, i64 16}
!54 = !{!55, !15, i64 8}
!55 = !{!"libusb_interface", !56, i64 0, !15, i64 8}
!56 = !{!"p1 _ZTS27libusb_interface_descriptor", !17, i64 0}
!57 = !{!55, !56, i64 0}
!58 = !{!59, !9, i64 4}
!59 = !{!"libusb_interface_descriptor", !9, i64 0, !9, i64 1, !9, i64 2, !9, i64 3, !9, i64 4, !9, i64 5, !9, i64 6, !9, i64 7, !9, i64 8, !60, i64 16, !24, i64 24, !15, i64 32}
!60 = !{!"p1 _ZTS26libusb_endpoint_descriptor", !17, i64 0}
!61 = !{!59, !60, i64 16}
!62 = distinct !{!62, !35}
!63 = !{!64, !9, i64 2}
!64 = !{!"libusb_endpoint_descriptor", !9, i64 0, !9, i64 1, !9, i64 2, !9, i64 3, !51, i64 4, !9, i64 6, !9, i64 7, !9, i64 8, !24, i64 16, !15, i64 24}
!65 = distinct !{!65, !35}
!66 = distinct !{!66, !35}
!67 = !{!64, !51, i64 4}
!68 = !{!64, !9, i64 3}
!69 = !{!70, !15, i64 336}
!70 = !{!"libusb_context", !15, i64 0, !15, i64 4, !9, i64 8, !18, i64 16, !14, i64 32, !18, i64 96, !14, i64 112, !18, i64 176, !14, i64 192, !18, i64 256, !14, i64 272, !15, i64 336, !14, i64 344, !17, i64 408, !17, i64 416, !17, i64 424, !14, i64 432, !15, i64 496, !14, i64 504, !71, i64 568}
!71 = !{!"_opaque_pthread_cond_t", !8, i64 0, !9, i64 8}
!72 = !{!15, !15, i64 0}
!73 = !{!23, !8, i64 208}
!74 = !{!75, !21, i64 88}
!75 = !{!"libusb_device_handle", !14, i64 0, !8, i64 64, !18, i64 72, !21, i64 88, !9, i64 96}
!76 = !{!75, !8, i64 64}
!77 = !{!23, !17, i64 32}
!78 = !{!79, !79, i64 0}
!79 = !{!"p1 _ZTS20libusb_device_handle", !17, i64 0}
!80 = !{!81, !51, i64 8}
!81 = !{!"libusb_device_descriptor", !9, i64 0, !9, i64 1, !51, i64 2, !9, i64 4, !9, i64 5, !9, i64 6, !9, i64 7, !51, i64 8, !51, i64 10, !51, i64 12, !9, i64 14, !9, i64 15, !9, i64 16, !9, i64 17}
!82 = !{!70, !19, i64 184}
!83 = !{!84, !19, i64 16}
!84 = !{!"usbi_transfer", !15, i64 0, !18, i64 8, !85, i64 24, !15, i64 40, !9, i64 44, !14, i64 48}
!85 = !{!"timeval", !8, i64 0, !15, i64 8}
!86 = !{!84, !9, i64 44}
!87 = distinct !{!87, !35}
!88 = !{!23, !17, i64 40}
!89 = !{!23, !17, i64 72}
!90 = !{!23, !17, i64 80}
!91 = !{!23, !17, i64 88}
!92 = !{!23, !17, i64 96}
!93 = !{!23, !17, i64 104}
!94 = !{!23, !17, i64 112}
!95 = !{!23, !17, i64 120}
!96 = !{!23, !17, i64 128}
!97 = !{!23, !17, i64 136}
!98 = !{!23, !17, i64 144}
!99 = !{!70, !15, i64 4}
!100 = !{!70, !15, i64 0}
!101 = !{!23, !17, i64 8}
!102 = !{!23, !17, i64 16}
!103 = !{!16, !16, i64 0}
!104 = !{!70, !19, i64 104}
!105 = !{!106, !106, i64 0}
!106 = !{!"p1 _ZTS7__sFILE", !17, i64 0}
!107 = !{!85, !8, i64 0}
!108 = !{!85, !15, i64 8}
