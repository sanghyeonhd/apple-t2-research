; ModuleID = '/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/source/libusb-1.0.9/libusb/descriptor.c'
source_filename = "/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/source/libusb-1.0.9/libusb/descriptor.c"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-apple-macosx10.13.0"

%struct.usb_descriptor_header = type { i8, i8 }
%struct.libusb_interface = type { ptr, i32 }
%struct.libusb_interface_descriptor = type { i8, i8, i8, i8, i8, i8, i8, i8, i8, ptr, ptr, i32 }
%struct.libusb_endpoint_descriptor = type { i8, i8, i8, i8, i16, i8, i8, i8, ptr, i32 }

@usbi_backend = external local_unnamed_addr constant ptr, align 8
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

; Function Attrs: nofree nounwind memory(readwrite, inaccessiblemem: none) uwtable
define hidden i32 @usbi_parse_descriptor(ptr noundef %0, ptr nocapture noundef readonly %1, ptr noundef %2, i32 noundef %3) local_unnamed_addr #0 {
  %5 = icmp eq i32 %3, 0
  br i1 %5, label %6, label %26

6:                                                ; preds = %4, %22
  %7 = phi ptr [ %23, %22 ], [ %2, %4 ]
  %8 = phi ptr [ %24, %22 ], [ %0, %4 ]
  %9 = phi ptr [ %25, %22 ], [ %1, %4 ]
  %10 = load i8, ptr %9, align 1, !tbaa !6
  switch i8 %10, label %22 [
    i8 0, label %46
    i8 98, label %18
    i8 119, label %11
  ]

11:                                               ; preds = %6
  %12 = ptrtoint ptr %7 to i64
  %13 = and i64 %12, 1
  %14 = getelementptr inbounds i8, ptr %7, i64 %13
  %15 = load i16, ptr %8, align 1
  store i16 %15, ptr %14, align 2, !tbaa !9
  %16 = getelementptr inbounds i8, ptr %8, i64 2
  %17 = getelementptr inbounds i8, ptr %14, i64 2
  br label %22

18:                                               ; preds = %6
  %19 = getelementptr inbounds i8, ptr %8, i64 1
  %20 = load i8, ptr %8, align 1, !tbaa !6
  %21 = getelementptr inbounds i8, ptr %7, i64 1
  store i8 %20, ptr %7, align 1, !tbaa !6
  br label %22

22:                                               ; preds = %18, %11, %6
  %23 = phi ptr [ %17, %11 ], [ %21, %18 ], [ %7, %6 ]
  %24 = phi ptr [ %16, %11 ], [ %19, %18 ], [ %8, %6 ]
  %25 = getelementptr inbounds i8, ptr %9, i64 1
  br label %6, !llvm.loop !11

26:                                               ; preds = %4, %42
  %27 = phi ptr [ %43, %42 ], [ %2, %4 ]
  %28 = phi ptr [ %44, %42 ], [ %0, %4 ]
  %29 = phi ptr [ %45, %42 ], [ %1, %4 ]
  %30 = load i8, ptr %29, align 1, !tbaa !6
  switch i8 %30, label %42 [
    i8 0, label %46
    i8 98, label %31
    i8 119, label %35
  ]

31:                                               ; preds = %26
  %32 = getelementptr inbounds i8, ptr %28, i64 1
  %33 = load i8, ptr %28, align 1, !tbaa !6
  %34 = getelementptr inbounds i8, ptr %27, i64 1
  store i8 %33, ptr %27, align 1, !tbaa !6
  br label %42

35:                                               ; preds = %26
  %36 = ptrtoint ptr %27 to i64
  %37 = and i64 %36, 1
  %38 = getelementptr inbounds i8, ptr %27, i64 %37
  %39 = load i16, ptr %28, align 1
  store i16 %39, ptr %38, align 1
  %40 = getelementptr inbounds i8, ptr %28, i64 2
  %41 = getelementptr inbounds i8, ptr %38, i64 2
  br label %42

42:                                               ; preds = %26, %31, %35
  %43 = phi ptr [ %41, %35 ], [ %34, %31 ], [ %27, %26 ]
  %44 = phi ptr [ %40, %35 ], [ %32, %31 ], [ %28, %26 ]
  %45 = getelementptr inbounds i8, ptr %29, i64 1
  br label %26, !llvm.loop !11

46:                                               ; preds = %26, %6
  %47 = phi ptr [ %8, %6 ], [ %28, %26 ]
  %48 = ptrtoint ptr %47 to i64
  %49 = ptrtoint ptr %0 to i64
  %50 = sub i64 %48, %49
  %51 = trunc i64 %50 to i32
  ret i32 %51
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(i64 immarg, ptr nocapture) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(i64 immarg, ptr nocapture) #1

; Function Attrs: nounwind uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_device_descriptor(ptr noundef %0, ptr noundef %1) local_unnamed_addr #2 {
  %3 = alloca [18 x i8], align 16
  %4 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(i64 18, ptr nonnull %3) #9
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %4) #9
  store i32 0, ptr %4, align 4, !tbaa !13
  %5 = load ptr, ptr @usbi_backend, align 8, !tbaa !15
  %6 = getelementptr inbounds i8, ptr %5, i64 48
  %7 = load ptr, ptr %6, align 8, !tbaa !18
  %8 = call i32 %7(ptr noundef %0, ptr noundef nonnull %3, ptr noundef nonnull %4) #9
  %9 = icmp slt i32 %8, 0
  br i1 %9, label %11, label %10

10:                                               ; preds = %2
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(18) %1, ptr noundef nonnull align 16 dereferenceable(18) %3, i64 noundef 18, i1 noundef false) #9
  br label %11

11:                                               ; preds = %10, %2
  %12 = phi i32 [ %8, %2 ], [ 0, %10 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %4) #9
  call void @llvm.lifetime.end.p0(i64 18, ptr nonnull %3) #9
  ret i32 %12
}

; Function Attrs: nounwind uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_active_config_descriptor(ptr noundef %0, ptr nocapture noundef writeonly %1) local_unnamed_addr #2 {
  %3 = alloca [8 x i8], align 1
  %4 = alloca i32, align 4
  %5 = tail call dereferenceable_or_null(40) ptr @malloc(i64 noundef 40) #10
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %3) #9
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %4) #9
  store i32 0, ptr %4, align 4, !tbaa !13
  %6 = icmp eq ptr %5, null
  br i1 %6, label %83, label %7

7:                                                ; preds = %2
  %8 = load ptr, ptr @usbi_backend, align 8, !tbaa !15
  %9 = getelementptr inbounds i8, ptr %8, i64 56
  %10 = load ptr, ptr %9, align 8, !tbaa !22
  %11 = call i32 %10(ptr noundef %0, ptr noundef nonnull %3, i64 noundef 8, ptr noundef nonnull %4) #9
  %12 = icmp slt i32 %11, 0
  br i1 %12, label %79, label %13

13:                                               ; preds = %7
  %14 = load i32, ptr %4, align 4, !tbaa !13
  %15 = icmp eq i32 %14, 0
  br i1 %15, label %16, label %36

16:                                               ; preds = %13, %32
  %17 = phi ptr [ %33, %32 ], [ %5, %13 ]
  %18 = phi ptr [ %34, %32 ], [ %3, %13 ]
  %19 = phi ptr [ %35, %32 ], [ @.str, %13 ]
  %20 = load i8, ptr %19, align 1, !tbaa !6
  switch i8 %20, label %32 [
    i8 0, label %56
    i8 98, label %28
    i8 119, label %21
  ]

21:                                               ; preds = %16
  %22 = ptrtoint ptr %17 to i64
  %23 = and i64 %22, 1
  %24 = getelementptr inbounds i8, ptr %17, i64 %23
  %25 = load i16, ptr %18, align 1
  store i16 %25, ptr %24, align 2, !tbaa !9
  %26 = getelementptr inbounds i8, ptr %18, i64 2
  %27 = getelementptr inbounds i8, ptr %24, i64 2
  br label %32

28:                                               ; preds = %16
  %29 = getelementptr inbounds i8, ptr %18, i64 1
  %30 = load i8, ptr %18, align 1, !tbaa !6
  %31 = getelementptr inbounds i8, ptr %17, i64 1
  store i8 %30, ptr %17, align 1, !tbaa !6
  br label %32

32:                                               ; preds = %28, %21, %16
  %33 = phi ptr [ %27, %21 ], [ %31, %28 ], [ %17, %16 ]
  %34 = phi ptr [ %26, %21 ], [ %29, %28 ], [ %18, %16 ]
  %35 = getelementptr inbounds i8, ptr %19, i64 1
  br label %16, !llvm.loop !11

36:                                               ; preds = %13, %52
  %37 = phi ptr [ %53, %52 ], [ %5, %13 ]
  %38 = phi ptr [ %54, %52 ], [ %3, %13 ]
  %39 = phi ptr [ %55, %52 ], [ @.str, %13 ]
  %40 = load i8, ptr %39, align 1, !tbaa !6
  switch i8 %40, label %52 [
    i8 0, label %56
    i8 98, label %41
    i8 119, label %45
  ]

41:                                               ; preds = %36
  %42 = getelementptr inbounds i8, ptr %38, i64 1
  %43 = load i8, ptr %38, align 1, !tbaa !6
  %44 = getelementptr inbounds i8, ptr %37, i64 1
  store i8 %43, ptr %37, align 1, !tbaa !6
  br label %52

45:                                               ; preds = %36
  %46 = ptrtoint ptr %37 to i64
  %47 = and i64 %46, 1
  %48 = getelementptr inbounds i8, ptr %37, i64 %47
  %49 = load i16, ptr %38, align 1
  store i16 %49, ptr %48, align 1
  %50 = getelementptr inbounds i8, ptr %38, i64 2
  %51 = getelementptr inbounds i8, ptr %48, i64 2
  br label %52

52:                                               ; preds = %45, %41, %36
  %53 = phi ptr [ %51, %45 ], [ %44, %41 ], [ %37, %36 ]
  %54 = phi ptr [ %50, %45 ], [ %42, %41 ], [ %38, %36 ]
  %55 = getelementptr inbounds i8, ptr %39, i64 1
  br label %36, !llvm.loop !11

56:                                               ; preds = %36, %16
  %57 = getelementptr inbounds i8, ptr %5, i64 2
  %58 = load i16, ptr %57, align 2, !tbaa !23
  %59 = zext i16 %58 to i64
  %60 = call ptr @malloc(i64 noundef %59) #10
  %61 = icmp eq ptr %60, null
  br i1 %61, label %79, label %62

62:                                               ; preds = %56
  %63 = load ptr, ptr %9, align 8, !tbaa !22
  %64 = call i32 %63(ptr noundef %0, ptr noundef nonnull %60, i64 noundef %59, ptr noundef nonnull %4) #9
  %65 = icmp slt i32 %64, 0
  br i1 %65, label %81, label %66

66:                                               ; preds = %62
  %67 = getelementptr inbounds i8, ptr %0, i64 72
  %68 = load ptr, ptr %67, align 8, !tbaa !26
  %69 = load i32, ptr %4, align 4, !tbaa !13
  %70 = call fastcc i32 @parse_configuration(ptr noundef %68, ptr noundef nonnull %5, ptr noundef nonnull %60, i32 noundef %69)
  %71 = icmp slt i32 %70, 0
  br i1 %71, label %72, label %74

72:                                               ; preds = %66
  %73 = load ptr, ptr %67, align 8, !tbaa !26
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %73, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_active_config_descriptor, ptr noundef nonnull @.str.1, i32 noundef %70) #9
  br label %81

74:                                               ; preds = %66
  %75 = icmp eq i32 %70, 0
  br i1 %75, label %78, label %76

76:                                               ; preds = %74
  %77 = load ptr, ptr %67, align 8, !tbaa !26
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %77, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_get_active_config_descriptor, ptr noundef nonnull @.str.2) #9
  br label %78

78:                                               ; preds = %74, %76
  call void @free(ptr noundef nonnull %60)
  store ptr %5, ptr %1, align 8, !tbaa !32
  br label %83

79:                                               ; preds = %7, %56
  %80 = phi i32 [ -11, %56 ], [ %11, %7 ]
  call void @free(ptr noundef nonnull %5)
  br label %83

81:                                               ; preds = %72, %62
  %82 = phi i32 [ %64, %62 ], [ %70, %72 ]
  call void @free(ptr noundef nonnull %5)
  call void @free(ptr noundef nonnull %60)
  br label %83

83:                                               ; preds = %79, %81, %2, %78
  %84 = phi i32 [ 0, %78 ], [ -11, %2 ], [ %82, %81 ], [ %80, %79 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %4) #9
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3) #9
  ret i32 %84
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #3

; Function Attrs: nounwind uwtable
define internal fastcc i32 @parse_configuration(ptr noundef %0, ptr noundef %1, ptr noundef %2, i32 noundef %3) unnamed_addr #2 {
  %5 = alloca %struct.usb_descriptor_header, align 1
  %6 = alloca %struct.usb_descriptor_header, align 1
  %7 = alloca %struct.usb_descriptor_header, align 1
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %7) #9
  %8 = icmp eq i32 %3, 0
  br i1 %8, label %9, label %29

9:                                                ; preds = %4, %25
  %10 = phi ptr [ %26, %25 ], [ %1, %4 ]
  %11 = phi ptr [ %27, %25 ], [ %2, %4 ]
  %12 = phi ptr [ %28, %25 ], [ @.str.3, %4 ]
  %13 = load i8, ptr %12, align 1, !tbaa !6
  switch i8 %13, label %25 [
    i8 0, label %49
    i8 98, label %21
    i8 119, label %14
  ]

14:                                               ; preds = %9
  %15 = ptrtoint ptr %10 to i64
  %16 = and i64 %15, 1
  %17 = getelementptr inbounds i8, ptr %10, i64 %16
  %18 = load i16, ptr %11, align 1
  store i16 %18, ptr %17, align 2, !tbaa !9
  %19 = getelementptr inbounds i8, ptr %11, i64 2
  %20 = getelementptr inbounds i8, ptr %17, i64 2
  br label %25

21:                                               ; preds = %9
  %22 = getelementptr inbounds i8, ptr %11, i64 1
  %23 = load i8, ptr %11, align 1, !tbaa !6
  %24 = getelementptr inbounds i8, ptr %10, i64 1
  store i8 %23, ptr %10, align 1, !tbaa !6
  br label %25

25:                                               ; preds = %21, %14, %9
  %26 = phi ptr [ %20, %14 ], [ %24, %21 ], [ %10, %9 ]
  %27 = phi ptr [ %19, %14 ], [ %22, %21 ], [ %11, %9 ]
  %28 = getelementptr inbounds i8, ptr %12, i64 1
  br label %9, !llvm.loop !11

29:                                               ; preds = %4, %45
  %30 = phi ptr [ %46, %45 ], [ %1, %4 ]
  %31 = phi ptr [ %47, %45 ], [ %2, %4 ]
  %32 = phi ptr [ %48, %45 ], [ @.str.3, %4 ]
  %33 = load i8, ptr %32, align 1, !tbaa !6
  switch i8 %33, label %45 [
    i8 0, label %49
    i8 98, label %34
    i8 119, label %38
  ]

34:                                               ; preds = %29
  %35 = getelementptr inbounds i8, ptr %31, i64 1
  %36 = load i8, ptr %31, align 1, !tbaa !6
  %37 = getelementptr inbounds i8, ptr %30, i64 1
  store i8 %36, ptr %30, align 1, !tbaa !6
  br label %45

38:                                               ; preds = %29
  %39 = ptrtoint ptr %30 to i64
  %40 = and i64 %39, 1
  %41 = getelementptr inbounds i8, ptr %30, i64 %40
  %42 = load i16, ptr %31, align 1
  store i16 %42, ptr %41, align 1
  %43 = getelementptr inbounds i8, ptr %31, i64 2
  %44 = getelementptr inbounds i8, ptr %41, i64 2
  br label %45

45:                                               ; preds = %38, %34, %29
  %46 = phi ptr [ %44, %38 ], [ %37, %34 ], [ %30, %29 ]
  %47 = phi ptr [ %43, %38 ], [ %35, %34 ], [ %31, %29 ]
  %48 = getelementptr inbounds i8, ptr %32, i64 1
  br label %29, !llvm.loop !11

49:                                               ; preds = %29, %9
  %50 = getelementptr inbounds i8, ptr %1, i64 2
  %51 = load i16, ptr %50, align 2, !tbaa !23
  %52 = zext i16 %51 to i32
  %53 = getelementptr inbounds i8, ptr %1, i64 4
  %54 = load i8, ptr %53, align 4, !tbaa !34
  %55 = icmp ugt i8 %54, 32
  br i1 %55, label %56, label %58

56:                                               ; preds = %49
  %57 = zext i8 %54 to i32
  tail call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_configuration, ptr noundef nonnull @.str.4, i32 noundef %57) #9
  br label %554

58:                                               ; preds = %49
  %59 = zext nneg i8 %54 to i64
  %60 = shl nuw nsw i64 %59, 4
  %61 = tail call ptr @malloc(i64 noundef %60) #10
  %62 = getelementptr inbounds i8, ptr %1, i64 16
  store ptr %61, ptr %62, align 8, !tbaa !35
  %63 = icmp eq ptr %61, null
  br i1 %63, label %554, label %64

64:                                               ; preds = %58
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %61, i8 noundef 0, i64 noundef %60, i1 noundef false) #9
  %65 = load i8, ptr %1, align 8, !tbaa !36
  %66 = zext i8 %65 to i32
  %67 = sub nsw i32 %52, %66
  %68 = getelementptr inbounds i8, ptr %1, i64 24
  store ptr null, ptr %68, align 8, !tbaa !37
  %69 = getelementptr inbounds i8, ptr %1, i64 32
  store i32 0, ptr %69, align 8, !tbaa !38
  %70 = icmp eq i8 %54, 0
  br i1 %70, label %554, label %71

71:                                               ; preds = %64
  %72 = zext i8 %65 to i64
  %73 = getelementptr inbounds i8, ptr %2, i64 %72
  %74 = getelementptr inbounds i8, ptr %7, i64 1
  %75 = getelementptr inbounds i8, ptr %6, i64 1
  %76 = getelementptr inbounds i8, ptr %5, i64 1
  br label %77

77:                                               ; preds = %71, %523
  %78 = phi i64 [ 0, %71 ], [ %527, %523 ]
  %79 = phi ptr [ %73, %71 ], [ %525, %523 ]
  %80 = phi i32 [ %67, %71 ], [ %526, %523 ]
  %81 = icmp sgt i32 %80, 1
  br i1 %81, label %82, label %119

82:                                               ; preds = %77, %114
  %83 = phi ptr [ %116, %114 ], [ %79, %77 ]
  %84 = phi i32 [ %117, %114 ], [ %80, %77 ]
  br label %85

85:                                               ; preds = %82, %101
  %86 = phi ptr [ %102, %101 ], [ %7, %82 ]
  %87 = phi ptr [ %103, %101 ], [ %83, %82 ]
  %88 = phi ptr [ %104, %101 ], [ @.str.5, %82 ]
  %89 = load i8, ptr %88, align 1, !tbaa !6
  switch i8 %89, label %101 [
    i8 0, label %105
    i8 98, label %97
    i8 119, label %90
  ]

90:                                               ; preds = %85
  %91 = ptrtoint ptr %86 to i64
  %92 = and i64 %91, 1
  %93 = getelementptr inbounds i8, ptr %86, i64 %92
  %94 = load i16, ptr %87, align 1
  store i16 %94, ptr %93, align 2, !tbaa !9
  %95 = getelementptr inbounds i8, ptr %87, i64 2
  %96 = getelementptr inbounds i8, ptr %93, i64 2
  br label %101

97:                                               ; preds = %85
  %98 = getelementptr inbounds i8, ptr %87, i64 1
  %99 = load i8, ptr %87, align 1, !tbaa !6
  %100 = getelementptr inbounds i8, ptr %86, i64 1
  store i8 %99, ptr %86, align 1, !tbaa !6
  br label %101

101:                                              ; preds = %97, %90, %85
  %102 = phi ptr [ %96, %90 ], [ %100, %97 ], [ %86, %85 ]
  %103 = phi ptr [ %95, %90 ], [ %98, %97 ], [ %87, %85 ]
  %104 = getelementptr inbounds i8, ptr %88, i64 1
  br label %85, !llvm.loop !11

105:                                              ; preds = %85
  %106 = load i8, ptr %7, align 1, !tbaa !39
  %107 = zext i8 %106 to i32
  %108 = icmp slt i32 %84, %107
  %109 = icmp ult i8 %106, 2
  %110 = or i1 %109, %108
  br i1 %110, label %111, label %112

111:                                              ; preds = %105
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_configuration, ptr noundef nonnull @.str.6, i32 noundef %107) #9
  br label %531

112:                                              ; preds = %105
  %113 = load i8, ptr %74, align 1, !tbaa !41
  switch i8 %113, label %114 [
    i8 5, label %119
    i8 4, label %119
    i8 2, label %119
    i8 1, label %119
  ]

114:                                              ; preds = %112
  %115 = zext i8 %106 to i64
  %116 = getelementptr inbounds i8, ptr %83, i64 %115
  %117 = sub nsw i32 %84, %107
  %118 = icmp sgt i32 %117, 1
  br i1 %118, label %82, label %119, !llvm.loop !42

119:                                              ; preds = %114, %112, %112, %112, %112, %77
  %120 = phi i32 [ %80, %77 ], [ %84, %112 ], [ %84, %112 ], [ %84, %112 ], [ %84, %112 ], [ %117, %114 ]
  %121 = phi ptr [ %79, %77 ], [ %83, %112 ], [ %83, %112 ], [ %83, %112 ], [ %83, %112 ], [ %116, %114 ]
  %122 = ptrtoint ptr %121 to i64
  %123 = ptrtoint ptr %79 to i64
  %124 = sub i64 %122, %123
  %125 = trunc i64 %124 to i32
  %126 = icmp eq i32 %125, 0
  br i1 %126, label %136, label %127

127:                                              ; preds = %119
  %128 = load i32, ptr %69, align 8, !tbaa !38
  %129 = icmp eq i32 %128, 0
  br i1 %129, label %130, label %136

130:                                              ; preds = %127
  %131 = shl i64 %124, 32
  %132 = ashr exact i64 %131, 32
  %133 = call ptr @malloc(i64 noundef %132) #10
  store ptr %133, ptr %68, align 8, !tbaa !37
  %134 = icmp eq ptr %133, null
  br i1 %134, label %531, label %135

135:                                              ; preds = %130
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %133, ptr noundef align 1 %79, i64 noundef %132, i1 noundef false) #9
  store i32 %125, ptr %69, align 8, !tbaa !38
  br label %136

136:                                              ; preds = %127, %135, %119
  %137 = getelementptr inbounds %struct.libusb_interface, ptr %61, i64 %78
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %6) #9
  %138 = getelementptr inbounds i8, ptr %137, i64 8
  store i32 0, ptr %138, align 8, !tbaa !43
  br label %139

139:                                              ; preds = %514, %136
  %140 = phi i32 [ 0, %136 ], [ %506, %514 ]
  %141 = phi i32 [ %120, %136 ], [ %507, %514 ]
  %142 = phi ptr [ %121, %136 ], [ %508, %514 ]
  %143 = icmp sgt i32 %141, 8
  br i1 %143, label %144, label %520

144:                                              ; preds = %139
  %145 = load ptr, ptr %137, align 8, !tbaa !46
  %146 = load i32, ptr %138, align 8, !tbaa !43
  %147 = add nsw i32 %146, 1
  %148 = sext i32 %147 to i64
  %149 = mul nsw i64 %148, 40
  %150 = call ptr @realloc(ptr noundef %145, i64 noundef %149) #11
  %151 = icmp eq ptr %150, null
  br i1 %151, label %518, label %152

152:                                              ; preds = %144
  store ptr %150, ptr %137, align 8, !tbaa !46
  %153 = load i32, ptr %138, align 8, !tbaa !43
  %154 = sext i32 %153 to i64
  %155 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %150, i64 %154
  %156 = add nsw i32 %153, 1
  store i32 %156, ptr %138, align 8, !tbaa !43
  br label %157

157:                                              ; preds = %173, %152
  %158 = phi ptr [ %174, %173 ], [ %155, %152 ]
  %159 = phi ptr [ %175, %173 ], [ %142, %152 ]
  %160 = phi ptr [ %176, %173 ], [ @.str.7, %152 ]
  %161 = load i8, ptr %160, align 1, !tbaa !6
  switch i8 %161, label %173 [
    i8 0, label %177
    i8 98, label %169
    i8 119, label %162
  ]

162:                                              ; preds = %157
  %163 = ptrtoint ptr %158 to i64
  %164 = and i64 %163, 1
  %165 = getelementptr inbounds i8, ptr %158, i64 %164
  %166 = load i16, ptr %159, align 1
  store i16 %166, ptr %165, align 2, !tbaa !9
  %167 = getelementptr inbounds i8, ptr %159, i64 2
  %168 = getelementptr inbounds i8, ptr %165, i64 2
  br label %173

169:                                              ; preds = %157
  %170 = getelementptr inbounds i8, ptr %159, i64 1
  %171 = load i8, ptr %159, align 1, !tbaa !6
  %172 = getelementptr inbounds i8, ptr %158, i64 1
  store i8 %171, ptr %158, align 1, !tbaa !6
  br label %173

173:                                              ; preds = %169, %162, %157
  %174 = phi ptr [ %168, %162 ], [ %172, %169 ], [ %158, %157 ]
  %175 = phi ptr [ %167, %162 ], [ %170, %169 ], [ %159, %157 ]
  %176 = getelementptr inbounds i8, ptr %160, i64 1
  br label %157, !llvm.loop !11

177:                                              ; preds = %157
  %178 = getelementptr inbounds i8, ptr %155, i64 24
  %179 = getelementptr inbounds i8, ptr %155, i64 32
  %180 = getelementptr inbounds i8, ptr %155, i64 16
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(20) %180, i8 0, i64 20, i1 false)
  %181 = load i8, ptr %155, align 8, !tbaa !47
  %182 = zext i8 %181 to i32
  %183 = zext i8 %181 to i64
  %184 = getelementptr inbounds i8, ptr %142, i64 %183
  %185 = add nsw i32 %140, %182
  %186 = sub nsw i32 %141, %182
  %187 = icmp sgt i32 %186, 1
  br i1 %187, label %188, label %225

188:                                              ; preds = %177, %219
  %189 = phi ptr [ %221, %219 ], [ %184, %177 ]
  %190 = phi i32 [ %223, %219 ], [ %186, %177 ]
  %191 = phi i32 [ %222, %219 ], [ %185, %177 ]
  br label %192

192:                                              ; preds = %208, %188
  %193 = phi ptr [ %209, %208 ], [ %6, %188 ]
  %194 = phi ptr [ %210, %208 ], [ %189, %188 ]
  %195 = phi ptr [ %211, %208 ], [ @.str.5, %188 ]
  %196 = load i8, ptr %195, align 1, !tbaa !6
  switch i8 %196, label %208 [
    i8 0, label %212
    i8 98, label %204
    i8 119, label %197
  ]

197:                                              ; preds = %192
  %198 = ptrtoint ptr %193 to i64
  %199 = and i64 %198, 1
  %200 = getelementptr inbounds i8, ptr %193, i64 %199
  %201 = load i16, ptr %194, align 1
  store i16 %201, ptr %200, align 2, !tbaa !9
  %202 = getelementptr inbounds i8, ptr %194, i64 2
  %203 = getelementptr inbounds i8, ptr %200, i64 2
  br label %208

204:                                              ; preds = %192
  %205 = getelementptr inbounds i8, ptr %194, i64 1
  %206 = load i8, ptr %194, align 1, !tbaa !6
  %207 = getelementptr inbounds i8, ptr %193, i64 1
  store i8 %206, ptr %193, align 1, !tbaa !6
  br label %208

208:                                              ; preds = %204, %197, %192
  %209 = phi ptr [ %203, %197 ], [ %207, %204 ], [ %193, %192 ]
  %210 = phi ptr [ %202, %197 ], [ %205, %204 ], [ %194, %192 ]
  %211 = getelementptr inbounds i8, ptr %195, i64 1
  br label %192, !llvm.loop !11

212:                                              ; preds = %192
  %213 = load i8, ptr %6, align 1, !tbaa !39
  %214 = zext i8 %213 to i32
  %215 = icmp ult i8 %213, 2
  br i1 %215, label %216, label %217

216:                                              ; preds = %212
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.8, i32 noundef %214) #9
  br label %518

217:                                              ; preds = %212
  %218 = load i8, ptr %75, align 1, !tbaa !41
  switch i8 %218, label %219 [
    i8 5, label %225
    i8 4, label %225
    i8 2, label %225
    i8 1, label %225
  ]

219:                                              ; preds = %217
  %220 = zext i8 %213 to i64
  %221 = getelementptr inbounds i8, ptr %189, i64 %220
  %222 = add nsw i32 %191, %214
  %223 = sub nsw i32 %190, %214
  %224 = icmp sgt i32 %223, 1
  br i1 %224, label %188, label %225, !llvm.loop !50

225:                                              ; preds = %219, %217, %217, %217, %217, %177
  %226 = phi i32 [ %185, %177 ], [ %222, %219 ], [ %191, %217 ], [ %191, %217 ], [ %191, %217 ], [ %191, %217 ]
  %227 = phi i32 [ %186, %177 ], [ %223, %219 ], [ %190, %217 ], [ %190, %217 ], [ %190, %217 ], [ %190, %217 ]
  %228 = phi ptr [ %184, %177 ], [ %221, %219 ], [ %189, %217 ], [ %189, %217 ], [ %189, %217 ], [ %189, %217 ]
  %229 = phi i1 [ false, %177 ], [ false, %219 ], [ true, %217 ], [ true, %217 ], [ true, %217 ], [ true, %217 ]
  %230 = ptrtoint ptr %228 to i64
  %231 = ptrtoint ptr %184 to i64
  %232 = sub i64 %230, %231
  %233 = trunc i64 %232 to i32
  %234 = icmp eq i32 %233, 0
  br i1 %234, label %241, label %235

235:                                              ; preds = %225
  %236 = shl i64 %232, 32
  %237 = ashr exact i64 %236, 32
  %238 = call ptr @malloc(i64 noundef %237) #10
  store ptr %238, ptr %178, align 8, !tbaa !51
  %239 = icmp eq ptr %238, null
  br i1 %239, label %518, label %240

240:                                              ; preds = %235
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %238, ptr noundef align 1 %184, i64 noundef %237, i1 noundef false) #9
  store i32 %233, ptr %179, align 8, !tbaa !52
  br label %241

241:                                              ; preds = %240, %225
  br i1 %229, label %242, label %266

242:                                              ; preds = %241, %258
  %243 = phi ptr [ %259, %258 ], [ %6, %241 ]
  %244 = phi ptr [ %260, %258 ], [ %228, %241 ]
  %245 = phi ptr [ %261, %258 ], [ @.str.5, %241 ]
  %246 = load i8, ptr %245, align 1, !tbaa !6
  switch i8 %246, label %258 [
    i8 0, label %262
    i8 98, label %254
    i8 119, label %247
  ]

247:                                              ; preds = %242
  %248 = ptrtoint ptr %243 to i64
  %249 = and i64 %248, 1
  %250 = getelementptr inbounds i8, ptr %243, i64 %249
  %251 = load i16, ptr %244, align 1
  store i16 %251, ptr %250, align 2, !tbaa !9
  %252 = getelementptr inbounds i8, ptr %244, i64 2
  %253 = getelementptr inbounds i8, ptr %250, i64 2
  br label %258

254:                                              ; preds = %242
  %255 = getelementptr inbounds i8, ptr %244, i64 1
  %256 = load i8, ptr %244, align 1, !tbaa !6
  %257 = getelementptr inbounds i8, ptr %243, i64 1
  store i8 %256, ptr %243, align 1, !tbaa !6
  br label %258

258:                                              ; preds = %254, %247, %242
  %259 = phi ptr [ %253, %247 ], [ %257, %254 ], [ %243, %242 ]
  %260 = phi ptr [ %252, %247 ], [ %255, %254 ], [ %244, %242 ]
  %261 = getelementptr inbounds i8, ptr %245, i64 1
  br label %242, !llvm.loop !11

262:                                              ; preds = %242
  %263 = load i8, ptr %75, align 1, !tbaa !41
  %264 = add i8 %263, -1
  %265 = icmp ult i8 %264, 2
  br i1 %265, label %520, label %266

266:                                              ; preds = %262, %241
  %267 = getelementptr inbounds i8, ptr %155, i64 4
  %268 = load i8, ptr %267, align 4, !tbaa !53
  %269 = icmp ugt i8 %268, 32
  br i1 %269, label %270, label %272

270:                                              ; preds = %266
  %271 = zext i8 %268 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.9, i32 noundef %271) #9
  br label %518

272:                                              ; preds = %266
  %273 = icmp eq i8 %268, 0
  br i1 %273, label %505, label %274

274:                                              ; preds = %272
  %275 = zext nneg i8 %268 to i64
  %276 = shl nuw nsw i64 %275, 5
  %277 = call ptr @malloc(i64 noundef %276) #10
  store ptr %277, ptr %180, align 8, !tbaa !54
  %278 = icmp eq ptr %277, null
  br i1 %278, label %518, label %279

279:                                              ; preds = %274
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %277, i8 noundef 0, i64 noundef %276, i1 noundef false) #9
  br label %280

280:                                              ; preds = %495, %279
  %281 = phi i64 [ 0, %279 ], [ %501, %495 ]
  %282 = phi ptr [ %228, %279 ], [ %498, %495 ]
  %283 = phi i32 [ %227, %279 ], [ %500, %495 ]
  %284 = phi i32 [ %226, %279 ], [ %499, %495 ]
  br label %285

285:                                              ; preds = %301, %280
  %286 = phi ptr [ %302, %301 ], [ %6, %280 ]
  %287 = phi ptr [ %303, %301 ], [ %282, %280 ]
  %288 = phi ptr [ %304, %301 ], [ @.str.5, %280 ]
  %289 = load i8, ptr %288, align 1, !tbaa !6
  switch i8 %289, label %301 [
    i8 0, label %305
    i8 98, label %297
    i8 119, label %290
  ]

290:                                              ; preds = %285
  %291 = ptrtoint ptr %286 to i64
  %292 = and i64 %291, 1
  %293 = getelementptr inbounds i8, ptr %286, i64 %292
  %294 = load i16, ptr %287, align 1
  store i16 %294, ptr %293, align 2, !tbaa !9
  %295 = getelementptr inbounds i8, ptr %287, i64 2
  %296 = getelementptr inbounds i8, ptr %293, i64 2
  br label %301

297:                                              ; preds = %285
  %298 = getelementptr inbounds i8, ptr %287, i64 1
  %299 = load i8, ptr %287, align 1, !tbaa !6
  %300 = getelementptr inbounds i8, ptr %286, i64 1
  store i8 %299, ptr %286, align 1, !tbaa !6
  br label %301

301:                                              ; preds = %297, %290, %285
  %302 = phi ptr [ %296, %290 ], [ %300, %297 ], [ %286, %285 ]
  %303 = phi ptr [ %295, %290 ], [ %298, %297 ], [ %287, %285 ]
  %304 = getelementptr inbounds i8, ptr %288, i64 1
  br label %285, !llvm.loop !11

305:                                              ; preds = %285
  %306 = load i8, ptr %6, align 1, !tbaa !39
  %307 = zext i8 %306 to i32
  %308 = icmp slt i32 %283, %307
  br i1 %308, label %309, label %310

309:                                              ; preds = %305
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.10) #9
  br label %518

310:                                              ; preds = %305
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %5) #9
  br label %311

311:                                              ; preds = %327, %310
  %312 = phi ptr [ %328, %327 ], [ %5, %310 ]
  %313 = phi ptr [ %329, %327 ], [ %282, %310 ]
  %314 = phi ptr [ %330, %327 ], [ @.str.5, %310 ]
  %315 = load i8, ptr %314, align 1, !tbaa !6
  switch i8 %315, label %327 [
    i8 0, label %331
    i8 98, label %323
    i8 119, label %316
  ]

316:                                              ; preds = %311
  %317 = ptrtoint ptr %312 to i64
  %318 = and i64 %317, 1
  %319 = getelementptr inbounds i8, ptr %312, i64 %318
  %320 = load i16, ptr %313, align 1
  store i16 %320, ptr %319, align 2, !tbaa !9
  %321 = getelementptr inbounds i8, ptr %313, i64 2
  %322 = getelementptr inbounds i8, ptr %319, i64 2
  br label %327

323:                                              ; preds = %311
  %324 = getelementptr inbounds i8, ptr %313, i64 1
  %325 = load i8, ptr %313, align 1, !tbaa !6
  %326 = getelementptr inbounds i8, ptr %312, i64 1
  store i8 %325, ptr %312, align 1, !tbaa !6
  br label %327

327:                                              ; preds = %323, %316, %311
  %328 = phi ptr [ %322, %316 ], [ %326, %323 ], [ %312, %311 ]
  %329 = phi ptr [ %321, %316 ], [ %324, %323 ], [ %313, %311 ]
  %330 = getelementptr inbounds i8, ptr %314, i64 1
  br label %311, !llvm.loop !11

331:                                              ; preds = %311
  %332 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %277, i64 %281
  %333 = load i8, ptr %5, align 1, !tbaa !39
  %334 = zext i8 %333 to i32
  %335 = icmp slt i32 %283, %334
  br i1 %335, label %336, label %337

336:                                              ; preds = %331
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.10) #9
  br label %493

337:                                              ; preds = %331
  %338 = load i8, ptr %76, align 1, !tbaa !41
  %339 = icmp eq i8 %338, 5
  br i1 %339, label %342, label %340

340:                                              ; preds = %337
  %341 = zext i8 %338 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.11, i32 noundef %341, i32 noundef 5) #9
  br label %495

342:                                              ; preds = %337
  %343 = icmp ugt i8 %333, 8
  br i1 %343, label %344, label %385

344:                                              ; preds = %342
  br i1 %8, label %345, label %365

345:                                              ; preds = %344, %361
  %346 = phi ptr [ %362, %361 ], [ %332, %344 ]
  %347 = phi ptr [ %363, %361 ], [ %282, %344 ]
  %348 = phi ptr [ %364, %361 ], [ @.str.12, %344 ]
  %349 = load i8, ptr %348, align 1, !tbaa !6
  switch i8 %349, label %361 [
    i8 0, label %428
    i8 98, label %357
    i8 119, label %350
  ]

350:                                              ; preds = %345
  %351 = ptrtoint ptr %346 to i64
  %352 = and i64 %351, 1
  %353 = getelementptr inbounds i8, ptr %346, i64 %352
  %354 = load i16, ptr %347, align 1
  store i16 %354, ptr %353, align 2, !tbaa !9
  %355 = getelementptr inbounds i8, ptr %347, i64 2
  %356 = getelementptr inbounds i8, ptr %353, i64 2
  br label %361

357:                                              ; preds = %345
  %358 = getelementptr inbounds i8, ptr %347, i64 1
  %359 = load i8, ptr %347, align 1, !tbaa !6
  %360 = getelementptr inbounds i8, ptr %346, i64 1
  store i8 %359, ptr %346, align 1, !tbaa !6
  br label %361

361:                                              ; preds = %357, %350, %345
  %362 = phi ptr [ %356, %350 ], [ %360, %357 ], [ %346, %345 ]
  %363 = phi ptr [ %355, %350 ], [ %358, %357 ], [ %347, %345 ]
  %364 = getelementptr inbounds i8, ptr %348, i64 1
  br label %345, !llvm.loop !11

365:                                              ; preds = %344, %381
  %366 = phi ptr [ %382, %381 ], [ %332, %344 ]
  %367 = phi ptr [ %383, %381 ], [ %282, %344 ]
  %368 = phi ptr [ %384, %381 ], [ @.str.12, %344 ]
  %369 = load i8, ptr %368, align 1, !tbaa !6
  switch i8 %369, label %381 [
    i8 0, label %428
    i8 98, label %370
    i8 119, label %374
  ]

370:                                              ; preds = %365
  %371 = getelementptr inbounds i8, ptr %367, i64 1
  %372 = load i8, ptr %367, align 1, !tbaa !6
  %373 = getelementptr inbounds i8, ptr %366, i64 1
  store i8 %372, ptr %366, align 1, !tbaa !6
  br label %381

374:                                              ; preds = %365
  %375 = ptrtoint ptr %366 to i64
  %376 = and i64 %375, 1
  %377 = getelementptr inbounds i8, ptr %366, i64 %376
  %378 = load i16, ptr %367, align 1
  store i16 %378, ptr %377, align 1
  %379 = getelementptr inbounds i8, ptr %367, i64 2
  %380 = getelementptr inbounds i8, ptr %377, i64 2
  br label %381

381:                                              ; preds = %374, %370, %365
  %382 = phi ptr [ %380, %374 ], [ %373, %370 ], [ %366, %365 ]
  %383 = phi ptr [ %379, %374 ], [ %371, %370 ], [ %367, %365 ]
  %384 = getelementptr inbounds i8, ptr %368, i64 1
  br label %365, !llvm.loop !11

385:                                              ; preds = %342
  %386 = icmp ugt i8 %333, 6
  br i1 %386, label %387, label %428

387:                                              ; preds = %385
  br i1 %8, label %388, label %408

388:                                              ; preds = %387, %404
  %389 = phi ptr [ %405, %404 ], [ %332, %387 ]
  %390 = phi ptr [ %406, %404 ], [ %282, %387 ]
  %391 = phi ptr [ %407, %404 ], [ @.str.13, %387 ]
  %392 = load i8, ptr %391, align 1, !tbaa !6
  switch i8 %392, label %404 [
    i8 0, label %428
    i8 98, label %400
    i8 119, label %393
  ]

393:                                              ; preds = %388
  %394 = ptrtoint ptr %389 to i64
  %395 = and i64 %394, 1
  %396 = getelementptr inbounds i8, ptr %389, i64 %395
  %397 = load i16, ptr %390, align 1
  store i16 %397, ptr %396, align 2, !tbaa !9
  %398 = getelementptr inbounds i8, ptr %390, i64 2
  %399 = getelementptr inbounds i8, ptr %396, i64 2
  br label %404

400:                                              ; preds = %388
  %401 = getelementptr inbounds i8, ptr %390, i64 1
  %402 = load i8, ptr %390, align 1, !tbaa !6
  %403 = getelementptr inbounds i8, ptr %389, i64 1
  store i8 %402, ptr %389, align 1, !tbaa !6
  br label %404

404:                                              ; preds = %400, %393, %388
  %405 = phi ptr [ %399, %393 ], [ %403, %400 ], [ %389, %388 ]
  %406 = phi ptr [ %398, %393 ], [ %401, %400 ], [ %390, %388 ]
  %407 = getelementptr inbounds i8, ptr %391, i64 1
  br label %388, !llvm.loop !11

408:                                              ; preds = %387, %424
  %409 = phi ptr [ %425, %424 ], [ %332, %387 ]
  %410 = phi ptr [ %426, %424 ], [ %282, %387 ]
  %411 = phi ptr [ %427, %424 ], [ @.str.13, %387 ]
  %412 = load i8, ptr %411, align 1, !tbaa !6
  switch i8 %412, label %424 [
    i8 0, label %428
    i8 98, label %413
    i8 119, label %417
  ]

413:                                              ; preds = %408
  %414 = getelementptr inbounds i8, ptr %410, i64 1
  %415 = load i8, ptr %410, align 1, !tbaa !6
  %416 = getelementptr inbounds i8, ptr %409, i64 1
  store i8 %415, ptr %409, align 1, !tbaa !6
  br label %424

417:                                              ; preds = %408
  %418 = ptrtoint ptr %409 to i64
  %419 = and i64 %418, 1
  %420 = getelementptr inbounds i8, ptr %409, i64 %419
  %421 = load i16, ptr %410, align 1
  store i16 %421, ptr %420, align 1
  %422 = getelementptr inbounds i8, ptr %410, i64 2
  %423 = getelementptr inbounds i8, ptr %420, i64 2
  br label %424

424:                                              ; preds = %417, %413, %408
  %425 = phi ptr [ %423, %417 ], [ %416, %413 ], [ %409, %408 ]
  %426 = phi ptr [ %422, %417 ], [ %414, %413 ], [ %410, %408 ]
  %427 = getelementptr inbounds i8, ptr %411, i64 1
  br label %408, !llvm.loop !11

428:                                              ; preds = %408, %388, %365, %345, %385
  %429 = load i8, ptr %5, align 1, !tbaa !39
  %430 = zext i8 %429 to i32
  %431 = zext i8 %429 to i64
  %432 = getelementptr inbounds i8, ptr %282, i64 %431
  %433 = sub nsw i32 %283, %430
  %434 = icmp sgt i32 %433, 1
  br i1 %434, label %435, label %472

435:                                              ; preds = %428, %466
  %436 = phi i32 [ %470, %466 ], [ %430, %428 ]
  %437 = phi ptr [ %468, %466 ], [ %432, %428 ]
  %438 = phi i32 [ %469, %466 ], [ %433, %428 ]
  br label %439

439:                                              ; preds = %455, %435
  %440 = phi ptr [ %456, %455 ], [ %5, %435 ]
  %441 = phi ptr [ %457, %455 ], [ %437, %435 ]
  %442 = phi ptr [ %458, %455 ], [ @.str.5, %435 ]
  %443 = load i8, ptr %442, align 1, !tbaa !6
  switch i8 %443, label %455 [
    i8 0, label %459
    i8 98, label %451
    i8 119, label %444
  ]

444:                                              ; preds = %439
  %445 = ptrtoint ptr %440 to i64
  %446 = and i64 %445, 1
  %447 = getelementptr inbounds i8, ptr %440, i64 %446
  %448 = load i16, ptr %441, align 1
  store i16 %448, ptr %447, align 2, !tbaa !9
  %449 = getelementptr inbounds i8, ptr %441, i64 2
  %450 = getelementptr inbounds i8, ptr %447, i64 2
  br label %455

451:                                              ; preds = %439
  %452 = getelementptr inbounds i8, ptr %441, i64 1
  %453 = load i8, ptr %441, align 1, !tbaa !6
  %454 = getelementptr inbounds i8, ptr %440, i64 1
  store i8 %453, ptr %440, align 1, !tbaa !6
  br label %455

455:                                              ; preds = %451, %444, %439
  %456 = phi ptr [ %450, %444 ], [ %454, %451 ], [ %440, %439 ]
  %457 = phi ptr [ %449, %444 ], [ %452, %451 ], [ %441, %439 ]
  %458 = getelementptr inbounds i8, ptr %442, i64 1
  br label %439, !llvm.loop !11

459:                                              ; preds = %439
  %460 = load i8, ptr %5, align 1, !tbaa !39
  %461 = zext i8 %460 to i32
  %462 = icmp ult i8 %460, 2
  br i1 %462, label %463, label %464

463:                                              ; preds = %459
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.14, i32 noundef %461) #9
  br label %493

464:                                              ; preds = %459
  %465 = load i8, ptr %76, align 1, !tbaa !41
  switch i8 %465, label %466 [
    i8 5, label %472
    i8 4, label %472
    i8 2, label %472
    i8 1, label %472
  ]

466:                                              ; preds = %464
  %467 = zext i8 %460 to i64
  %468 = getelementptr inbounds i8, ptr %437, i64 %467
  %469 = sub nsw i32 %438, %461
  %470 = add nuw nsw i32 %436, %461
  %471 = icmp sgt i32 %469, 1
  br i1 %471, label %435, label %472, !llvm.loop !55

472:                                              ; preds = %466, %464, %464, %464, %464, %428
  %473 = phi ptr [ %432, %428 ], [ %437, %464 ], [ %437, %464 ], [ %437, %464 ], [ %437, %464 ], [ %468, %466 ]
  %474 = phi i32 [ %430, %428 ], [ %436, %464 ], [ %436, %464 ], [ %436, %464 ], [ %436, %464 ], [ %470, %466 ]
  %475 = ptrtoint ptr %473 to i64
  %476 = ptrtoint ptr %432 to i64
  %477 = sub i64 %475, %476
  %478 = trunc i64 %477 to i32
  %479 = icmp eq i32 %478, 0
  br i1 %479, label %480, label %483

480:                                              ; preds = %472
  %481 = getelementptr inbounds i8, ptr %332, i64 16
  store ptr null, ptr %481, align 8, !tbaa !56
  %482 = getelementptr inbounds i8, ptr %332, i64 24
  store i32 0, ptr %482, align 8, !tbaa !58
  br label %495

483:                                              ; preds = %472
  %484 = shl i64 %477, 32
  %485 = ashr exact i64 %484, 32
  %486 = call ptr @malloc(i64 noundef %485) #10
  %487 = getelementptr inbounds i8, ptr %332, i64 16
  store ptr %486, ptr %487, align 8, !tbaa !56
  %488 = icmp eq ptr %486, null
  br i1 %488, label %489, label %491

489:                                              ; preds = %483
  %490 = getelementptr inbounds i8, ptr %332, i64 24
  store i32 0, ptr %490, align 8, !tbaa !58
  br label %493

491:                                              ; preds = %483
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %486, ptr noundef align 1 %432, i64 noundef %485, i1 noundef false) #9
  %492 = getelementptr inbounds i8, ptr %332, i64 24
  store i32 %478, ptr %492, align 8, !tbaa !58
  br label %495

493:                                              ; preds = %489, %463, %336
  %494 = phi i32 [ -11, %489 ], [ -1, %463 ], [ -1, %336 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %5) #9
  br label %518

495:                                              ; preds = %491, %480, %340
  %496 = phi i32 [ 0, %340 ], [ %474, %491 ], [ %474, %480 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %5) #9
  %497 = zext nneg i32 %496 to i64
  %498 = getelementptr inbounds i8, ptr %282, i64 %497
  %499 = add nsw i32 %496, %284
  %500 = sub nsw i32 %283, %496
  %501 = add nuw nsw i64 %281, 1
  %502 = load i8, ptr %267, align 4, !tbaa !53
  %503 = zext i8 %502 to i64
  %504 = icmp ult i64 %501, %503
  br i1 %504, label %280, label %505, !llvm.loop !59

505:                                              ; preds = %495, %272
  %506 = phi i32 [ %226, %272 ], [ %499, %495 ]
  %507 = phi i32 [ %227, %272 ], [ %500, %495 ]
  %508 = phi ptr [ %228, %272 ], [ %498, %495 ]
  %509 = icmp slt i32 %507, 9
  br i1 %509, label %520, label %510

510:                                              ; preds = %505
  %511 = getelementptr inbounds i8, ptr %508, i64 1
  %512 = load i8, ptr %511, align 1, !tbaa !60
  %513 = icmp eq i8 %512, 4
  br i1 %513, label %514, label %520

514:                                              ; preds = %510
  %515 = getelementptr inbounds i8, ptr %508, i64 3
  %516 = load i8, ptr %515, align 1, !tbaa !61
  %517 = icmp eq i8 %516, 0
  br i1 %517, label %520, label %139

518:                                              ; preds = %144, %235, %274, %216, %270, %309, %493
  %519 = phi i32 [ -1, %270 ], [ -1, %216 ], [ %494, %493 ], [ -1, %309 ], [ -11, %274 ], [ -11, %235 ], [ -11, %144 ]
  call fastcc void @clear_interface(ptr noundef nonnull %137)
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %6) #9
  br label %531

520:                                              ; preds = %139, %262, %505, %510, %514
  %521 = phi i32 [ %506, %514 ], [ %226, %262 ], [ %506, %510 ], [ %506, %505 ], [ %140, %139 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %6) #9
  %522 = icmp slt i32 %521, 0
  br i1 %522, label %531, label %523

523:                                              ; preds = %520
  %524 = zext nneg i32 %521 to i64
  %525 = getelementptr inbounds i8, ptr %121, i64 %524
  %526 = sub nsw i32 %120, %521
  %527 = add nuw nsw i64 %78, 1
  %528 = load i8, ptr %53, align 4, !tbaa !34
  %529 = zext i8 %528 to i64
  %530 = icmp ult i64 %527, %529
  br i1 %530, label %77, label %554, !llvm.loop !62

531:                                              ; preds = %130, %520, %111, %518
  %532 = phi i32 [ %519, %518 ], [ -1, %111 ], [ -11, %130 ], [ %521, %520 ]
  %533 = load ptr, ptr %62, align 8, !tbaa !35
  %534 = icmp eq ptr %533, null
  br i1 %534, label %550, label %535

535:                                              ; preds = %531
  %536 = load i8, ptr %53, align 4, !tbaa !34
  %537 = icmp eq i8 %536, 0
  br i1 %537, label %548, label %538

538:                                              ; preds = %535, %538
  %539 = phi i64 [ %542, %538 ], [ 0, %535 ]
  %540 = load ptr, ptr %62, align 8, !tbaa !35
  %541 = getelementptr inbounds %struct.libusb_interface, ptr %540, i64 %539
  call fastcc void @clear_interface(ptr noundef %541)
  %542 = add nuw nsw i64 %539, 1
  %543 = load i8, ptr %53, align 4, !tbaa !34
  %544 = zext i8 %543 to i64
  %545 = icmp ult i64 %542, %544
  br i1 %545, label %538, label %546, !llvm.loop !63

546:                                              ; preds = %538
  %547 = load ptr, ptr %62, align 8, !tbaa !35
  br label %548

548:                                              ; preds = %546, %535
  %549 = phi ptr [ %547, %546 ], [ %533, %535 ]
  call void @free(ptr noundef %549)
  br label %550

550:                                              ; preds = %548, %531
  %551 = load ptr, ptr %68, align 8, !tbaa !37
  %552 = icmp eq ptr %551, null
  br i1 %552, label %554, label %553

553:                                              ; preds = %550
  call void @free(ptr noundef nonnull %551)
  br label %554

554:                                              ; preds = %523, %64, %553, %550, %58, %56
  %555 = phi i32 [ -1, %56 ], [ -11, %58 ], [ %532, %550 ], [ %532, %553 ], [ %67, %64 ], [ %526, %523 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %7) #9
  ret i32 %555
}

declare void @usbi_log(ptr noundef, i32 noundef, ptr noundef, ptr noundef, ...) local_unnamed_addr #4

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr nocapture noundef) local_unnamed_addr #5

; Function Attrs: nounwind uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_config_descriptor(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2) local_unnamed_addr #2 {
  %4 = alloca [8 x i8], align 1
  %5 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %4) #9
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %5) #9
  store i32 0, ptr %5, align 4, !tbaa !13
  %6 = getelementptr inbounds i8, ptr %0, i64 82
  %7 = load i8, ptr %6, align 2, !tbaa !64
  %8 = icmp ugt i8 %7, %1
  br i1 %8, label %9, label %88

9:                                                ; preds = %3
  %10 = tail call dereferenceable_or_null(40) ptr @malloc(i64 noundef 40) #10
  %11 = icmp eq ptr %10, null
  br i1 %11, label %88, label %12

12:                                               ; preds = %9
  %13 = load ptr, ptr @usbi_backend, align 8, !tbaa !15
  %14 = getelementptr inbounds i8, ptr %13, i64 64
  %15 = load ptr, ptr %14, align 8, !tbaa !65
  %16 = call i32 %15(ptr noundef nonnull %0, i8 noundef zeroext %1, ptr noundef nonnull %4, i64 noundef 8, ptr noundef nonnull %5) #9
  %17 = icmp slt i32 %16, 0
  br i1 %17, label %84, label %18

18:                                               ; preds = %12
  %19 = load i32, ptr %5, align 4, !tbaa !13
  %20 = icmp eq i32 %19, 0
  br i1 %20, label %21, label %41

21:                                               ; preds = %18, %37
  %22 = phi ptr [ %38, %37 ], [ %10, %18 ]
  %23 = phi ptr [ %39, %37 ], [ %4, %18 ]
  %24 = phi ptr [ %40, %37 ], [ @.str, %18 ]
  %25 = load i8, ptr %24, align 1, !tbaa !6
  switch i8 %25, label %37 [
    i8 0, label %61
    i8 98, label %33
    i8 119, label %26
  ]

26:                                               ; preds = %21
  %27 = ptrtoint ptr %22 to i64
  %28 = and i64 %27, 1
  %29 = getelementptr inbounds i8, ptr %22, i64 %28
  %30 = load i16, ptr %23, align 1
  store i16 %30, ptr %29, align 2, !tbaa !9
  %31 = getelementptr inbounds i8, ptr %23, i64 2
  %32 = getelementptr inbounds i8, ptr %29, i64 2
  br label %37

33:                                               ; preds = %21
  %34 = getelementptr inbounds i8, ptr %23, i64 1
  %35 = load i8, ptr %23, align 1, !tbaa !6
  %36 = getelementptr inbounds i8, ptr %22, i64 1
  store i8 %35, ptr %22, align 1, !tbaa !6
  br label %37

37:                                               ; preds = %33, %26, %21
  %38 = phi ptr [ %32, %26 ], [ %36, %33 ], [ %22, %21 ]
  %39 = phi ptr [ %31, %26 ], [ %34, %33 ], [ %23, %21 ]
  %40 = getelementptr inbounds i8, ptr %24, i64 1
  br label %21, !llvm.loop !11

41:                                               ; preds = %18, %57
  %42 = phi ptr [ %58, %57 ], [ %10, %18 ]
  %43 = phi ptr [ %59, %57 ], [ %4, %18 ]
  %44 = phi ptr [ %60, %57 ], [ @.str, %18 ]
  %45 = load i8, ptr %44, align 1, !tbaa !6
  switch i8 %45, label %57 [
    i8 0, label %61
    i8 98, label %46
    i8 119, label %50
  ]

46:                                               ; preds = %41
  %47 = getelementptr inbounds i8, ptr %43, i64 1
  %48 = load i8, ptr %43, align 1, !tbaa !6
  %49 = getelementptr inbounds i8, ptr %42, i64 1
  store i8 %48, ptr %42, align 1, !tbaa !6
  br label %57

50:                                               ; preds = %41
  %51 = ptrtoint ptr %42 to i64
  %52 = and i64 %51, 1
  %53 = getelementptr inbounds i8, ptr %42, i64 %52
  %54 = load i16, ptr %43, align 1
  store i16 %54, ptr %53, align 1
  %55 = getelementptr inbounds i8, ptr %43, i64 2
  %56 = getelementptr inbounds i8, ptr %53, i64 2
  br label %57

57:                                               ; preds = %50, %46, %41
  %58 = phi ptr [ %56, %50 ], [ %49, %46 ], [ %42, %41 ]
  %59 = phi ptr [ %55, %50 ], [ %47, %46 ], [ %43, %41 ]
  %60 = getelementptr inbounds i8, ptr %44, i64 1
  br label %41, !llvm.loop !11

61:                                               ; preds = %41, %21
  %62 = getelementptr inbounds i8, ptr %10, i64 2
  %63 = load i16, ptr %62, align 2, !tbaa !23
  %64 = zext i16 %63 to i64
  %65 = call ptr @malloc(i64 noundef %64) #10
  %66 = icmp eq ptr %65, null
  br i1 %66, label %84, label %67

67:                                               ; preds = %61
  store i32 0, ptr %5, align 4, !tbaa !13
  %68 = load ptr, ptr %14, align 8, !tbaa !65
  %69 = call i32 %68(ptr noundef %0, i8 noundef zeroext %1, ptr noundef nonnull %65, i64 noundef %64, ptr noundef nonnull %5) #9
  %70 = icmp slt i32 %69, 0
  br i1 %70, label %86, label %71

71:                                               ; preds = %67
  %72 = getelementptr inbounds i8, ptr %0, i64 72
  %73 = load ptr, ptr %72, align 8, !tbaa !26
  %74 = load i32, ptr %5, align 4, !tbaa !13
  %75 = call fastcc i32 @parse_configuration(ptr noundef %73, ptr noundef nonnull %10, ptr noundef nonnull %65, i32 noundef %74)
  %76 = icmp slt i32 %75, 0
  br i1 %76, label %77, label %79

77:                                               ; preds = %71
  %78 = load ptr, ptr %72, align 8, !tbaa !26
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %78, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_config_descriptor, ptr noundef nonnull @.str.1, i32 noundef %75) #9
  br label %86

79:                                               ; preds = %71
  %80 = icmp eq i32 %75, 0
  br i1 %80, label %83, label %81

81:                                               ; preds = %79
  %82 = load ptr, ptr %72, align 8, !tbaa !26
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %82, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_get_config_descriptor, ptr noundef nonnull @.str.2) #9
  br label %83

83:                                               ; preds = %79, %81
  call void @free(ptr noundef nonnull %65)
  store ptr %10, ptr %2, align 8, !tbaa !32
  br label %88

84:                                               ; preds = %12, %61
  %85 = phi i32 [ -11, %61 ], [ %16, %12 ]
  call void @free(ptr noundef nonnull %10)
  br label %88

86:                                               ; preds = %77, %67
  %87 = phi i32 [ %69, %67 ], [ %75, %77 ]
  call void @free(ptr noundef nonnull %10)
  call void @free(ptr noundef nonnull %65)
  br label %88

88:                                               ; preds = %84, %86, %9, %3, %83
  %89 = phi i32 [ 0, %83 ], [ -5, %3 ], [ -11, %9 ], [ %87, %86 ], [ %85, %84 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #9
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %4) #9
  ret i32 %89
}

; Function Attrs: nounwind uwtable
define hidden i32 @usbi_get_config_index_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2) local_unnamed_addr #2 {
  %4 = alloca [6 x i8], align 1
  %5 = alloca i32, align 4
  %6 = getelementptr inbounds i8, ptr %0, i64 82
  %7 = load i8, ptr %6, align 2, !tbaa !64
  %8 = icmp eq i8 %7, 0
  br i1 %8, label %29, label %9

9:                                                ; preds = %3
  %10 = load ptr, ptr @usbi_backend, align 8, !tbaa !15
  %11 = getelementptr inbounds i8, ptr %10, i64 64
  %12 = getelementptr inbounds i8, ptr %4, i64 5
  br label %13

13:                                               ; preds = %9, %25
  %14 = phi i8 [ 0, %9 ], [ %26, %25 ]
  call void @llvm.lifetime.start.p0(i64 6, ptr nonnull %4) #9
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %5) #9
  %15 = load ptr, ptr %11, align 8, !tbaa !65
  %16 = call i32 %15(ptr noundef nonnull %0, i8 noundef zeroext %14, ptr noundef nonnull %4, i64 noundef 6, ptr noundef nonnull %5) #9
  %17 = icmp slt i32 %16, 0
  br i1 %17, label %23, label %18

18:                                               ; preds = %13
  %19 = load i8, ptr %12, align 1, !tbaa !6
  %20 = icmp eq i8 %19, %1
  br i1 %20, label %21, label %25

21:                                               ; preds = %18
  %22 = zext i8 %14 to i32
  store i32 %22, ptr %2, align 4, !tbaa !13
  br label %23

23:                                               ; preds = %13, %21
  %24 = phi i32 [ 0, %21 ], [ %16, %13 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #9
  call void @llvm.lifetime.end.p0(i64 6, ptr nonnull %4) #9
  br label %30

25:                                               ; preds = %18
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #9
  call void @llvm.lifetime.end.p0(i64 6, ptr nonnull %4) #9
  %26 = add nuw i8 %14, 1
  %27 = load i8, ptr %6, align 2, !tbaa !64
  %28 = icmp ult i8 %26, %27
  br i1 %28, label %13, label %29, !llvm.loop !66

29:                                               ; preds = %25, %3
  store i32 -1, ptr %2, align 4, !tbaa !13
  br label %30

30:                                               ; preds = %23, %29
  %31 = phi i32 [ 0, %29 ], [ %24, %23 ]
  ret i32 %31
}

; Function Attrs: nounwind uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_config_descriptor_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2) local_unnamed_addr #2 {
  %4 = alloca [6 x i8], align 1
  %5 = alloca i32, align 4
  %6 = getelementptr inbounds i8, ptr %0, i64 82
  %7 = load i8, ptr %6, align 2, !tbaa !64
  %8 = icmp eq i8 %7, 0
  br i1 %8, label %28, label %9

9:                                                ; preds = %3
  %10 = load ptr, ptr @usbi_backend, align 8, !tbaa !15
  %11 = getelementptr inbounds i8, ptr %10, i64 64
  %12 = getelementptr inbounds i8, ptr %4, i64 5
  br label %13

13:                                               ; preds = %22, %9
  %14 = phi i8 [ 0, %9 ], [ %23, %22 ]
  call void @llvm.lifetime.start.p0(i64 6, ptr nonnull %4) #9
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %5) #9
  %15 = load ptr, ptr %11, align 8, !tbaa !65
  %16 = call i32 %15(ptr noundef nonnull %0, i8 noundef zeroext %14, ptr noundef nonnull %4, i64 noundef 6, ptr noundef nonnull %5) #9
  %17 = icmp slt i32 %16, 0
  br i1 %17, label %18, label %19

18:                                               ; preds = %13
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #9
  call void @llvm.lifetime.end.p0(i64 6, ptr nonnull %4) #9
  br label %28

19:                                               ; preds = %13
  %20 = load i8, ptr %12, align 1, !tbaa !6
  %21 = icmp eq i8 %20, %1
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #9
  call void @llvm.lifetime.end.p0(i64 6, ptr nonnull %4) #9
  br i1 %21, label %26, label %22

22:                                               ; preds = %19
  %23 = add nuw i8 %14, 1
  %24 = load i8, ptr %6, align 2, !tbaa !64
  %25 = icmp ult i8 %23, %24
  br i1 %25, label %13, label %28, !llvm.loop !66

26:                                               ; preds = %19
  %27 = call i32 @libusb_get_config_descriptor(ptr noundef nonnull %0, i8 noundef zeroext %14, ptr noundef %2)
  br label %28

28:                                               ; preds = %22, %3, %18, %26
  %29 = phi i32 [ %27, %26 ], [ %16, %18 ], [ -5, %3 ], [ -5, %22 ]
  ret i32 %29
}

; Function Attrs: nounwind uwtable
define void @libusb_free_config_descriptor(ptr noundef %0) local_unnamed_addr #2 {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %29, label %3

3:                                                ; preds = %1
  %4 = getelementptr inbounds i8, ptr %0, i64 16
  %5 = load ptr, ptr %4, align 8, !tbaa !35
  %6 = icmp eq ptr %5, null
  br i1 %6, label %23, label %7

7:                                                ; preds = %3
  %8 = getelementptr inbounds i8, ptr %0, i64 4
  %9 = load i8, ptr %8, align 4, !tbaa !34
  %10 = icmp eq i8 %9, 0
  br i1 %10, label %21, label %11

11:                                               ; preds = %7, %11
  %12 = phi i64 [ %15, %11 ], [ 0, %7 ]
  %13 = load ptr, ptr %4, align 8, !tbaa !35
  %14 = getelementptr inbounds %struct.libusb_interface, ptr %13, i64 %12
  tail call fastcc void @clear_interface(ptr noundef %14)
  %15 = add nuw nsw i64 %12, 1
  %16 = load i8, ptr %8, align 4, !tbaa !34
  %17 = zext i8 %16 to i64
  %18 = icmp ult i64 %15, %17
  br i1 %18, label %11, label %19, !llvm.loop !63

19:                                               ; preds = %11
  %20 = load ptr, ptr %4, align 8, !tbaa !35
  br label %21

21:                                               ; preds = %19, %7
  %22 = phi ptr [ %20, %19 ], [ %5, %7 ]
  tail call void @free(ptr noundef %22)
  br label %23

23:                                               ; preds = %21, %3
  %24 = getelementptr inbounds i8, ptr %0, i64 24
  %25 = load ptr, ptr %24, align 8, !tbaa !37
  %26 = icmp eq ptr %25, null
  br i1 %26, label %28, label %27

27:                                               ; preds = %23
  tail call void @free(ptr noundef nonnull %25)
  br label %28

28:                                               ; preds = %23, %27
  tail call void @free(ptr noundef nonnull %0)
  br label %29

29:                                               ; preds = %1, %28
  ret void
}

; Function Attrs: nounwind uwtable
define i32 @libusb_get_string_descriptor_ascii(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2, i32 noundef %3) local_unnamed_addr #2 {
  %5 = alloca [255 x i8], align 16
  call void @llvm.lifetime.start.p0(i64 255, ptr nonnull %5) #9
  %6 = icmp eq i8 %1, 0
  br i1 %6, label %59, label %7

7:                                                ; preds = %4
  %8 = call i32 @libusb_control_transfer(ptr noundef %0, i8 noundef zeroext -128, i8 noundef zeroext 6, i16 noundef zeroext 768, i16 noundef zeroext 0, ptr noundef nonnull %5, i16 noundef zeroext 255, i32 noundef 1000) #9
  %9 = icmp slt i32 %8, 0
  br i1 %9, label %59, label %10

10:                                               ; preds = %7
  %11 = icmp ult i32 %8, 4
  br i1 %11, label %59, label %12

12:                                               ; preds = %10
  %13 = getelementptr inbounds i8, ptr %5, i64 2
  %14 = load i16, ptr %13, align 2
  %15 = zext i8 %1 to i16
  %16 = or disjoint i16 %15, 768
  %17 = call i32 @libusb_control_transfer(ptr noundef %0, i8 noundef zeroext -128, i8 noundef zeroext 6, i16 noundef zeroext %16, i16 noundef zeroext %14, ptr noundef nonnull %5, i16 noundef zeroext 255, i32 noundef 1000) #9
  %18 = icmp slt i32 %17, 0
  br i1 %18, label %59, label %19

19:                                               ; preds = %12
  %20 = getelementptr inbounds i8, ptr %5, i64 1
  %21 = load i8, ptr %20, align 1, !tbaa !6
  %22 = icmp ne i8 %21, 3
  %23 = load i8, ptr %5, align 16
  %24 = zext i8 %23 to i32
  %25 = icmp ult i32 %17, %24
  %26 = select i1 %22, i1 true, i1 %25
  br i1 %26, label %59, label %27

27:                                               ; preds = %19
  %28 = icmp ugt i8 %23, 2
  %29 = icmp sgt i32 %3, 1
  %30 = and i1 %28, %29
  br i1 %30, label %31, label %55

31:                                               ; preds = %27
  %32 = add nsw i32 %3, -1
  %33 = zext nneg i32 %32 to i64
  %34 = zext i8 %23 to i64
  br label %35

35:                                               ; preds = %31, %45
  %36 = phi i64 [ 2, %31 ], [ %49, %45 ]
  %37 = phi i64 [ 0, %31 ], [ %48, %45 ]
  %38 = or disjoint i64 %36, 1
  %39 = getelementptr inbounds [255 x i8], ptr %5, i64 0, i64 %38
  %40 = load i8, ptr %39, align 1, !tbaa !6
  %41 = icmp eq i8 %40, 0
  br i1 %41, label %42, label %45

42:                                               ; preds = %35
  %43 = getelementptr inbounds [255 x i8], ptr %5, i64 0, i64 %36
  %44 = load i8, ptr %43, align 2, !tbaa !6
  br label %45

45:                                               ; preds = %35, %42
  %46 = phi i8 [ %44, %42 ], [ 63, %35 ]
  %47 = getelementptr inbounds i8, ptr %2, i64 %37
  store i8 %46, ptr %47, align 1, !tbaa !6
  %48 = add nuw nsw i64 %37, 1
  %49 = add nuw nsw i64 %36, 2
  %50 = icmp ult i64 %49, %34
  %51 = icmp ult i64 %48, %33
  %52 = select i1 %50, i1 %51, i1 false
  br i1 %52, label %35, label %53, !llvm.loop !67

53:                                               ; preds = %45
  %54 = trunc nuw nsw i64 %48 to i32
  br label %55

55:                                               ; preds = %53, %27
  %56 = phi i32 [ 0, %27 ], [ %54, %53 ]
  %57 = zext nneg i32 %56 to i64
  %58 = getelementptr inbounds i8, ptr %2, i64 %57
  store i8 0, ptr %58, align 1, !tbaa !6
  br label %59

59:                                               ; preds = %19, %12, %10, %7, %4, %55
  %60 = phi i32 [ %56, %55 ], [ -2, %4 ], [ %8, %7 ], [ -1, %10 ], [ %17, %12 ], [ -1, %19 ]
  call void @llvm.lifetime.end.p0(i64 255, ptr nonnull %5) #9
  ret i32 %60
}

; Function Attrs: mustprogress nounwind willreturn allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite)
declare noalias noundef ptr @realloc(ptr allocptr nocapture noundef, i64 noundef) local_unnamed_addr #6

; Function Attrs: nounwind uwtable
define internal fastcc void @clear_interface(ptr nocapture noundef %0) unnamed_addr #2 {
  %2 = load ptr, ptr %0, align 8, !tbaa !46
  %3 = icmp eq ptr %2, null
  br i1 %3, label %51, label %4

4:                                                ; preds = %1
  %5 = getelementptr inbounds i8, ptr %0, i64 8
  %6 = load i32, ptr %5, align 8, !tbaa !43
  %7 = icmp sgt i32 %6, 0
  br i1 %7, label %8, label %49

8:                                                ; preds = %4, %42
  %9 = phi i64 [ %43, %42 ], [ 0, %4 ]
  %10 = load ptr, ptr %0, align 8, !tbaa !46
  %11 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %10, i64 %9
  %12 = getelementptr inbounds i8, ptr %11, i64 24
  %13 = load ptr, ptr %12, align 8, !tbaa !51
  %14 = icmp eq ptr %13, null
  br i1 %14, label %16, label %15

15:                                               ; preds = %8
  tail call void @free(ptr noundef nonnull %13)
  br label %16

16:                                               ; preds = %15, %8
  %17 = getelementptr inbounds i8, ptr %11, i64 16
  %18 = load ptr, ptr %17, align 8, !tbaa !54
  %19 = icmp eq ptr %18, null
  br i1 %19, label %42, label %20

20:                                               ; preds = %16
  %21 = getelementptr inbounds i8, ptr %11, i64 4
  %22 = load i8, ptr %21, align 4, !tbaa !53
  %23 = icmp eq i8 %22, 0
  br i1 %23, label %40, label %24

24:                                               ; preds = %20, %33
  %25 = phi i8 [ %34, %33 ], [ %22, %20 ]
  %26 = phi i64 [ %35, %33 ], [ 0, %20 ]
  %27 = load ptr, ptr %17, align 8, !tbaa !54
  %28 = getelementptr %struct.libusb_endpoint_descriptor, ptr %27, i64 %26, i32 8
  %29 = load ptr, ptr %28, align 8, !tbaa !56
  %30 = icmp eq ptr %29, null
  br i1 %30, label %33, label %31

31:                                               ; preds = %24
  tail call void @free(ptr noundef nonnull %29)
  %32 = load i8, ptr %21, align 4, !tbaa !53
  br label %33

33:                                               ; preds = %24, %31
  %34 = phi i8 [ %25, %24 ], [ %32, %31 ]
  %35 = add nuw nsw i64 %26, 1
  %36 = zext i8 %34 to i64
  %37 = icmp ult i64 %35, %36
  br i1 %37, label %24, label %38, !llvm.loop !68

38:                                               ; preds = %33
  %39 = load ptr, ptr %17, align 8, !tbaa !54
  br label %40

40:                                               ; preds = %38, %20
  %41 = phi ptr [ %39, %38 ], [ %18, %20 ]
  tail call void @free(ptr noundef %41)
  br label %42

42:                                               ; preds = %40, %16
  %43 = add nuw nsw i64 %9, 1
  %44 = load i32, ptr %5, align 8, !tbaa !43
  %45 = sext i32 %44 to i64
  %46 = icmp slt i64 %43, %45
  br i1 %46, label %8, label %47, !llvm.loop !69

47:                                               ; preds = %42
  %48 = load ptr, ptr %0, align 8, !tbaa !46
  br label %49

49:                                               ; preds = %47, %4
  %50 = phi ptr [ %48, %47 ], [ %2, %4 ]
  tail call void @free(ptr noundef %50)
  store ptr null, ptr %0, align 8, !tbaa !46
  br label %51

51:                                               ; preds = %49, %1
  ret void
}

declare i32 @libusb_control_transfer(ptr noundef, i8 noundef zeroext, i8 noundef zeroext, i16 noundef zeroext, i16 noundef zeroext, ptr noundef, i16 noundef zeroext, i32 noundef) local_unnamed_addr #4

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg) #7

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias nocapture writeonly, ptr noalias nocapture readonly, i64, i1 immarg) #8

attributes #0 = { nofree nounwind memory(readwrite, inaccessiblemem: none) uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #3 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #4 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #6 = { mustprogress nounwind willreturn allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #7 = { nocallback nofree nounwind willreturn memory(argmem: write) }
attributes #8 = { nocallback nofree nounwind willreturn memory(argmem: readwrite) }
attributes #9 = { nounwind }
attributes #10 = { allocsize(0) }
attributes #11 = { allocsize(1) }

!llvm.module.flags = !{!0, !1, !2, !3, !4}
!llvm.ident = !{!5}

!0 = !{i32 2, !"SDK Version", [2 x i32] [i32 15, i32 5]}
!1 = !{i32 1, !"wchar_size", i32 4}
!2 = !{i32 8, !"PIC Level", i32 2}
!3 = !{i32 7, !"uwtable", i32 2}
!4 = !{i32 7, !"frame-pointer", i32 2}
!5 = !{!"Apple clang version 17.0.0 (clang-1700.6.4.2)"}
!6 = !{!7, !7, i64 0}
!7 = !{!"omnipotent char", !8, i64 0}
!8 = !{!"Simple C/C++ TBAA"}
!9 = !{!10, !10, i64 0}
!10 = !{!"short", !7, i64 0}
!11 = distinct !{!11, !12}
!12 = !{!"llvm.loop.mustprogress"}
!13 = !{!14, !14, i64 0}
!14 = !{!"int", !7, i64 0}
!15 = !{!16, !16, i64 0}
!16 = !{!"p1 _ZTS15usbi_os_backend", !17, i64 0}
!17 = !{!"any pointer", !7, i64 0}
!18 = !{!19, !17, i64 48}
!19 = !{!"usbi_os_backend", !20, i64 0, !17, i64 8, !17, i64 16, !17, i64 24, !17, i64 32, !17, i64 40, !17, i64 48, !17, i64 56, !17, i64 64, !17, i64 72, !17, i64 80, !17, i64 88, !17, i64 96, !17, i64 104, !17, i64 112, !17, i64 120, !17, i64 128, !17, i64 136, !17, i64 144, !17, i64 152, !17, i64 160, !17, i64 168, !17, i64 176, !17, i64 184, !17, i64 192, !21, i64 200, !21, i64 208, !21, i64 216, !21, i64 224}
!20 = !{!"p1 omnipotent char", !17, i64 0}
!21 = !{!"long", !7, i64 0}
!22 = !{!19, !17, i64 56}
!23 = !{!24, !10, i64 2}
!24 = !{!"libusb_config_descriptor", !7, i64 0, !7, i64 1, !10, i64 2, !7, i64 4, !7, i64 5, !7, i64 6, !7, i64 7, !7, i64 8, !25, i64 16, !20, i64 24, !14, i64 32}
!25 = !{!"p1 _ZTS16libusb_interface", !17, i64 0}
!26 = !{!27, !29, i64 72}
!27 = !{!"libusb_device", !28, i64 0, !14, i64 64, !29, i64 72, !7, i64 80, !7, i64 81, !7, i64 82, !14, i64 84, !30, i64 88, !21, i64 104, !7, i64 112}
!28 = !{!"_opaque_pthread_mutex_t", !21, i64 0, !7, i64 8}
!29 = !{!"p1 _ZTS14libusb_context", !17, i64 0}
!30 = !{!"list_head", !31, i64 0, !31, i64 8}
!31 = !{!"p1 _ZTS9list_head", !17, i64 0}
!32 = !{!33, !33, i64 0}
!33 = !{!"p1 _ZTS24libusb_config_descriptor", !17, i64 0}
!34 = !{!24, !7, i64 4}
!35 = !{!24, !25, i64 16}
!36 = !{!24, !7, i64 0}
!37 = !{!24, !20, i64 24}
!38 = !{!24, !14, i64 32}
!39 = !{!40, !7, i64 0}
!40 = !{!"usb_descriptor_header", !7, i64 0, !7, i64 1}
!41 = !{!40, !7, i64 1}
!42 = distinct !{!42, !12}
!43 = !{!44, !14, i64 8}
!44 = !{!"libusb_interface", !45, i64 0, !14, i64 8}
!45 = !{!"p1 _ZTS27libusb_interface_descriptor", !17, i64 0}
!46 = !{!44, !45, i64 0}
!47 = !{!48, !7, i64 0}
!48 = !{!"libusb_interface_descriptor", !7, i64 0, !7, i64 1, !7, i64 2, !7, i64 3, !7, i64 4, !7, i64 5, !7, i64 6, !7, i64 7, !7, i64 8, !49, i64 16, !20, i64 24, !14, i64 32}
!49 = !{!"p1 _ZTS26libusb_endpoint_descriptor", !17, i64 0}
!50 = distinct !{!50, !12}
!51 = !{!48, !20, i64 24}
!52 = !{!48, !14, i64 32}
!53 = !{!48, !7, i64 4}
!54 = !{!48, !49, i64 16}
!55 = distinct !{!55, !12}
!56 = !{!57, !20, i64 16}
!57 = !{!"libusb_endpoint_descriptor", !7, i64 0, !7, i64 1, !7, i64 2, !7, i64 3, !10, i64 4, !7, i64 6, !7, i64 7, !7, i64 8, !20, i64 16, !14, i64 24}
!58 = !{!57, !14, i64 24}
!59 = distinct !{!59, !12}
!60 = !{!48, !7, i64 1}
!61 = !{!48, !7, i64 3}
!62 = distinct !{!62, !12}
!63 = distinct !{!63, !12}
!64 = !{!27, !7, i64 82}
!65 = !{!19, !17, i64 64}
!66 = distinct !{!66, !12}
!67 = distinct !{!67, !12}
!68 = distinct !{!68, !12}
!69 = distinct !{!69, !12}
