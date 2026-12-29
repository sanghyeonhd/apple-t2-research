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

; Function Attrs: noinline nounwind uwtable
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
  %11 = tail call ptr @realloc(ptr noundef nonnull %0, i64 noundef %10) #21
  %12 = icmp eq ptr %11, null
  br i1 %12, label %22, label %13

13:                                               ; preds = %7
  %14 = getelementptr inbounds i8, ptr %11, i64 8
  store i64 %8, ptr %14, align 8, !tbaa !11
  br label %15

15:                                               ; preds = %2, %13
  %16 = phi ptr [ %11, %13 ], [ %0, %2 ]
  %17 = tail call ptr @libusb_ref_device(ptr noundef %1)
  %18 = getelementptr inbounds i8, ptr %16, i64 16
  %19 = getelementptr inbounds [0 x ptr], ptr %18, i64 0, i64 %3
  store ptr %1, ptr %19, align 8, !tbaa !12
  %20 = load i64, ptr %16, align 8, !tbaa !6
  %21 = add i64 %20, 1
  store i64 %21, ptr %16, align 8, !tbaa !6
  br label %22

22:                                               ; preds = %15, %7
  %23 = phi ptr [ null, %7 ], [ %16, %15 ]
  ret ptr %23
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(i64 immarg, ptr nocapture) #1

; Function Attrs: noinline nounwind uwtable
define noundef ptr @libusb_ref_device(ptr noundef returned %0) local_unnamed_addr #0 {
  %2 = tail call i32 @pthread_mutex_lock(ptr noundef %0) #22
  %3 = getelementptr inbounds i8, ptr %0, i64 64
  %4 = load i32, ptr %3, align 8, !tbaa !14
  %5 = add nsw i32 %4, 1
  store i32 %5, ptr %3, align 8, !tbaa !14
  %6 = tail call i32 @pthread_mutex_unlock(ptr noundef %0) #22
  ret ptr %0
}

; Function Attrs: mustprogress nounwind willreturn allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite)
declare noalias noundef ptr @realloc(ptr allocptr nocapture noundef, i64 noundef) local_unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(i64 immarg, ptr nocapture) #1

; Function Attrs: noinline nounwind uwtable
define hidden noundef ptr @usbi_alloc_device(ptr noundef %0, i64 noundef %1) local_unnamed_addr #0 {
  %3 = load i64, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 200), align 8, !tbaa !19
  %4 = add i64 %3, 112
  %5 = tail call ptr @calloc(i64 noundef 1, i64 noundef %4) #23
  %6 = icmp eq ptr %5, null
  br i1 %6, label %22, label %7

7:                                                ; preds = %2
  %8 = tail call i32 @pthread_mutex_init(ptr noundef nonnull %5, ptr noundef null) #22
  %9 = icmp eq i32 %8, 0
  br i1 %9, label %11, label %10

10:                                               ; preds = %7
  tail call void @free(ptr noundef nonnull %5)
  br label %22

11:                                               ; preds = %7
  %12 = getelementptr inbounds i8, ptr %5, i64 72
  store ptr %0, ptr %12, align 8, !tbaa !21
  %13 = getelementptr inbounds i8, ptr %5, i64 64
  store i32 1, ptr %13, align 8, !tbaa !14
  %14 = getelementptr inbounds i8, ptr %5, i64 104
  store i64 %1, ptr %14, align 8, !tbaa !22
  %15 = getelementptr inbounds i8, ptr %5, i64 84
  store i32 0, ptr %15, align 4, !tbaa !23
  %16 = getelementptr inbounds i8, ptr %5, i64 112
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %16, i8 noundef 0, i64 noundef %3, i1 noundef false) #22
  %17 = getelementptr inbounds i8, ptr %0, i64 32
  %18 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %17) #22
  %19 = getelementptr inbounds i8, ptr %5, i64 88
  %20 = getelementptr inbounds i8, ptr %0, i64 16
  tail call fastcc void @list_add(ptr noundef nonnull %19, ptr noundef nonnull %20)
  %21 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %17) #22
  br label %22

22:                                               ; preds = %2, %11, %10
  %23 = phi ptr [ null, %10 ], [ %5, %11 ], [ null, %2 ]
  ret ptr %23
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @calloc(i64 noundef, i64 noundef) local_unnamed_addr #3

declare i32 @pthread_mutex_init(ptr noundef, ptr noundef) local_unnamed_addr #4

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr nocapture noundef) local_unnamed_addr #5

declare i32 @pthread_mutex_lock(ptr noundef) local_unnamed_addr #4

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(write, argmem: readwrite, inaccessiblemem: none) uwtable
define internal fastcc void @list_add(ptr noundef %0, ptr noundef %1) unnamed_addr #6 {
  %3 = getelementptr inbounds i8, ptr %1, i64 8
  %4 = load ptr, ptr %3, align 8, !tbaa !24
  %5 = getelementptr inbounds i8, ptr %0, i64 8
  store ptr %4, ptr %5, align 8, !tbaa !24
  store ptr %1, ptr %0, align 8, !tbaa !25
  store ptr %0, ptr %4, align 8, !tbaa !25
  store ptr %0, ptr %3, align 8, !tbaa !24
  ret void
}

declare i32 @pthread_mutex_unlock(ptr noundef) local_unnamed_addr #4

; Function Attrs: noinline nounwind uwtable
define hidden range(i32 -2147483648, 1) i32 @usbi_sanitize_device(ptr noundef %0) local_unnamed_addr #0 {
  %2 = alloca [18 x i8], align 16
  %3 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(i64 18, ptr nonnull %2) #22
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %3) #22
  %4 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 48), align 8, !tbaa !26
  %5 = call i32 %4(ptr noundef %0, ptr noundef nonnull %2, ptr noundef nonnull %3) #22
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
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %3) #22
  call void @llvm.lifetime.end.p0(i64 18, ptr nonnull %2) #22
  ret i32 %17
}

; Function Attrs: nofree noinline nounwind uwtable
define hidden void @usbi_log(ptr noundef %0, i32 noundef %1, ptr noundef %2, ptr nocapture noundef readonly %3, ...) local_unnamed_addr #7 {
  %5 = alloca [1 x %struct.__va_list_tag], align 16
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %5) #22
  call void @llvm.va_start.p0(ptr nonnull %5)
  call void @usbi_log_v(ptr noundef %0, i32 noundef %1, ptr noundef %2, ptr noundef %3, ptr noundef nonnull %5)
  call void @llvm.va_end.p0(ptr nonnull %5)
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %5) #22
  ret void
}

; Function Attrs: noinline nounwind uwtable
define hidden ptr @usbi_get_device_by_session_id(ptr noundef %0, i64 noundef %1) local_unnamed_addr #0 {
  %3 = getelementptr inbounds i8, ptr %0, i64 32
  %4 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %3) #22
  %5 = getelementptr inbounds i8, ptr %0, i64 16
  %6 = getelementptr inbounds i8, ptr %0, i64 24
  %7 = load ptr, ptr %6, align 8, !tbaa !12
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
  %20 = load ptr, ptr %19, align 8, !tbaa !12
  %21 = ptrtoint ptr %20 to i64
  %22 = add i64 %21, -88
  %23 = inttoptr i64 %22 to ptr
  %24 = getelementptr inbounds i8, ptr %23, i64 88
  %25 = icmp eq ptr %24, %5
  br i1 %25, label %26, label %13, !llvm.loop !29

26:                                               ; preds = %18, %13, %2
  %27 = phi ptr [ null, %2 ], [ %14, %13 ], [ null, %18 ]
  %28 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %3) #22
  ret ptr %27
}

; Function Attrs: noinline nounwind uwtable
define i64 @libusb_get_device_list(ptr noundef %0, ptr nocapture noundef writeonly %1) local_unnamed_addr #0 {
  %3 = alloca ptr, align 8
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %3) #22
  %4 = tail call fastcc ptr @discovered_devs_alloc()
  store ptr %4, ptr %3, align 8, !tbaa !12
  %5 = icmp eq ptr %4, null
  br i1 %5, label %39, label %6

6:                                                ; preds = %2
  %7 = icmp eq ptr %0, null
  %8 = load ptr, ptr @usbi_default_context, align 8
  %9 = select i1 %7, ptr %8, ptr %0
  %10 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 24), align 8, !tbaa !31
  %11 = call i32 %10(ptr noundef %9, ptr noundef nonnull %3) #22
  %12 = icmp slt i32 %11, 0
  br i1 %12, label %13, label %15

13:                                               ; preds = %6
  %14 = sext i32 %11 to i64
  br label %36

15:                                               ; preds = %6
  %16 = load ptr, ptr %3, align 8, !tbaa !12
  %17 = load i64, ptr %16, align 8, !tbaa !6
  %18 = shl i64 %17, 3
  %19 = add i64 %18, 8
  %20 = call ptr @malloc(i64 noundef %19) #24
  %21 = icmp eq ptr %20, null
  br i1 %21, label %36, label %22

22:                                               ; preds = %15
  %23 = getelementptr inbounds ptr, ptr %20, i64 %17
  store ptr null, ptr %23, align 8, !tbaa !12
  %24 = icmp sgt i64 %17, 0
  br i1 %24, label %25, label %35

25:                                               ; preds = %22, %25
  %26 = phi i64 [ %33, %25 ], [ 0, %22 ]
  %27 = load ptr, ptr %3, align 8, !tbaa !12
  %28 = getelementptr inbounds i8, ptr %27, i64 16
  %29 = getelementptr inbounds [0 x ptr], ptr %28, i64 0, i64 %26
  %30 = load ptr, ptr %29, align 8, !tbaa !12
  %31 = call ptr @libusb_ref_device(ptr noundef %30)
  %32 = getelementptr inbounds ptr, ptr %20, i64 %26
  store ptr %30, ptr %32, align 8, !tbaa !12
  %33 = add nuw nsw i64 %26, 1
  %34 = icmp eq i64 %33, %17
  br i1 %34, label %35, label %25, !llvm.loop !32

35:                                               ; preds = %25, %22
  store ptr %20, ptr %1, align 8, !tbaa !12
  br label %36

36:                                               ; preds = %15, %35, %13
  %37 = phi i64 [ %14, %13 ], [ %17, %35 ], [ -11, %15 ]
  %38 = load ptr, ptr %3, align 8, !tbaa !12
  call fastcc void @discovered_devs_free(ptr noundef %38)
  br label %39

39:                                               ; preds = %2, %36
  %40 = phi i64 [ %37, %36 ], [ -11, %2 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3) #22
  ret i64 %40
}

; Function Attrs: mustprogress nofree noinline nounwind willreturn memory(write, argmem: none, inaccessiblemem: readwrite) uwtable
define internal fastcc noalias noundef ptr @discovered_devs_alloc() unnamed_addr #8 {
  %1 = tail call dereferenceable_or_null(80) ptr @malloc(i64 noundef 80) #24
  %2 = icmp eq ptr %1, null
  br i1 %2, label %5, label %3

3:                                                ; preds = %0
  store i64 0, ptr %1, align 8, !tbaa !6
  %4 = getelementptr inbounds i8, ptr %1, i64 8
  store i64 8, ptr %4, align 8, !tbaa !11
  br label %5

5:                                                ; preds = %3, %0
  ret ptr %1
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #9

; Function Attrs: noinline nounwind uwtable
define internal fastcc void @discovered_devs_free(ptr nocapture noundef %0) unnamed_addr #0 {
  %2 = load i64, ptr %0, align 8, !tbaa !6
  %3 = icmp eq i64 %2, 0
  br i1 %3, label %13, label %4

4:                                                ; preds = %1
  %5 = getelementptr inbounds i8, ptr %0, i64 16
  br label %6

6:                                                ; preds = %4, %6
  %7 = phi i64 [ 0, %4 ], [ %10, %6 ]
  %8 = getelementptr inbounds [0 x ptr], ptr %5, i64 0, i64 %7
  %9 = load ptr, ptr %8, align 8, !tbaa !12
  tail call void @libusb_unref_device(ptr noundef %9)
  %10 = add nuw i64 %7, 1
  %11 = load i64, ptr %0, align 8, !tbaa !6
  %12 = icmp ult i64 %10, %11
  br i1 %12, label %6, label %13, !llvm.loop !33

13:                                               ; preds = %6, %1
  tail call void @free(ptr noundef nonnull %0)
  ret void
}

; Function Attrs: noinline nounwind uwtable
define void @libusb_free_device_list(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = icmp eq ptr %0, null
  br i1 %3, label %17, label %4

4:                                                ; preds = %2
  %5 = icmp eq i32 %1, 0
  br i1 %5, label %16, label %6

6:                                                ; preds = %4
  %7 = load ptr, ptr %0, align 8, !tbaa !12
  %8 = icmp eq ptr %7, null
  br i1 %8, label %16, label %9

9:                                                ; preds = %6, %9
  %10 = phi i64 [ %12, %9 ], [ 0, %6 ]
  %11 = phi ptr [ %14, %9 ], [ %7, %6 ]
  %12 = add nuw nsw i64 %10, 1
  tail call void @libusb_unref_device(ptr noundef nonnull %11)
  %13 = getelementptr inbounds ptr, ptr %0, i64 %12
  %14 = load ptr, ptr %13, align 8, !tbaa !12
  %15 = icmp eq ptr %14, null
  br i1 %15, label %16, label %9, !llvm.loop !34

16:                                               ; preds = %9, %6, %4
  tail call void @free(ptr noundef nonnull %0)
  br label %17

17:                                               ; preds = %2, %16
  ret void
}

; Function Attrs: noinline nounwind uwtable
define void @libusb_unref_device(ptr noundef %0) local_unnamed_addr #0 {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %24, label %3

3:                                                ; preds = %1
  %4 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %0) #22
  %5 = getelementptr inbounds i8, ptr %0, i64 64
  %6 = load i32, ptr %5, align 8, !tbaa !14
  %7 = add nsw i32 %6, -1
  store i32 %7, ptr %5, align 8, !tbaa !14
  %8 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %0) #22
  %9 = icmp eq i32 %7, 0
  br i1 %9, label %10, label %24

10:                                               ; preds = %3
  %11 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 152), align 8, !tbaa !35
  %12 = icmp eq ptr %11, null
  br i1 %12, label %14, label %13

13:                                               ; preds = %10
  tail call void %11(ptr noundef nonnull %0) #22
  br label %14

14:                                               ; preds = %13, %10
  %15 = getelementptr inbounds i8, ptr %0, i64 72
  %16 = load ptr, ptr %15, align 8, !tbaa !21
  %17 = getelementptr inbounds i8, ptr %16, i64 32
  %18 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %17) #22
  %19 = getelementptr inbounds i8, ptr %0, i64 88
  tail call fastcc void @list_del(ptr noundef nonnull %19)
  %20 = load ptr, ptr %15, align 8, !tbaa !21
  %21 = getelementptr inbounds i8, ptr %20, i64 32
  %22 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %21) #22
  %23 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %0) #22
  tail call void @free(ptr noundef nonnull %0)
  br label %24

24:                                               ; preds = %3, %14, %1
  ret void
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define zeroext i8 @libusb_get_bus_number(ptr nocapture noundef readonly %0) local_unnamed_addr #10 {
  %2 = getelementptr inbounds i8, ptr %0, i64 80
  %3 = load i8, ptr %2, align 8, !tbaa !36
  ret i8 %3
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define zeroext i8 @libusb_get_device_address(ptr nocapture noundef readonly %0) local_unnamed_addr #10 {
  %2 = getelementptr inbounds i8, ptr %0, i64 81
  %3 = load i8, ptr %2, align 1, !tbaa !37
  ret i8 %3
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define i32 @libusb_get_device_speed(ptr nocapture noundef readonly %0) local_unnamed_addr #10 {
  %2 = getelementptr inbounds i8, ptr %0, i64 84
  %3 = load i32, ptr %2, align 4, !tbaa !23
  ret i32 %3
}

; Function Attrs: noinline nounwind uwtable
define range(i32 -99, 65536) i32 @libusb_get_max_packet_size(ptr noundef %0, i8 noundef zeroext %1) local_unnamed_addr #0 {
  %3 = alloca ptr, align 8
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %3) #22
  %4 = call i32 @libusb_get_active_config_descriptor(ptr noundef %0, ptr noundef nonnull %3) #22
  %5 = icmp slt i32 %4, 0
  br i1 %5, label %6, label %9

6:                                                ; preds = %2
  %7 = getelementptr inbounds i8, ptr %0, i64 72
  %8 = load ptr, ptr %7, align 8, !tbaa !21
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %8, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_max_packet_size, ptr noundef nonnull @.str.2)
  br label %17

9:                                                ; preds = %2
  %10 = load ptr, ptr %3, align 8, !tbaa !12
  %11 = call fastcc ptr @find_endpoint(ptr noundef %10, i8 noundef zeroext %1)
  %12 = icmp eq ptr %11, null
  br i1 %12, label %17, label %13

13:                                               ; preds = %9
  %14 = getelementptr inbounds i8, ptr %11, i64 4
  %15 = load i16, ptr %14, align 4, !tbaa !38
  %16 = zext i16 %15 to i32
  call void @libusb_free_config_descriptor(ptr noundef %10) #22
  br label %17

17:                                               ; preds = %9, %13, %6
  %18 = phi i32 [ -99, %6 ], [ %16, %13 ], [ -5, %9 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3) #22
  ret i32 %18
}

declare i32 @libusb_get_active_config_descriptor(ptr noundef, ptr noundef) local_unnamed_addr #4

; Function Attrs: nofree noinline norecurse nosync nounwind memory(read, inaccessiblemem: none) uwtable
define internal fastcc ptr @find_endpoint(ptr nocapture noundef readonly %0, i8 noundef zeroext %1) unnamed_addr #11 {
  %3 = getelementptr inbounds i8, ptr %0, i64 4
  %4 = load i8, ptr %3, align 4, !tbaa !41
  %5 = icmp eq i8 %4, 0
  br i1 %5, label %44, label %6

6:                                                ; preds = %2
  %7 = getelementptr inbounds i8, ptr %0, i64 16
  %8 = load ptr, ptr %7, align 8, !tbaa !43
  %9 = zext i8 %4 to i64
  br label %10

10:                                               ; preds = %6, %41
  %11 = phi i64 [ 0, %6 ], [ %42, %41 ]
  %12 = getelementptr inbounds %struct.libusb_interface, ptr %8, i64 %11
  %13 = getelementptr inbounds i8, ptr %12, i64 8
  %14 = load i32, ptr %13, align 8, !tbaa !44
  %15 = icmp sgt i32 %14, 0
  br i1 %15, label %16, label %41

16:                                               ; preds = %10
  %17 = load ptr, ptr %12, align 8, !tbaa !46
  %18 = zext nneg i32 %14 to i64
  br label %19

19:                                               ; preds = %16, %38
  %20 = phi i64 [ 0, %16 ], [ %39, %38 ]
  %21 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %17, i64 %20
  %22 = getelementptr inbounds i8, ptr %21, i64 4
  %23 = load i8, ptr %22, align 4, !tbaa !47
  %24 = icmp eq i8 %23, 0
  br i1 %24, label %38, label %25

25:                                               ; preds = %19
  %26 = getelementptr inbounds i8, ptr %21, i64 16
  %27 = load ptr, ptr %26, align 8, !tbaa !49
  %28 = zext i8 %23 to i64
  br label %32

29:                                               ; preds = %32
  %30 = add nuw nsw i64 %33, 1
  %31 = icmp eq i64 %30, %28
  br i1 %31, label %38, label %32, !llvm.loop !50

32:                                               ; preds = %25, %29
  %33 = phi i64 [ 0, %25 ], [ %30, %29 ]
  %34 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %27, i64 %33
  %35 = getelementptr inbounds i8, ptr %34, i64 2
  %36 = load i8, ptr %35, align 2, !tbaa !51
  %37 = icmp eq i8 %36, %1
  br i1 %37, label %44, label %29

38:                                               ; preds = %29, %19
  %39 = add nuw nsw i64 %20, 1
  %40 = icmp eq i64 %39, %18
  br i1 %40, label %41, label %19, !llvm.loop !52

41:                                               ; preds = %38, %10
  %42 = add nuw nsw i64 %11, 1
  %43 = icmp eq i64 %42, %9
  br i1 %43, label %44, label %10, !llvm.loop !53

44:                                               ; preds = %41, %32, %2
  %45 = phi ptr [ null, %2 ], [ %34, %32 ], [ null, %41 ]
  ret ptr %45
}

declare void @libusb_free_config_descriptor(ptr noundef) local_unnamed_addr #4

; Function Attrs: noinline nounwind uwtable
define range(i32 -99, 8189) i32 @libusb_get_max_iso_packet_size(ptr noundef %0, i8 noundef zeroext %1) local_unnamed_addr #0 {
  %3 = alloca ptr, align 8
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %3) #22
  %4 = call i32 @libusb_get_active_config_descriptor(ptr noundef %0, ptr noundef nonnull %3) #22
  %5 = icmp slt i32 %4, 0
  br i1 %5, label %6, label %9

6:                                                ; preds = %2
  %7 = getelementptr inbounds i8, ptr %0, i64 72
  %8 = load ptr, ptr %7, align 8, !tbaa !21
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %8, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_max_iso_packet_size, ptr noundef nonnull @.str.2)
  br label %27

9:                                                ; preds = %2
  %10 = load ptr, ptr %3, align 8, !tbaa !12
  %11 = call fastcc ptr @find_endpoint(ptr noundef %10, i8 noundef zeroext %1)
  %12 = icmp eq ptr %11, null
  br i1 %12, label %27, label %13

13:                                               ; preds = %9
  %14 = getelementptr inbounds i8, ptr %11, i64 4
  %15 = load i16, ptr %14, align 4, !tbaa !38
  %16 = getelementptr inbounds i8, ptr %11, i64 3
  %17 = load i8, ptr %16, align 1, !tbaa !54
  call void @libusb_free_config_descriptor(ptr noundef %10) #22
  %18 = zext i16 %15 to i32
  %19 = and i32 %18, 2047
  %20 = and i8 %17, 1
  %21 = icmp eq i8 %20, 0
  %22 = lshr i32 %18, 11
  %23 = and i32 %22, 3
  %24 = add nuw nsw i32 %23, 1
  %25 = select i1 %21, i32 1, i32 %24
  %26 = mul nuw nsw i32 %25, %19
  br label %27

27:                                               ; preds = %9, %13, %6
  %28 = phi i32 [ -99, %6 ], [ %26, %13 ], [ -5, %9 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3) #22
  ret i32 %28
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(write, argmem: readwrite, inaccessiblemem: none) uwtable
define internal fastcc void @list_del(ptr nocapture noundef readonly %0) unnamed_addr #6 {
  %2 = load ptr, ptr %0, align 8, !tbaa !25
  %3 = getelementptr inbounds i8, ptr %0, i64 8
  %4 = load ptr, ptr %3, align 8, !tbaa !24
  store ptr %2, ptr %4, align 8, !tbaa !25
  %5 = getelementptr inbounds i8, ptr %2, i64 8
  store ptr %4, ptr %5, align 8, !tbaa !24
  ret void
}

declare i32 @pthread_mutex_destroy(ptr noundef) local_unnamed_addr #4

; Function Attrs: noinline nounwind uwtable
define hidden void @usbi_fd_notification(ptr noundef %0) local_unnamed_addr #0 {
  %2 = alloca i8, align 1
  call void @llvm.lifetime.start.p0(i64 1, ptr nonnull %2) #22
  store i8 1, ptr %2, align 1, !tbaa !27
  %3 = icmp eq ptr %0, null
  br i1 %3, label %31, label %4

4:                                                ; preds = %1
  %5 = getelementptr inbounds i8, ptr %0, i64 344
  %6 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %5) #22
  %7 = getelementptr inbounds i8, ptr %0, i64 336
  %8 = load i32, ptr %7, align 8, !tbaa !55
  %9 = add i32 %8, 1
  store i32 %9, ptr %7, align 8, !tbaa !55
  %10 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %5) #22
  %11 = getelementptr inbounds i8, ptr %0, i64 12
  %12 = load i32, ptr %11, align 4, !tbaa !58
  %13 = call i64 @"\01_write"(i32 noundef %12, ptr noundef nonnull %2, i64 noundef 1) #22
  %14 = icmp slt i64 %13, 1
  br i1 %14, label %15, label %20

15:                                               ; preds = %4
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef nonnull %0, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.usbi_fd_notification, ptr noundef nonnull @.str.3)
  %16 = call i32 @pthread_mutex_lock(ptr noundef nonnull %5) #22
  %17 = load i32, ptr %7, align 8, !tbaa !55
  %18 = add i32 %17, -1
  store i32 %18, ptr %7, align 8, !tbaa !55
  %19 = call i32 @pthread_mutex_unlock(ptr noundef nonnull %5) #22
  br label %31

20:                                               ; preds = %4
  %21 = getelementptr inbounds i8, ptr %0, i64 8
  call void @libusb_lock_events(ptr noundef nonnull %0) #22
  %22 = load i32, ptr %21, align 8, !tbaa !58
  %23 = call i64 @"\01_read"(i32 noundef %22, ptr noundef nonnull %2, i64 noundef 1) #22
  %24 = icmp slt i64 %23, 1
  br i1 %24, label %25, label %26

25:                                               ; preds = %20
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef nonnull %0, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.usbi_fd_notification, ptr noundef nonnull @.str.4)
  br label %26

26:                                               ; preds = %25, %20
  %27 = call i32 @pthread_mutex_lock(ptr noundef nonnull %5) #22
  %28 = load i32, ptr %7, align 8, !tbaa !55
  %29 = add i32 %28, -1
  store i32 %29, ptr %7, align 8, !tbaa !55
  %30 = call i32 @pthread_mutex_unlock(ptr noundef nonnull %5) #22
  call void @libusb_unlock_events(ptr noundef nonnull %0) #22
  br label %31

31:                                               ; preds = %1, %26, %15
  call void @llvm.lifetime.end.p0(i64 1, ptr nonnull %2) #22
  ret void
}

declare i64 @"\01_write"(i32 noundef, ptr noundef, i64 noundef) local_unnamed_addr #4

declare void @libusb_lock_events(ptr noundef) local_unnamed_addr #4

declare i64 @"\01_read"(i32 noundef, ptr noundef, i64 noundef) local_unnamed_addr #4

declare void @libusb_unlock_events(ptr noundef) local_unnamed_addr #4

; Function Attrs: noinline nounwind uwtable
define range(i32 -2147483648, 1) i32 @libusb_open(ptr noundef %0, ptr nocapture noundef writeonly %1) local_unnamed_addr #0 {
  %3 = getelementptr inbounds i8, ptr %0, i64 72
  %4 = load ptr, ptr %3, align 8, !tbaa !21
  %5 = load i64, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 208), align 8, !tbaa !59
  %6 = add i64 %5, 96
  %7 = tail call ptr @malloc(i64 noundef %6) #24
  %8 = icmp eq ptr %7, null
  br i1 %8, label %29, label %9

9:                                                ; preds = %2
  %10 = tail call i32 @pthread_mutex_init(ptr noundef nonnull %7, ptr noundef null) #22
  %11 = icmp eq i32 %10, 0
  br i1 %11, label %13, label %12

12:                                               ; preds = %9
  tail call void @free(ptr noundef nonnull %7)
  br label %29

13:                                               ; preds = %9
  %14 = tail call ptr @libusb_ref_device(ptr noundef nonnull %0)
  %15 = getelementptr inbounds i8, ptr %7, i64 88
  store ptr %0, ptr %15, align 8, !tbaa !60
  %16 = getelementptr inbounds i8, ptr %7, i64 64
  store i64 0, ptr %16, align 8, !tbaa !62
  %17 = getelementptr inbounds i8, ptr %7, i64 96
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %17, i8 noundef 0, i64 noundef %5, i1 noundef false) #22
  %18 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 32), align 8, !tbaa !63
  %19 = tail call i32 %18(ptr noundef nonnull %7) #22
  %20 = icmp slt i32 %19, 0
  br i1 %20, label %21, label %23

21:                                               ; preds = %13
  tail call void @libusb_unref_device(ptr noundef nonnull %0)
  %22 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %7) #22
  tail call void @free(ptr noundef nonnull %7)
  br label %29

23:                                               ; preds = %13
  %24 = getelementptr inbounds i8, ptr %4, i64 112
  %25 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %24) #22
  %26 = getelementptr inbounds i8, ptr %7, i64 72
  %27 = getelementptr inbounds i8, ptr %4, i64 96
  tail call fastcc void @list_add(ptr noundef nonnull %26, ptr noundef nonnull %27)
  %28 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %24) #22
  store ptr %7, ptr %1, align 8, !tbaa !12
  tail call void @usbi_fd_notification(ptr noundef %4)
  br label %29

29:                                               ; preds = %2, %23, %21, %12
  %30 = phi i32 [ -99, %12 ], [ %19, %21 ], [ 0, %23 ], [ -11, %2 ]
  ret i32 %30
}

; Function Attrs: noinline nounwind uwtable
define ptr @libusb_open_device_with_vid_pid(ptr noundef %0, i16 noundef zeroext %1, i16 noundef zeroext %2) local_unnamed_addr #0 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca %struct.libusb_device_descriptor, align 2
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %4) #22
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %5) #22
  store ptr null, ptr %5, align 8, !tbaa !12
  %7 = call i64 @libusb_get_device_list(ptr noundef %0, ptr noundef nonnull %4)
  %8 = icmp slt i64 %7, 0
  br i1 %8, label %41, label %9

9:                                                ; preds = %3
  %10 = load ptr, ptr %4, align 8, !tbaa !12
  %11 = load ptr, ptr %10, align 8, !tbaa !12
  %12 = icmp eq ptr %11, null
  br i1 %12, label %38, label %13

13:                                               ; preds = %9
  %14 = getelementptr inbounds i8, ptr %6, i64 8
  %15 = getelementptr inbounds i8, ptr %6, i64 10
  br label %16

16:                                               ; preds = %13, %28
  %17 = phi ptr [ %11, %13 ], [ %31, %28 ]
  %18 = phi i64 [ 1, %13 ], [ %29, %28 ]
  call void @llvm.lifetime.start.p0(i64 18, ptr nonnull %6) #22
  %19 = call i32 @libusb_get_device_descriptor(ptr noundef nonnull %17, ptr noundef nonnull %6) #22
  %20 = icmp slt i32 %19, 0
  br i1 %20, label %21, label %22

21:                                               ; preds = %16
  call void @llvm.lifetime.end.p0(i64 18, ptr nonnull %6) #22
  br label %38

22:                                               ; preds = %16
  %23 = load i16, ptr %14, align 2, !tbaa !64
  %24 = icmp eq i16 %23, %1
  %25 = load i16, ptr %15, align 2
  %26 = icmp eq i16 %25, %2
  %27 = select i1 %24, i1 %26, i1 false
  call void @llvm.lifetime.end.p0(i64 18, ptr nonnull %6) #22
  br i1 %27, label %33, label %28

28:                                               ; preds = %22
  %29 = add i64 %18, 1
  %30 = getelementptr inbounds ptr, ptr %10, i64 %18
  %31 = load ptr, ptr %30, align 8, !tbaa !12
  %32 = icmp eq ptr %31, null
  br i1 %32, label %38, label %16

33:                                               ; preds = %22
  %34 = call i32 @libusb_open(ptr noundef nonnull %17, ptr noundef nonnull %5)
  %35 = icmp slt i32 %34, 0
  %36 = load ptr, ptr %5, align 8
  %37 = select i1 %35, ptr null, ptr %36
  br label %38

38:                                               ; preds = %28, %33, %9, %21
  %39 = phi ptr [ null, %21 ], [ null, %9 ], [ %37, %33 ], [ null, %28 ]
  %40 = load ptr, ptr %4, align 8, !tbaa !12
  call void @libusb_free_device_list(ptr noundef %40, i32 noundef 1)
  br label %41

41:                                               ; preds = %3, %38
  %42 = phi ptr [ %39, %38 ], [ null, %3 ]
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %5) #22
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %4) #22
  ret ptr %42
}

declare i32 @libusb_get_device_descriptor(ptr noundef, ptr noundef) local_unnamed_addr #4

; Function Attrs: noinline nounwind uwtable
define void @libusb_close(ptr noundef %0) local_unnamed_addr #0 {
  %2 = alloca i8, align 1
  call void @llvm.lifetime.start.p0(i64 1, ptr nonnull %2) #22
  store i8 1, ptr %2, align 1, !tbaa !27
  %3 = icmp eq ptr %0, null
  br i1 %3, label %35, label %4

4:                                                ; preds = %1
  %5 = getelementptr inbounds i8, ptr %0, i64 88
  %6 = load ptr, ptr %5, align 8, !tbaa !60
  %7 = getelementptr inbounds i8, ptr %6, i64 72
  %8 = load ptr, ptr %7, align 8, !tbaa !21
  %9 = getelementptr inbounds i8, ptr %8, i64 344
  %10 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %9) #22
  %11 = getelementptr inbounds i8, ptr %8, i64 336
  %12 = load i32, ptr %11, align 8, !tbaa !55
  %13 = add i32 %12, 1
  store i32 %13, ptr %11, align 8, !tbaa !55
  %14 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %9) #22
  %15 = getelementptr inbounds i8, ptr %8, i64 12
  %16 = load i32, ptr %15, align 4, !tbaa !58
  %17 = call i64 @"\01_write"(i32 noundef %16, ptr noundef nonnull %2, i64 noundef 1) #22
  %18 = icmp slt i64 %17, 1
  br i1 %18, label %19, label %24

19:                                               ; preds = %4
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef nonnull %8, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_close, ptr noundef nonnull @.str.5)
  call fastcc void @do_close(ptr noundef nonnull %8, ptr noundef nonnull %0)
  %20 = call i32 @pthread_mutex_lock(ptr noundef nonnull %9) #22
  %21 = load i32, ptr %11, align 8, !tbaa !55
  %22 = add i32 %21, -1
  store i32 %22, ptr %11, align 8, !tbaa !55
  %23 = call i32 @pthread_mutex_unlock(ptr noundef nonnull %9) #22
  br label %35

24:                                               ; preds = %4
  %25 = getelementptr inbounds i8, ptr %8, i64 8
  call void @libusb_lock_events(ptr noundef nonnull %8) #22
  %26 = load i32, ptr %25, align 8, !tbaa !58
  %27 = call i64 @"\01_read"(i32 noundef %26, ptr noundef nonnull %2, i64 noundef 1) #22
  %28 = icmp slt i64 %27, 1
  br i1 %28, label %29, label %30

29:                                               ; preds = %24
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef nonnull %8, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_close, ptr noundef nonnull @.str.6)
  br label %30

30:                                               ; preds = %29, %24
  call fastcc void @do_close(ptr noundef nonnull %8, ptr noundef nonnull %0)
  %31 = call i32 @pthread_mutex_lock(ptr noundef nonnull %9) #22
  %32 = load i32, ptr %11, align 8, !tbaa !55
  %33 = add i32 %32, -1
  store i32 %33, ptr %11, align 8, !tbaa !55
  %34 = call i32 @pthread_mutex_unlock(ptr noundef nonnull %9) #22
  call void @libusb_unlock_events(ptr noundef nonnull %8) #22
  br label %35

35:                                               ; preds = %1, %30, %19
  call void @llvm.lifetime.end.p0(i64 1, ptr nonnull %2) #22
  ret void
}

; Function Attrs: noinline nounwind uwtable
define internal fastcc void @do_close(ptr noundef %0, ptr noundef %1) unnamed_addr #0 {
  tail call void @libusb_lock_events(ptr noundef %0) #22
  %3 = getelementptr inbounds i8, ptr %0, i64 192
  %4 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %3) #22
  %5 = getelementptr inbounds i8, ptr %0, i64 176
  %6 = getelementptr inbounds i8, ptr %0, i64 184
  %7 = load ptr, ptr %6, align 8, !tbaa !66
  %8 = ptrtoint ptr %7 to i64
  %9 = add i64 %8, -8
  %10 = inttoptr i64 %9 to ptr
  %11 = getelementptr inbounds i8, ptr %10, i64 8
  %12 = icmp eq ptr %11, %5
  br i1 %12, label %42, label %13

13:                                               ; preds = %2, %36
  %14 = phi ptr [ %40, %36 ], [ %11, %2 ]
  %15 = phi ptr [ %39, %36 ], [ %10, %2 ]
  %16 = getelementptr inbounds i8, ptr %15, i64 16
  %17 = load ptr, ptr %16, align 8, !tbaa !67
  %18 = getelementptr inbounds i8, ptr %15, i64 112
  %19 = load ptr, ptr %18, align 8, !tbaa !12
  %20 = icmp eq ptr %19, %1
  br i1 %20, label %21, label %36

21:                                               ; preds = %13
  %22 = getelementptr inbounds i8, ptr %15, i64 44
  %23 = load i8, ptr %22, align 4, !tbaa !70
  %24 = and i8 %23, 8
  %25 = icmp eq i8 %24, 0
  br i1 %25, label %26, label %32

26:                                               ; preds = %21
  tail call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.do_close, ptr noundef nonnull @.str.32)
  %27 = load i8, ptr %22, align 4, !tbaa !70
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
  %34 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %33) #22
  tail call fastcc void @list_del(ptr noundef nonnull %14)
  store ptr null, ptr %18, align 8, !tbaa !12
  %35 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %33) #22
  br label %36

36:                                               ; preds = %13, %32
  %37 = ptrtoint ptr %17 to i64
  %38 = add i64 %37, -8
  %39 = inttoptr i64 %38 to ptr
  %40 = getelementptr inbounds i8, ptr %39, i64 8
  %41 = icmp eq ptr %40, %5
  br i1 %41, label %42, label %13, !llvm.loop !71

42:                                               ; preds = %36, %2
  %43 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %3) #22
  tail call void @libusb_unlock_events(ptr noundef %0) #22
  %44 = getelementptr inbounds i8, ptr %0, i64 112
  %45 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull %44) #22
  %46 = getelementptr inbounds i8, ptr %1, i64 72
  tail call fastcc void @list_del(ptr noundef nonnull %46)
  %47 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %44) #22
  %48 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 40), align 8, !tbaa !72
  tail call void %48(ptr noundef %1) #22
  %49 = getelementptr inbounds i8, ptr %1, i64 88
  %50 = load ptr, ptr %49, align 8, !tbaa !60
  tail call void @libusb_unref_device(ptr noundef %50)
  %51 = tail call i32 @pthread_mutex_destroy(ptr noundef %1) #22
  tail call void @free(ptr noundef %1)
  ret void
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define ptr @libusb_get_device(ptr nocapture noundef readonly %0) local_unnamed_addr #10 {
  %2 = getelementptr inbounds i8, ptr %0, i64 88
  %3 = load ptr, ptr %2, align 8, !tbaa !60
  ret ptr %3
}

; Function Attrs: noinline nounwind uwtable
define i32 @libusb_get_configuration(ptr noundef %0, ptr noundef %1) local_unnamed_addr #0 {
  %3 = alloca i8, align 1
  %4 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 72), align 8, !tbaa !73
  %5 = icmp eq ptr %4, null
  br i1 %5, label %9, label %6

6:                                                ; preds = %2
  %7 = tail call i32 %4(ptr noundef %0, ptr noundef %1) #22
  %8 = icmp eq i32 %7, -12
  br i1 %8, label %9, label %21

9:                                                ; preds = %2, %6
  call void @llvm.lifetime.start.p0(i64 1, ptr nonnull %3) #22
  store i8 0, ptr %3, align 1, !tbaa !27
  %10 = call i32 @libusb_control_transfer(ptr noundef %0, i8 noundef zeroext -128, i8 noundef zeroext 8, i16 noundef zeroext 0, i16 noundef zeroext 0, ptr noundef nonnull %3, i16 noundef zeroext 1, i32 noundef 1000) #22
  switch i32 %10, label %19 [
    i32 0, label %11
    i32 1, label %16
  ]

11:                                               ; preds = %9
  %12 = getelementptr inbounds i8, ptr %0, i64 88
  %13 = load ptr, ptr %12, align 8, !tbaa !60
  %14 = getelementptr inbounds i8, ptr %13, i64 72
  %15 = load ptr, ptr %14, align 8, !tbaa !21
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %15, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_configuration, ptr noundef nonnull @.str.7)
  br label %19

16:                                               ; preds = %9
  %17 = load i8, ptr %3, align 1, !tbaa !27
  %18 = zext i8 %17 to i32
  store i32 %18, ptr %1, align 4, !tbaa !58
  br label %19

19:                                               ; preds = %9, %16, %11
  %20 = phi i32 [ -1, %11 ], [ 0, %16 ], [ %10, %9 ]
  call void @llvm.lifetime.end.p0(i64 1, ptr nonnull %3) #22
  br label %21

21:                                               ; preds = %19, %6
  %22 = phi i32 [ %20, %19 ], [ %7, %6 ]
  ret i32 %22
}

declare i32 @libusb_control_transfer(ptr noundef, i8 noundef zeroext, i8 noundef zeroext, i16 noundef zeroext, i16 noundef zeroext, ptr noundef, i16 noundef zeroext, i32 noundef) local_unnamed_addr #4

; Function Attrs: noinline nounwind uwtable
define i32 @libusb_set_configuration(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 80), align 8, !tbaa !74
  %4 = tail call i32 %3(ptr noundef %0, i32 noundef %1) #22
  ret i32 %4
}

; Function Attrs: noinline nounwind uwtable
define i32 @libusb_claim_interface(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = icmp sgt i32 %1, 31
  br i1 %3, label %22, label %4

4:                                                ; preds = %2
  %5 = tail call i32 @pthread_mutex_lock(ptr noundef %0) #22
  %6 = getelementptr inbounds i8, ptr %0, i64 64
  %7 = load i64, ptr %6, align 8, !tbaa !62
  %8 = shl nuw i32 1, %1
  %9 = sext i32 %8 to i64
  %10 = and i64 %7, %9
  %11 = icmp eq i64 %10, 0
  br i1 %11, label %12, label %19

12:                                               ; preds = %4
  %13 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 88), align 8, !tbaa !75
  %14 = tail call i32 %13(ptr noundef nonnull %0, i32 noundef %1) #22
  %15 = icmp eq i32 %14, 0
  br i1 %15, label %16, label %19

16:                                               ; preds = %12
  %17 = load i64, ptr %6, align 8, !tbaa !62
  %18 = or i64 %17, %9
  store i64 %18, ptr %6, align 8, !tbaa !62
  br label %19

19:                                               ; preds = %12, %16, %4
  %20 = phi i32 [ 0, %4 ], [ 0, %16 ], [ %14, %12 ]
  %21 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %0) #22
  br label %22

22:                                               ; preds = %2, %19
  %23 = phi i32 [ %20, %19 ], [ -2, %2 ]
  ret i32 %23
}

; Function Attrs: noinline nounwind uwtable
define i32 @libusb_release_interface(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = icmp sgt i32 %1, 31
  br i1 %3, label %24, label %4

4:                                                ; preds = %2
  %5 = tail call i32 @pthread_mutex_lock(ptr noundef %0) #22
  %6 = getelementptr inbounds i8, ptr %0, i64 64
  %7 = load i64, ptr %6, align 8, !tbaa !62
  %8 = shl nuw i32 1, %1
  %9 = sext i32 %8 to i64
  %10 = and i64 %7, %9
  %11 = icmp eq i64 %10, 0
  br i1 %11, label %21, label %12

12:                                               ; preds = %4
  %13 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 96), align 8, !tbaa !76
  %14 = tail call i32 %13(ptr noundef nonnull %0, i32 noundef %1) #22
  %15 = icmp eq i32 %14, 0
  br i1 %15, label %16, label %21

16:                                               ; preds = %12
  %17 = xor i32 %8, -1
  %18 = sext i32 %17 to i64
  %19 = load i64, ptr %6, align 8, !tbaa !62
  %20 = and i64 %19, %18
  store i64 %20, ptr %6, align 8, !tbaa !62
  br label %21

21:                                               ; preds = %4, %12, %16
  %22 = phi i32 [ 0, %16 ], [ %14, %12 ], [ -5, %4 ]
  %23 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %0) #22
  br label %24

24:                                               ; preds = %2, %21
  %25 = phi i32 [ %22, %21 ], [ -2, %2 ]
  ret i32 %25
}

; Function Attrs: noinline nounwind uwtable
define i32 @libusb_set_interface_alt_setting(ptr noundef %0, i32 noundef %1, i32 noundef %2) local_unnamed_addr #0 {
  %4 = icmp sgt i32 %1, 31
  br i1 %4, label %17, label %5

5:                                                ; preds = %3
  %6 = tail call i32 @pthread_mutex_lock(ptr noundef %0) #22
  %7 = getelementptr inbounds i8, ptr %0, i64 64
  %8 = load i64, ptr %7, align 8, !tbaa !62
  %9 = shl nuw i32 1, %1
  %10 = sext i32 %9 to i64
  %11 = and i64 %8, %10
  %12 = icmp eq i64 %11, 0
  %13 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull %0) #22
  br i1 %12, label %17, label %14

14:                                               ; preds = %5
  %15 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 104), align 8, !tbaa !77
  %16 = tail call i32 %15(ptr noundef nonnull %0, i32 noundef %1, i32 noundef %2) #22
  br label %17

17:                                               ; preds = %5, %3, %14
  %18 = phi i32 [ %16, %14 ], [ -2, %3 ], [ -5, %5 ]
  ret i32 %18
}

; Function Attrs: noinline nounwind uwtable
define i32 @libusb_clear_halt(ptr noundef %0, i8 noundef zeroext %1) local_unnamed_addr #0 {
  %3 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 112), align 8, !tbaa !78
  %4 = tail call i32 %3(ptr noundef %0, i8 noundef zeroext %1) #22
  ret i32 %4
}

; Function Attrs: noinline nounwind uwtable
define i32 @libusb_reset_device(ptr noundef %0) local_unnamed_addr #0 {
  %2 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 120), align 8, !tbaa !79
  %3 = tail call i32 %2(ptr noundef %0) #22
  ret i32 %3
}

; Function Attrs: noinline nounwind uwtable
define i32 @libusb_kernel_driver_active(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 128), align 8, !tbaa !80
  %4 = icmp eq ptr %3, null
  br i1 %4, label %7, label %5

5:                                                ; preds = %2
  %6 = tail call i32 %3(ptr noundef %0, i32 noundef %1) #22
  br label %7

7:                                                ; preds = %2, %5
  %8 = phi i32 [ %6, %5 ], [ -12, %2 ]
  ret i32 %8
}

; Function Attrs: noinline nounwind uwtable
define i32 @libusb_detach_kernel_driver(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 136), align 8, !tbaa !81
  %4 = icmp eq ptr %3, null
  br i1 %4, label %7, label %5

5:                                                ; preds = %2
  %6 = tail call i32 %3(ptr noundef %0, i32 noundef %1) #22
  br label %7

7:                                                ; preds = %2, %5
  %8 = phi i32 [ %6, %5 ], [ -12, %2 ]
  ret i32 %8
}

; Function Attrs: noinline nounwind uwtable
define i32 @libusb_attach_kernel_driver(ptr noundef %0, i32 noundef %1) local_unnamed_addr #0 {
  %3 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 144), align 8, !tbaa !82
  %4 = icmp eq ptr %3, null
  br i1 %4, label %7, label %5

5:                                                ; preds = %2
  %6 = tail call i32 %3(ptr noundef %0, i32 noundef %1) #22
  br label %7

7:                                                ; preds = %2, %5
  %8 = phi i32 [ %6, %5 ], [ -12, %2 ]
  ret i32 %8
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(readwrite, inaccessiblemem: none) uwtable
define void @libusb_set_debug(ptr noundef %0, i32 noundef %1) local_unnamed_addr #12 {
  %3 = icmp eq ptr %0, null
  %4 = load ptr, ptr @usbi_default_context, align 8
  %5 = select i1 %3, ptr %4, ptr %0
  %6 = getelementptr inbounds i8, ptr %5, i64 4
  %7 = load i32, ptr %6, align 4, !tbaa !83
  %8 = icmp eq i32 %7, 0
  br i1 %8, label %9, label %10

9:                                                ; preds = %2
  store i32 %1, ptr %5, align 8, !tbaa !84
  br label %10

10:                                               ; preds = %9, %2
  ret void
}

; Function Attrs: noinline nounwind uwtable
define i32 @libusb_init(ptr noundef writeonly %0) local_unnamed_addr #0 {
  %2 = tail call ptr @getenv(ptr noundef nonnull @.str.8)
  %3 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull @default_context_lock) #22
  %4 = icmp eq ptr %0, null
  %5 = load ptr, ptr @usbi_default_context, align 8
  %6 = icmp ne ptr %5, null
  %7 = select i1 %4, i1 %6, i1 false
  br i1 %7, label %8, label %11

8:                                                ; preds = %1
  %9 = load i32, ptr @default_context_refcnt, align 4, !tbaa !58
  %10 = add nsw i32 %9, 1
  store i32 %10, ptr @default_context_refcnt, align 4, !tbaa !58
  br label %53

11:                                               ; preds = %1
  %12 = tail call dereferenceable_or_null(616) ptr @calloc(i64 1, i64 616)
  %13 = icmp eq ptr %12, null
  br i1 %13, label %53, label %14

14:                                               ; preds = %11
  %15 = icmp eq ptr %2, null
  br i1 %15, label %21, label %16

16:                                               ; preds = %14
  %17 = tail call i32 @atoi(ptr nocapture noundef nonnull %2)
  store i32 %17, ptr %12, align 8, !tbaa !84
  %18 = icmp eq i32 %17, 0
  br i1 %18, label %21, label %19

19:                                               ; preds = %16
  %20 = getelementptr inbounds i8, ptr %12, i64 4
  store i32 1, ptr %20, align 4, !tbaa !83
  br label %21

21:                                               ; preds = %14, %19, %16
  %22 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 8), align 8, !tbaa !85
  %23 = icmp eq ptr %22, null
  br i1 %23, label %27, label %24

24:                                               ; preds = %21
  %25 = tail call i32 %22(ptr noundef nonnull %12) #22
  %26 = icmp eq i32 %25, 0
  br i1 %26, label %27, label %51

27:                                               ; preds = %24, %21
  %28 = getelementptr inbounds i8, ptr %12, i64 32
  %29 = tail call i32 @pthread_mutex_init(ptr noundef nonnull %28, ptr noundef null) #22
  %30 = getelementptr inbounds i8, ptr %12, i64 112
  %31 = tail call i32 @pthread_mutex_init(ptr noundef nonnull %30, ptr noundef null) #22
  %32 = getelementptr inbounds i8, ptr %12, i64 16
  tail call fastcc void @list_init(ptr noundef nonnull %32)
  %33 = getelementptr inbounds i8, ptr %12, i64 96
  tail call fastcc void @list_init(ptr noundef nonnull %33)
  %34 = tail call i32 @usbi_io_init(ptr noundef nonnull %12) #22
  %35 = icmp slt i32 %34, 0
  br i1 %35, label %36, label %40

36:                                               ; preds = %27
  %37 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 16), align 8, !tbaa !86
  %38 = icmp eq ptr %37, null
  br i1 %38, label %48, label %39

39:                                               ; preds = %36
  tail call void %37() #22
  br label %48

40:                                               ; preds = %27
  br i1 %4, label %42, label %41

41:                                               ; preds = %40
  store ptr %12, ptr %0, align 8, !tbaa !12
  br label %53

42:                                               ; preds = %40
  %43 = load ptr, ptr @usbi_default_context, align 8, !tbaa !12
  %44 = icmp eq ptr %43, null
  br i1 %44, label %45, label %53

45:                                               ; preds = %42
  store ptr %12, ptr @usbi_default_context, align 8, !tbaa !12
  %46 = load i32, ptr @default_context_refcnt, align 4, !tbaa !58
  %47 = add nsw i32 %46, 1
  store i32 %47, ptr @default_context_refcnt, align 4, !tbaa !58
  br label %53

48:                                               ; preds = %36, %39
  %49 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %30) #22
  %50 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %28) #22
  br label %51

51:                                               ; preds = %24, %48
  %52 = phi i32 [ %25, %24 ], [ %34, %48 ]
  tail call void @free(ptr noundef nonnull %12)
  br label %53

53:                                               ; preds = %51, %11, %41, %45, %42, %8
  %54 = phi i32 [ 0, %8 ], [ 0, %42 ], [ 0, %45 ], [ 0, %41 ], [ %52, %51 ], [ -11, %11 ]
  %55 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull @default_context_lock) #22
  ret i32 %54
}

; Function Attrs: nofree nounwind memory(read)
declare noundef ptr @getenv(ptr nocapture noundef) local_unnamed_addr #13

; Function Attrs: mustprogress nofree nounwind willreturn memory(read)
declare i32 @atoi(ptr nocapture noundef) local_unnamed_addr #14

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: write) uwtable
define internal fastcc void @list_init(ptr noundef %0) unnamed_addr #15 {
  %2 = getelementptr inbounds i8, ptr %0, i64 8
  store ptr %0, ptr %2, align 8, !tbaa !24
  store ptr %0, ptr %0, align 8, !tbaa !25
  ret void
}

declare i32 @usbi_io_init(ptr noundef) local_unnamed_addr #4

; Function Attrs: noinline nounwind uwtable
define void @libusb_exit(ptr noundef %0) local_unnamed_addr #0 {
  %2 = icmp eq ptr %0, null
  %3 = load ptr, ptr @usbi_default_context, align 8
  %4 = select i1 %2, ptr %3, ptr %0
  %5 = icmp eq ptr %4, %3
  br i1 %5, label %6, label %15

6:                                                ; preds = %1
  %7 = tail call i32 @pthread_mutex_lock(ptr noundef nonnull @default_context_lock) #22
  %8 = load i32, ptr @default_context_refcnt, align 4, !tbaa !58
  %9 = add nsw i32 %8, -1
  store i32 %9, ptr @default_context_refcnt, align 4, !tbaa !58
  %10 = icmp sgt i32 %8, 1
  br i1 %10, label %11, label %13

11:                                               ; preds = %6
  %12 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull @default_context_lock) #22
  br label %30

13:                                               ; preds = %6
  store ptr null, ptr @usbi_default_context, align 8, !tbaa !12
  %14 = tail call i32 @pthread_mutex_unlock(ptr noundef nonnull @default_context_lock) #22
  br label %15

15:                                               ; preds = %13, %1
  %16 = getelementptr inbounds i8, ptr %4, i64 96
  %17 = getelementptr inbounds i8, ptr %4, i64 104
  %18 = load ptr, ptr %17, align 8, !tbaa !87
  %19 = icmp eq ptr %18, %16
  br i1 %19, label %21, label %20

20:                                               ; preds = %15
  tail call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef nonnull %4, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_exit, ptr noundef nonnull @.str.9)
  br label %21

21:                                               ; preds = %20, %15
  tail call void @usbi_io_exit(ptr noundef nonnull %4) #22
  %22 = load ptr, ptr getelementptr inbounds (i8, ptr @darwin_backend, i64 16), align 8, !tbaa !86
  %23 = icmp eq ptr %22, null
  br i1 %23, label %25, label %24

24:                                               ; preds = %21
  tail call void %22() #22
  br label %25

25:                                               ; preds = %24, %21
  %26 = getelementptr inbounds i8, ptr %4, i64 112
  %27 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %26) #22
  %28 = getelementptr inbounds i8, ptr %4, i64 32
  %29 = tail call i32 @pthread_mutex_destroy(ptr noundef nonnull %28) #22
  tail call void @free(ptr noundef nonnull %4)
  br label %30

30:                                               ; preds = %25, %11
  ret void
}

declare void @usbi_io_exit(ptr noundef) local_unnamed_addr #4

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define range(i32 0, 2) i32 @libusb_has_capability(i32 noundef %0) local_unnamed_addr #16 {
  %2 = icmp eq i32 %0, 0
  %3 = zext i1 %2 to i32
  ret i32 %3
}

; Function Attrs: nofree noinline nounwind uwtable
define hidden void @usbi_log_v(ptr noundef readonly %0, i32 noundef %1, ptr noundef %2, ptr nocapture noundef readonly %3, ptr noundef %4) local_unnamed_addr #7 {
  %6 = alloca %struct.timeval, align 8
  %7 = load ptr, ptr @__stdoutp, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %6) #22
  %8 = icmp eq ptr %0, null
  %9 = load ptr, ptr @usbi_default_context, align 8
  %10 = select i1 %8, ptr %9, ptr %0
  %11 = load i32, ptr %10, align 8, !tbaa !84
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
  %23 = load i64, ptr @usbi_log_v.first.0, align 8, !tbaa !88
  %24 = icmp eq i64 %23, 0
  br i1 %24, label %25, label %29

25:                                               ; preds = %21
  %26 = load i64, ptr %6, align 8, !tbaa !88
  store i64 %26, ptr @usbi_log_v.first.0, align 8, !tbaa !88
  %27 = getelementptr inbounds i8, ptr %6, i64 8
  %28 = load i32, ptr %27, align 8, !tbaa !89
  store i32 %28, ptr @usbi_log_v.first.1, align 8, !tbaa !89
  br label %38

29:                                               ; preds = %21
  %30 = getelementptr inbounds i8, ptr %6, i64 8
  %31 = load i32, ptr %30, align 8, !tbaa !89
  %32 = load i32, ptr @usbi_log_v.first.1, align 8, !tbaa !89
  %33 = load i64, ptr %6, align 8, !tbaa !88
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
  store i32 %45, ptr %39, align 8, !tbaa !89
  switch i32 %1, label %52 [
    i32 1, label %54
    i32 2, label %46
    i32 3, label %48
    i32 0, label %50
  ]

46:                                               ; preds = %38
  %47 = load ptr, ptr @__stderrp, align 8, !tbaa !12
  br label %54

48:                                               ; preds = %38
  %49 = load ptr, ptr @__stderrp, align 8, !tbaa !12
  br label %54

50:                                               ; preds = %38
  %51 = load ptr, ptr @__stderrp, align 8, !tbaa !12
  br label %54

52:                                               ; preds = %38
  %53 = load ptr, ptr @__stderrp, align 8, !tbaa !12
  br label %54

54:                                               ; preds = %38, %52, %50, %48, %46
  %55 = phi ptr [ %53, %52 ], [ %51, %50 ], [ %49, %48 ], [ %47, %46 ], [ %7, %38 ]
  %56 = phi ptr [ @.str.14, %52 ], [ @.str.13, %50 ], [ @.str.12, %48 ], [ @.str.11, %46 ], [ @.str.10, %38 ]
  %57 = trunc i64 %44 to i32
  %58 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %55, ptr noundef nonnull @.str.15, i32 noundef %57, i32 noundef %45, ptr noundef nonnull %56, ptr noundef %2) #22
  %59 = tail call i32 @vfprintf(ptr noundef %55, ptr noundef %3, ptr noundef %4) #22
  %60 = tail call i32 @fputc(i32 10, ptr %55)
  br label %61

61:                                               ; preds = %17, %13, %5, %54
  call void @llvm.lifetime.end.p0(i64 16, ptr nonnull %6) #22
  ret void
}

; Function Attrs: nofree nounwind
declare noundef i32 @gettimeofday(ptr nocapture noundef, ptr nocapture noundef) local_unnamed_addr #17

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr nocapture noundef, ptr nocapture noundef readonly, ...) local_unnamed_addr #17

; Function Attrs: nofree nounwind
declare noundef i32 @vfprintf(ptr nocapture noundef, ptr nocapture noundef readonly, ptr noundef) local_unnamed_addr #17

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #18

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #18

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define noundef nonnull ptr @libusb_error_name(i32 noundef %0) local_unnamed_addr #16 {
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

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define noundef nonnull ptr @libusb_get_version() local_unnamed_addr #16 {
  ret ptr @libusb_version_internal
}

; Function Attrs: nofree nounwind
declare noundef i32 @fputc(i32 noundef, ptr nocapture noundef) local_unnamed_addr #19

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg) #20

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { mustprogress nounwind willreturn allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #3 = { mustprogress nofree nounwind willreturn allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #4 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #6 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(write, argmem: readwrite, inaccessiblemem: none) uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #7 = { nofree noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #8 = { mustprogress nofree noinline nounwind willreturn memory(write, argmem: none, inaccessiblemem: readwrite) uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #9 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #10 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read) uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #11 = { nofree noinline norecurse nosync nounwind memory(read, inaccessiblemem: none) uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #12 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(readwrite, inaccessiblemem: none) uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #13 = { nofree nounwind memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #14 = { mustprogress nofree nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #15 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: write) uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #16 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #17 = { nofree nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #18 = { mustprogress nocallback nofree nosync nounwind willreturn }
attributes #19 = { nofree nounwind }
attributes #20 = { nocallback nofree nounwind willreturn memory(argmem: write) }
attributes #21 = { allocsize(1) }
attributes #22 = { nounwind }
attributes #23 = { allocsize(0,1) }
attributes #24 = { allocsize(0) }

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
!12 = !{!13, !13, i64 0}
!13 = !{!"any pointer", !9, i64 0}
!14 = !{!15, !17, i64 64}
!15 = !{!"libusb_device", !16, i64 0, !17, i64 64, !13, i64 72, !9, i64 80, !9, i64 81, !9, i64 82, !17, i64 84, !18, i64 88, !8, i64 104, !9, i64 112}
!16 = !{!"_opaque_pthread_mutex_t", !8, i64 0, !9, i64 8}
!17 = !{!"int", !9, i64 0}
!18 = !{!"list_head", !13, i64 0, !13, i64 8}
!19 = !{!20, !8, i64 200}
!20 = !{!"usbi_os_backend", !13, i64 0, !13, i64 8, !13, i64 16, !13, i64 24, !13, i64 32, !13, i64 40, !13, i64 48, !13, i64 56, !13, i64 64, !13, i64 72, !13, i64 80, !13, i64 88, !13, i64 96, !13, i64 104, !13, i64 112, !13, i64 120, !13, i64 128, !13, i64 136, !13, i64 144, !13, i64 152, !13, i64 160, !13, i64 168, !13, i64 176, !13, i64 184, !13, i64 192, !8, i64 200, !8, i64 208, !8, i64 216, !8, i64 224}
!21 = !{!15, !13, i64 72}
!22 = !{!15, !8, i64 104}
!23 = !{!15, !17, i64 84}
!24 = !{!18, !13, i64 8}
!25 = !{!18, !13, i64 0}
!26 = !{!20, !13, i64 48}
!27 = !{!9, !9, i64 0}
!28 = !{!15, !9, i64 82}
!29 = distinct !{!29, !30}
!30 = !{!"llvm.loop.mustprogress"}
!31 = !{!20, !13, i64 24}
!32 = distinct !{!32, !30}
!33 = distinct !{!33, !30}
!34 = distinct !{!34, !30}
!35 = !{!20, !13, i64 152}
!36 = !{!15, !9, i64 80}
!37 = !{!15, !9, i64 81}
!38 = !{!39, !40, i64 4}
!39 = !{!"libusb_endpoint_descriptor", !9, i64 0, !9, i64 1, !9, i64 2, !9, i64 3, !40, i64 4, !9, i64 6, !9, i64 7, !9, i64 8, !13, i64 16, !17, i64 24}
!40 = !{!"short", !9, i64 0}
!41 = !{!42, !9, i64 4}
!42 = !{!"libusb_config_descriptor", !9, i64 0, !9, i64 1, !40, i64 2, !9, i64 4, !9, i64 5, !9, i64 6, !9, i64 7, !9, i64 8, !13, i64 16, !13, i64 24, !17, i64 32}
!43 = !{!42, !13, i64 16}
!44 = !{!45, !17, i64 8}
!45 = !{!"libusb_interface", !13, i64 0, !17, i64 8}
!46 = !{!45, !13, i64 0}
!47 = !{!48, !9, i64 4}
!48 = !{!"libusb_interface_descriptor", !9, i64 0, !9, i64 1, !9, i64 2, !9, i64 3, !9, i64 4, !9, i64 5, !9, i64 6, !9, i64 7, !9, i64 8, !13, i64 16, !13, i64 24, !17, i64 32}
!49 = !{!48, !13, i64 16}
!50 = distinct !{!50, !30}
!51 = !{!39, !9, i64 2}
!52 = distinct !{!52, !30}
!53 = distinct !{!53, !30}
!54 = !{!39, !9, i64 3}
!55 = !{!56, !17, i64 336}
!56 = !{!"libusb_context", !17, i64 0, !17, i64 4, !9, i64 8, !18, i64 16, !16, i64 32, !18, i64 96, !16, i64 112, !18, i64 176, !16, i64 192, !18, i64 256, !16, i64 272, !17, i64 336, !16, i64 344, !13, i64 408, !13, i64 416, !13, i64 424, !16, i64 432, !17, i64 496, !16, i64 504, !57, i64 568}
!57 = !{!"_opaque_pthread_cond_t", !8, i64 0, !9, i64 8}
!58 = !{!17, !17, i64 0}
!59 = !{!20, !8, i64 208}
!60 = !{!61, !13, i64 88}
!61 = !{!"libusb_device_handle", !16, i64 0, !8, i64 64, !18, i64 72, !13, i64 88, !9, i64 96}
!62 = !{!61, !8, i64 64}
!63 = !{!20, !13, i64 32}
!64 = !{!65, !40, i64 8}
!65 = !{!"libusb_device_descriptor", !9, i64 0, !9, i64 1, !40, i64 2, !9, i64 4, !9, i64 5, !9, i64 6, !9, i64 7, !40, i64 8, !40, i64 10, !40, i64 12, !9, i64 14, !9, i64 15, !9, i64 16, !9, i64 17}
!66 = !{!56, !13, i64 184}
!67 = !{!68, !13, i64 16}
!68 = !{!"usbi_transfer", !17, i64 0, !18, i64 8, !69, i64 24, !17, i64 40, !9, i64 44, !16, i64 48}
!69 = !{!"timeval", !8, i64 0, !17, i64 8}
!70 = !{!68, !9, i64 44}
!71 = distinct !{!71, !30}
!72 = !{!20, !13, i64 40}
!73 = !{!20, !13, i64 72}
!74 = !{!20, !13, i64 80}
!75 = !{!20, !13, i64 88}
!76 = !{!20, !13, i64 96}
!77 = !{!20, !13, i64 104}
!78 = !{!20, !13, i64 112}
!79 = !{!20, !13, i64 120}
!80 = !{!20, !13, i64 128}
!81 = !{!20, !13, i64 136}
!82 = !{!20, !13, i64 144}
!83 = !{!56, !17, i64 4}
!84 = !{!56, !17, i64 0}
!85 = !{!20, !13, i64 8}
!86 = !{!20, !13, i64 16}
!87 = !{!56, !13, i64 104}
!88 = !{!69, !8, i64 0}
!89 = !{!69, !17, i64 8}
