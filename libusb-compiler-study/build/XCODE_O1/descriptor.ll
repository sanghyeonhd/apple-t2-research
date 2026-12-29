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
  br label %6

6:                                                ; preds = %32, %4
  %7 = phi ptr [ %2, %4 ], [ %33, %32 ]
  %8 = phi ptr [ %0, %4 ], [ %34, %32 ]
  %9 = phi ptr [ %1, %4 ], [ %35, %32 ]
  %10 = load i8, ptr %9, align 1, !tbaa !6
  switch i8 %10, label %32 [
    i8 0, label %36
    i8 98, label %11
    i8 119, label %15
  ]

11:                                               ; preds = %6
  %12 = getelementptr inbounds i8, ptr %8, i64 1
  %13 = load i8, ptr %8, align 1, !tbaa !6
  %14 = getelementptr inbounds i8, ptr %7, i64 1
  store i8 %13, ptr %7, align 1, !tbaa !6
  br label %32

15:                                               ; preds = %6
  %16 = ptrtoint ptr %7 to i64
  %17 = and i64 %16, 1
  %18 = getelementptr inbounds i8, ptr %7, i64 %17
  br i1 %5, label %21, label %19

19:                                               ; preds = %15
  %20 = load i16, ptr %8, align 1
  store i16 %20, ptr %18, align 1
  br label %29

21:                                               ; preds = %15
  %22 = getelementptr inbounds i8, ptr %8, i64 1
  %23 = load i8, ptr %22, align 1, !tbaa !6
  %24 = zext i8 %23 to i16
  %25 = shl nuw i16 %24, 8
  %26 = load i8, ptr %8, align 1, !tbaa !6
  %27 = zext i8 %26 to i16
  %28 = or disjoint i16 %25, %27
  store i16 %28, ptr %18, align 2, !tbaa !9
  br label %29

29:                                               ; preds = %21, %19
  %30 = getelementptr inbounds i8, ptr %8, i64 2
  %31 = getelementptr inbounds i8, ptr %18, i64 2
  br label %32

32:                                               ; preds = %6, %11, %29
  %33 = phi ptr [ %31, %29 ], [ %14, %11 ], [ %7, %6 ]
  %34 = phi ptr [ %30, %29 ], [ %12, %11 ], [ %8, %6 ]
  %35 = getelementptr inbounds i8, ptr %9, i64 1
  br label %6, !llvm.loop !11

36:                                               ; preds = %6
  %37 = ptrtoint ptr %8 to i64
  %38 = ptrtoint ptr %0 to i64
  %39 = sub i64 %37, %38
  %40 = trunc i64 %39 to i32
  ret i32 %40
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
  store i32 0, ptr %4, align 4, !tbaa !14
  %5 = load ptr, ptr @usbi_backend, align 8, !tbaa !16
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
  store i32 0, ptr %4, align 4, !tbaa !14
  %6 = icmp eq ptr %5, null
  br i1 %6, label %74, label %7

7:                                                ; preds = %2
  %8 = load ptr, ptr @usbi_backend, align 8, !tbaa !16
  %9 = getelementptr inbounds i8, ptr %8, i64 56
  %10 = load ptr, ptr %9, align 8, !tbaa !21
  %11 = call i32 %10(ptr noundef %0, ptr noundef nonnull %3, i64 noundef 8, ptr noundef nonnull %4) #9
  %12 = icmp slt i32 %11, 0
  br i1 %12, label %69, label %13

13:                                               ; preds = %7
  %14 = load i32, ptr %4, align 4, !tbaa !14
  %15 = icmp eq i32 %14, 0
  br label %16

16:                                               ; preds = %42, %13
  %17 = phi ptr [ %5, %13 ], [ %43, %42 ]
  %18 = phi ptr [ %3, %13 ], [ %44, %42 ]
  %19 = phi ptr [ @.str, %13 ], [ %45, %42 ]
  %20 = load i8, ptr %19, align 1, !tbaa !6
  switch i8 %20, label %42 [
    i8 0, label %46
    i8 98, label %21
    i8 119, label %25
  ]

21:                                               ; preds = %16
  %22 = getelementptr inbounds i8, ptr %18, i64 1
  %23 = load i8, ptr %18, align 1, !tbaa !6
  %24 = getelementptr inbounds i8, ptr %17, i64 1
  store i8 %23, ptr %17, align 1, !tbaa !6
  br label %42

25:                                               ; preds = %16
  %26 = ptrtoint ptr %17 to i64
  %27 = and i64 %26, 1
  %28 = getelementptr inbounds i8, ptr %17, i64 %27
  br i1 %15, label %31, label %29

29:                                               ; preds = %25
  %30 = load i16, ptr %18, align 1
  store i16 %30, ptr %28, align 1
  br label %39

31:                                               ; preds = %25
  %32 = getelementptr inbounds i8, ptr %18, i64 1
  %33 = load i8, ptr %32, align 1, !tbaa !6
  %34 = zext i8 %33 to i16
  %35 = shl nuw i16 %34, 8
  %36 = load i8, ptr %18, align 1, !tbaa !6
  %37 = zext i8 %36 to i16
  %38 = or disjoint i16 %35, %37
  store i16 %38, ptr %28, align 2, !tbaa !9
  br label %39

39:                                               ; preds = %31, %29
  %40 = getelementptr inbounds i8, ptr %18, i64 2
  %41 = getelementptr inbounds i8, ptr %28, i64 2
  br label %42

42:                                               ; preds = %39, %21, %16
  %43 = phi ptr [ %41, %39 ], [ %24, %21 ], [ %17, %16 ]
  %44 = phi ptr [ %40, %39 ], [ %22, %21 ], [ %18, %16 ]
  %45 = getelementptr inbounds i8, ptr %19, i64 1
  br label %16, !llvm.loop !11

46:                                               ; preds = %16
  %47 = getelementptr inbounds i8, ptr %5, i64 2
  %48 = load i16, ptr %47, align 2, !tbaa !22
  %49 = zext i16 %48 to i64
  %50 = call ptr @malloc(i64 noundef %49) #10
  %51 = icmp eq ptr %50, null
  br i1 %51, label %69, label %52

52:                                               ; preds = %46
  %53 = load ptr, ptr %9, align 8, !tbaa !21
  %54 = call i32 %53(ptr noundef %0, ptr noundef nonnull %50, i64 noundef %49, ptr noundef nonnull %4) #9
  %55 = icmp slt i32 %54, 0
  br i1 %55, label %69, label %56

56:                                               ; preds = %52
  %57 = getelementptr inbounds i8, ptr %0, i64 72
  %58 = load ptr, ptr %57, align 8, !tbaa !24
  %59 = load i32, ptr %4, align 4, !tbaa !14
  %60 = call fastcc i32 @parse_configuration(ptr noundef %58, ptr noundef nonnull %5, ptr noundef nonnull %50, i32 noundef %59)
  %61 = icmp slt i32 %60, 0
  br i1 %61, label %62, label %64

62:                                               ; preds = %56
  %63 = load ptr, ptr %57, align 8, !tbaa !24
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %63, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_active_config_descriptor, ptr noundef nonnull @.str.1, i32 noundef %60) #9
  br label %69

64:                                               ; preds = %56
  %65 = icmp eq i32 %60, 0
  br i1 %65, label %68, label %66

66:                                               ; preds = %64
  %67 = load ptr, ptr %57, align 8, !tbaa !24
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %67, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_get_active_config_descriptor, ptr noundef nonnull @.str.2) #9
  br label %68

68:                                               ; preds = %64, %66
  call void @free(ptr noundef %50)
  store ptr %5, ptr %1, align 8, !tbaa !16
  br label %74

69:                                               ; preds = %46, %52, %7, %62
  %70 = phi ptr [ null, %7 ], [ %50, %52 ], [ %50, %62 ], [ null, %46 ]
  %71 = phi i32 [ %11, %7 ], [ %54, %52 ], [ %60, %62 ], [ -11, %46 ]
  call void @free(ptr noundef %5)
  %72 = icmp eq ptr %70, null
  br i1 %72, label %74, label %73

73:                                               ; preds = %69
  call void @free(ptr noundef %70)
  br label %74

74:                                               ; preds = %69, %73, %2, %68
  %75 = phi i32 [ 0, %68 ], [ -11, %2 ], [ %71, %73 ], [ %71, %69 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %4) #9
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3) #9
  ret i32 %75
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
  br label %9

9:                                                ; preds = %35, %4
  %10 = phi ptr [ %1, %4 ], [ %36, %35 ]
  %11 = phi ptr [ %2, %4 ], [ %37, %35 ]
  %12 = phi ptr [ @.str.3, %4 ], [ %38, %35 ]
  %13 = load i8, ptr %12, align 1, !tbaa !6
  switch i8 %13, label %35 [
    i8 0, label %39
    i8 98, label %14
    i8 119, label %18
  ]

14:                                               ; preds = %9
  %15 = getelementptr inbounds i8, ptr %11, i64 1
  %16 = load i8, ptr %11, align 1, !tbaa !6
  %17 = getelementptr inbounds i8, ptr %10, i64 1
  store i8 %16, ptr %10, align 1, !tbaa !6
  br label %35

18:                                               ; preds = %9
  %19 = ptrtoint ptr %10 to i64
  %20 = and i64 %19, 1
  %21 = getelementptr inbounds i8, ptr %10, i64 %20
  br i1 %8, label %24, label %22

22:                                               ; preds = %18
  %23 = load i16, ptr %11, align 1
  store i16 %23, ptr %21, align 1
  br label %32

24:                                               ; preds = %18
  %25 = getelementptr inbounds i8, ptr %11, i64 1
  %26 = load i8, ptr %25, align 1, !tbaa !6
  %27 = zext i8 %26 to i16
  %28 = shl nuw i16 %27, 8
  %29 = load i8, ptr %11, align 1, !tbaa !6
  %30 = zext i8 %29 to i16
  %31 = or disjoint i16 %28, %30
  store i16 %31, ptr %21, align 2, !tbaa !9
  br label %32

32:                                               ; preds = %24, %22
  %33 = getelementptr inbounds i8, ptr %11, i64 2
  %34 = getelementptr inbounds i8, ptr %21, i64 2
  br label %35

35:                                               ; preds = %32, %14, %9
  %36 = phi ptr [ %34, %32 ], [ %17, %14 ], [ %10, %9 ]
  %37 = phi ptr [ %33, %32 ], [ %15, %14 ], [ %11, %9 ]
  %38 = getelementptr inbounds i8, ptr %12, i64 1
  br label %9, !llvm.loop !11

39:                                               ; preds = %9
  %40 = getelementptr inbounds i8, ptr %1, i64 2
  %41 = load i16, ptr %40, align 2, !tbaa !22
  %42 = zext i16 %41 to i32
  %43 = getelementptr inbounds i8, ptr %1, i64 4
  %44 = load i8, ptr %43, align 4, !tbaa !28
  %45 = icmp ugt i8 %44, 32
  br i1 %45, label %46, label %48

46:                                               ; preds = %39
  %47 = zext i8 %44 to i32
  tail call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_configuration, ptr noundef nonnull @.str.4, i32 noundef %47) #9
  br label %587

48:                                               ; preds = %39
  %49 = zext nneg i8 %44 to i64
  %50 = shl nuw nsw i64 %49, 4
  %51 = tail call ptr @malloc(i64 noundef %50) #10
  %52 = getelementptr inbounds i8, ptr %1, i64 16
  store ptr %51, ptr %52, align 8, !tbaa !29
  %53 = icmp eq ptr %51, null
  br i1 %53, label %587, label %54

54:                                               ; preds = %48
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %51, i8 noundef 0, i64 noundef %50, i1 noundef false) #9
  %55 = load i8, ptr %1, align 8, !tbaa !30
  %56 = zext i8 %55 to i32
  %57 = sub nsw i32 %42, %56
  %58 = getelementptr inbounds i8, ptr %1, i64 24
  store ptr null, ptr %58, align 8, !tbaa !31
  %59 = getelementptr inbounds i8, ptr %1, i64 32
  store i32 0, ptr %59, align 8, !tbaa !32
  %60 = load i8, ptr %43, align 4, !tbaa !28
  %61 = icmp eq i8 %60, 0
  br i1 %61, label %587, label %62

62:                                               ; preds = %54
  %63 = zext i8 %55 to i64
  %64 = getelementptr inbounds i8, ptr %2, i64 %63
  %65 = getelementptr inbounds i8, ptr %7, i64 1
  %66 = getelementptr inbounds i8, ptr %6, i64 1
  %67 = getelementptr inbounds i8, ptr %5, i64 1
  br label %68

68:                                               ; preds = %62, %562
  %69 = phi i64 [ 0, %62 ], [ %563, %562 ]
  %70 = phi ptr [ %64, %62 ], [ %561, %562 ]
  %71 = phi i32 [ %57, %62 ], [ %558, %562 ]
  %72 = icmp sgt i32 %71, 1
  br i1 %72, label %73, label %116

73:                                               ; preds = %68, %111
  %74 = phi ptr [ %113, %111 ], [ %70, %68 ]
  %75 = phi i32 [ %114, %111 ], [ %71, %68 ]
  br label %76

76:                                               ; preds = %73, %98
  %77 = phi ptr [ %99, %98 ], [ %7, %73 ]
  %78 = phi ptr [ %100, %98 ], [ %74, %73 ]
  %79 = phi ptr [ %101, %98 ], [ @.str.5, %73 ]
  %80 = load i8, ptr %79, align 1, !tbaa !6
  switch i8 %80, label %98 [
    i8 0, label %102
    i8 98, label %81
    i8 119, label %85
  ]

81:                                               ; preds = %76
  %82 = getelementptr inbounds i8, ptr %78, i64 1
  %83 = load i8, ptr %78, align 1, !tbaa !6
  %84 = getelementptr inbounds i8, ptr %77, i64 1
  store i8 %83, ptr %77, align 1, !tbaa !6
  br label %98

85:                                               ; preds = %76
  %86 = ptrtoint ptr %77 to i64
  %87 = and i64 %86, 1
  %88 = getelementptr inbounds i8, ptr %77, i64 %87
  %89 = getelementptr inbounds i8, ptr %78, i64 1
  %90 = load i8, ptr %89, align 1, !tbaa !6
  %91 = zext i8 %90 to i16
  %92 = shl nuw i16 %91, 8
  %93 = load i8, ptr %78, align 1, !tbaa !6
  %94 = zext i8 %93 to i16
  %95 = or disjoint i16 %92, %94
  store i16 %95, ptr %88, align 2, !tbaa !9
  %96 = getelementptr inbounds i8, ptr %78, i64 2
  %97 = getelementptr inbounds i8, ptr %88, i64 2
  br label %98

98:                                               ; preds = %85, %81, %76
  %99 = phi ptr [ %97, %85 ], [ %84, %81 ], [ %77, %76 ]
  %100 = phi ptr [ %96, %85 ], [ %82, %81 ], [ %78, %76 ]
  %101 = getelementptr inbounds i8, ptr %79, i64 1
  br label %76, !llvm.loop !11

102:                                              ; preds = %76
  %103 = load i8, ptr %7, align 1, !tbaa !33
  %104 = zext i8 %103 to i32
  %105 = icmp slt i32 %75, %104
  %106 = icmp ult i8 %103, 2
  %107 = or i1 %106, %105
  br i1 %107, label %108, label %109

108:                                              ; preds = %102
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_configuration, ptr noundef nonnull @.str.6, i32 noundef %104) #9
  br label %557

109:                                              ; preds = %102
  %110 = load i8, ptr %65, align 1, !tbaa !35
  switch i8 %110, label %111 [
    i8 5, label %116
    i8 4, label %116
    i8 2, label %116
    i8 1, label %116
  ]

111:                                              ; preds = %109
  %112 = zext i8 %103 to i64
  %113 = getelementptr inbounds i8, ptr %74, i64 %112
  %114 = sub nsw i32 %75, %104
  %115 = icmp sgt i32 %114, 1
  br i1 %115, label %73, label %116, !llvm.loop !36

116:                                              ; preds = %111, %109, %109, %109, %109, %68
  %117 = phi i32 [ %71, %68 ], [ %114, %111 ], [ %75, %109 ], [ %75, %109 ], [ %75, %109 ], [ %75, %109 ]
  %118 = phi ptr [ %70, %68 ], [ %113, %111 ], [ %74, %109 ], [ %74, %109 ], [ %74, %109 ], [ %74, %109 ]
  %119 = ptrtoint ptr %118 to i64
  %120 = ptrtoint ptr %70 to i64
  %121 = sub i64 %119, %120
  %122 = trunc i64 %121 to i32
  %123 = icmp eq i32 %122, 0
  br i1 %123, label %133, label %124

124:                                              ; preds = %116
  %125 = load i32, ptr %59, align 8, !tbaa !32
  %126 = icmp eq i32 %125, 0
  br i1 %126, label %127, label %133

127:                                              ; preds = %124
  %128 = shl i64 %121, 32
  %129 = ashr exact i64 %128, 32
  %130 = call ptr @malloc(i64 noundef %129) #10
  store ptr %130, ptr %58, align 8, !tbaa !31
  %131 = icmp eq ptr %130, null
  br i1 %131, label %557, label %132

132:                                              ; preds = %127
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %130, ptr noundef align 1 %70, i64 noundef %129, i1 noundef false) #9
  store i32 %122, ptr %59, align 8, !tbaa !32
  br label %133

133:                                              ; preds = %124, %132, %116
  %134 = getelementptr inbounds %struct.libusb_interface, ptr %51, i64 %69
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %6) #9
  %135 = getelementptr inbounds i8, ptr %134, i64 8
  store i32 0, ptr %135, align 8, !tbaa !37
  br label %136

136:                                              ; preds = %542, %133
  %137 = phi i32 [ undef, %133 ], [ %543, %542 ]
  %138 = phi i32 [ 0, %133 ], [ %544, %542 ]
  %139 = phi i32 [ %117, %133 ], [ %545, %542 ]
  %140 = phi ptr [ %118, %133 ], [ %546, %542 ]
  %141 = phi i32 [ undef, %133 ], [ %548, %542 ]
  %142 = icmp sgt i32 %139, 8
  br i1 %142, label %143, label %550

143:                                              ; preds = %136
  %144 = load ptr, ptr %134, align 8, !tbaa !39
  %145 = load i32, ptr %135, align 8, !tbaa !37
  %146 = add nsw i32 %145, 1
  %147 = sext i32 %146 to i64
  %148 = mul nsw i64 %147, 40
  %149 = call ptr @realloc(ptr noundef %144, i64 noundef %148) #11
  %150 = icmp eq ptr %149, null
  br i1 %150, label %542, label %151

151:                                              ; preds = %143
  store ptr %149, ptr %134, align 8, !tbaa !39
  %152 = load i32, ptr %135, align 8, !tbaa !37
  %153 = sext i32 %152 to i64
  %154 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %149, i64 %153
  %155 = add nsw i32 %152, 1
  store i32 %155, ptr %135, align 8, !tbaa !37
  br label %156

156:                                              ; preds = %178, %151
  %157 = phi ptr [ %154, %151 ], [ %179, %178 ]
  %158 = phi ptr [ %140, %151 ], [ %180, %178 ]
  %159 = phi ptr [ @.str.7, %151 ], [ %181, %178 ]
  %160 = load i8, ptr %159, align 1, !tbaa !6
  switch i8 %160, label %178 [
    i8 0, label %182
    i8 98, label %161
    i8 119, label %165
  ]

161:                                              ; preds = %156
  %162 = getelementptr inbounds i8, ptr %158, i64 1
  %163 = load i8, ptr %158, align 1, !tbaa !6
  %164 = getelementptr inbounds i8, ptr %157, i64 1
  store i8 %163, ptr %157, align 1, !tbaa !6
  br label %178

165:                                              ; preds = %156
  %166 = ptrtoint ptr %157 to i64
  %167 = and i64 %166, 1
  %168 = getelementptr inbounds i8, ptr %157, i64 %167
  %169 = getelementptr inbounds i8, ptr %158, i64 1
  %170 = load i8, ptr %169, align 1, !tbaa !6
  %171 = zext i8 %170 to i16
  %172 = shl nuw i16 %171, 8
  %173 = load i8, ptr %158, align 1, !tbaa !6
  %174 = zext i8 %173 to i16
  %175 = or disjoint i16 %172, %174
  store i16 %175, ptr %168, align 2, !tbaa !9
  %176 = getelementptr inbounds i8, ptr %158, i64 2
  %177 = getelementptr inbounds i8, ptr %168, i64 2
  br label %178

178:                                              ; preds = %165, %161, %156
  %179 = phi ptr [ %177, %165 ], [ %164, %161 ], [ %157, %156 ]
  %180 = phi ptr [ %176, %165 ], [ %162, %161 ], [ %158, %156 ]
  %181 = getelementptr inbounds i8, ptr %159, i64 1
  br label %156, !llvm.loop !11

182:                                              ; preds = %156
  %183 = getelementptr inbounds i8, ptr %154, i64 24
  %184 = getelementptr inbounds i8, ptr %154, i64 32
  %185 = getelementptr inbounds i8, ptr %154, i64 16
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(20) %185, i8 0, i64 20, i1 false)
  %186 = load i8, ptr %154, align 8, !tbaa !40
  %187 = zext i8 %186 to i32
  %188 = zext i8 %186 to i64
  %189 = getelementptr inbounds i8, ptr %140, i64 %188
  %190 = add nsw i32 %138, %187
  %191 = sub nsw i32 %139, %187
  %192 = icmp sgt i32 %191, 1
  br i1 %192, label %193, label %237

193:                                              ; preds = %182, %231
  %194 = phi i1 [ %236, %231 ], [ %192, %182 ]
  %195 = phi ptr [ %233, %231 ], [ %189, %182 ]
  %196 = phi i32 [ %235, %231 ], [ %191, %182 ]
  %197 = phi i32 [ %234, %231 ], [ %190, %182 ]
  br label %198

198:                                              ; preds = %220, %193
  %199 = phi ptr [ %221, %220 ], [ %6, %193 ]
  %200 = phi ptr [ %222, %220 ], [ %195, %193 ]
  %201 = phi ptr [ %223, %220 ], [ @.str.5, %193 ]
  %202 = load i8, ptr %201, align 1, !tbaa !6
  switch i8 %202, label %220 [
    i8 0, label %224
    i8 98, label %203
    i8 119, label %207
  ]

203:                                              ; preds = %198
  %204 = getelementptr inbounds i8, ptr %200, i64 1
  %205 = load i8, ptr %200, align 1, !tbaa !6
  %206 = getelementptr inbounds i8, ptr %199, i64 1
  store i8 %205, ptr %199, align 1, !tbaa !6
  br label %220

207:                                              ; preds = %198
  %208 = ptrtoint ptr %199 to i64
  %209 = and i64 %208, 1
  %210 = getelementptr inbounds i8, ptr %199, i64 %209
  %211 = getelementptr inbounds i8, ptr %200, i64 1
  %212 = load i8, ptr %211, align 1, !tbaa !6
  %213 = zext i8 %212 to i16
  %214 = shl nuw i16 %213, 8
  %215 = load i8, ptr %200, align 1, !tbaa !6
  %216 = zext i8 %215 to i16
  %217 = or disjoint i16 %214, %216
  store i16 %217, ptr %210, align 2, !tbaa !9
  %218 = getelementptr inbounds i8, ptr %200, i64 2
  %219 = getelementptr inbounds i8, ptr %210, i64 2
  br label %220

220:                                              ; preds = %207, %203, %198
  %221 = phi ptr [ %219, %207 ], [ %206, %203 ], [ %199, %198 ]
  %222 = phi ptr [ %218, %207 ], [ %204, %203 ], [ %200, %198 ]
  %223 = getelementptr inbounds i8, ptr %201, i64 1
  br label %198, !llvm.loop !11

224:                                              ; preds = %198
  %225 = load i8, ptr %6, align 1, !tbaa !33
  %226 = zext i8 %225 to i32
  %227 = icmp ult i8 %225, 2
  br i1 %227, label %228, label %229

228:                                              ; preds = %224
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.8, i32 noundef %226) #9
  br label %542

229:                                              ; preds = %224
  %230 = load i8, ptr %66, align 1, !tbaa !35
  switch i8 %230, label %231 [
    i8 5, label %237
    i8 4, label %237
    i8 2, label %237
    i8 1, label %237
  ]

231:                                              ; preds = %229
  %232 = zext i8 %225 to i64
  %233 = getelementptr inbounds i8, ptr %195, i64 %232
  %234 = add nsw i32 %197, %226
  %235 = sub nsw i32 %196, %226
  %236 = icmp sgt i32 %235, 1
  br i1 %236, label %193, label %237, !llvm.loop !42

237:                                              ; preds = %231, %229, %229, %229, %229, %182
  %238 = phi i32 [ %190, %182 ], [ %234, %231 ], [ %197, %229 ], [ %197, %229 ], [ %197, %229 ], [ %197, %229 ]
  %239 = phi i32 [ %191, %182 ], [ %235, %231 ], [ %196, %229 ], [ %196, %229 ], [ %196, %229 ], [ %196, %229 ]
  %240 = phi ptr [ %189, %182 ], [ %233, %231 ], [ %195, %229 ], [ %195, %229 ], [ %195, %229 ], [ %195, %229 ]
  %241 = phi i1 [ %192, %182 ], [ %236, %231 ], [ %194, %229 ], [ %194, %229 ], [ %194, %229 ], [ %194, %229 ]
  %242 = ptrtoint ptr %240 to i64
  %243 = ptrtoint ptr %189 to i64
  %244 = sub i64 %242, %243
  %245 = trunc i64 %244 to i32
  %246 = icmp eq i32 %245, 0
  br i1 %246, label %253, label %247

247:                                              ; preds = %237
  %248 = shl i64 %244, 32
  %249 = ashr exact i64 %248, 32
  %250 = call ptr @malloc(i64 noundef %249) #10
  store ptr %250, ptr %183, align 8, !tbaa !43
  %251 = icmp eq ptr %250, null
  br i1 %251, label %542, label %252

252:                                              ; preds = %247
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %250, ptr noundef align 1 %189, i64 noundef %249, i1 noundef false) #9
  store i32 %245, ptr %184, align 8, !tbaa !44
  br label %253

253:                                              ; preds = %252, %237
  br i1 %241, label %254, label %284

254:                                              ; preds = %253, %276
  %255 = phi ptr [ %277, %276 ], [ %6, %253 ]
  %256 = phi ptr [ %278, %276 ], [ %240, %253 ]
  %257 = phi ptr [ %279, %276 ], [ @.str.5, %253 ]
  %258 = load i8, ptr %257, align 1, !tbaa !6
  switch i8 %258, label %276 [
    i8 0, label %280
    i8 98, label %259
    i8 119, label %263
  ]

259:                                              ; preds = %254
  %260 = getelementptr inbounds i8, ptr %256, i64 1
  %261 = load i8, ptr %256, align 1, !tbaa !6
  %262 = getelementptr inbounds i8, ptr %255, i64 1
  store i8 %261, ptr %255, align 1, !tbaa !6
  br label %276

263:                                              ; preds = %254
  %264 = ptrtoint ptr %255 to i64
  %265 = and i64 %264, 1
  %266 = getelementptr inbounds i8, ptr %255, i64 %265
  %267 = getelementptr inbounds i8, ptr %256, i64 1
  %268 = load i8, ptr %267, align 1, !tbaa !6
  %269 = zext i8 %268 to i16
  %270 = shl nuw i16 %269, 8
  %271 = load i8, ptr %256, align 1, !tbaa !6
  %272 = zext i8 %271 to i16
  %273 = or disjoint i16 %270, %272
  store i16 %273, ptr %266, align 2, !tbaa !9
  %274 = getelementptr inbounds i8, ptr %256, i64 2
  %275 = getelementptr inbounds i8, ptr %266, i64 2
  br label %276

276:                                              ; preds = %263, %259, %254
  %277 = phi ptr [ %275, %263 ], [ %262, %259 ], [ %255, %254 ]
  %278 = phi ptr [ %274, %263 ], [ %260, %259 ], [ %256, %254 ]
  %279 = getelementptr inbounds i8, ptr %257, i64 1
  br label %254, !llvm.loop !11

280:                                              ; preds = %254
  %281 = load i8, ptr %66, align 1, !tbaa !35
  %282 = add i8 %281, -1
  %283 = icmp ult i8 %282, 2
  br i1 %283, label %542, label %284

284:                                              ; preds = %280, %253
  %285 = getelementptr inbounds i8, ptr %154, i64 4
  %286 = load i8, ptr %285, align 4, !tbaa !45
  %287 = icmp ugt i8 %286, 32
  br i1 %287, label %288, label %290

288:                                              ; preds = %284
  %289 = zext i8 %286 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.9, i32 noundef %289) #9
  br label %542

290:                                              ; preds = %284
  %291 = icmp eq i8 %286, 0
  br i1 %291, label %526, label %292

292:                                              ; preds = %290
  %293 = zext nneg i8 %286 to i64
  %294 = shl nuw nsw i64 %293, 5
  %295 = call ptr @malloc(i64 noundef %294) #10
  store ptr %295, ptr %185, align 8, !tbaa !46
  %296 = icmp eq ptr %295, null
  br i1 %296, label %519, label %297

297:                                              ; preds = %292
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %295, i8 noundef 0, i64 noundef %294, i1 noundef false) #9
  br label %298

298:                                              ; preds = %297, %510
  %299 = phi i64 [ %515, %510 ], [ 0, %297 ]
  %300 = phi ptr [ %512, %510 ], [ %240, %297 ]
  %301 = phi i32 [ %514, %510 ], [ %239, %297 ]
  %302 = phi i32 [ %513, %510 ], [ %238, %297 ]
  br label %303

303:                                              ; preds = %325, %298
  %304 = phi ptr [ %326, %325 ], [ %6, %298 ]
  %305 = phi ptr [ %327, %325 ], [ %300, %298 ]
  %306 = phi ptr [ %328, %325 ], [ @.str.5, %298 ]
  %307 = load i8, ptr %306, align 1, !tbaa !6
  switch i8 %307, label %325 [
    i8 0, label %329
    i8 98, label %308
    i8 119, label %312
  ]

308:                                              ; preds = %303
  %309 = getelementptr inbounds i8, ptr %305, i64 1
  %310 = load i8, ptr %305, align 1, !tbaa !6
  %311 = getelementptr inbounds i8, ptr %304, i64 1
  store i8 %310, ptr %304, align 1, !tbaa !6
  br label %325

312:                                              ; preds = %303
  %313 = ptrtoint ptr %304 to i64
  %314 = and i64 %313, 1
  %315 = getelementptr inbounds i8, ptr %304, i64 %314
  %316 = getelementptr inbounds i8, ptr %305, i64 1
  %317 = load i8, ptr %316, align 1, !tbaa !6
  %318 = zext i8 %317 to i16
  %319 = shl nuw i16 %318, 8
  %320 = load i8, ptr %305, align 1, !tbaa !6
  %321 = zext i8 %320 to i16
  %322 = or disjoint i16 %319, %321
  store i16 %322, ptr %315, align 2, !tbaa !9
  %323 = getelementptr inbounds i8, ptr %305, i64 2
  %324 = getelementptr inbounds i8, ptr %315, i64 2
  br label %325

325:                                              ; preds = %312, %308, %303
  %326 = phi ptr [ %324, %312 ], [ %311, %308 ], [ %304, %303 ]
  %327 = phi ptr [ %323, %312 ], [ %309, %308 ], [ %305, %303 ]
  %328 = getelementptr inbounds i8, ptr %306, i64 1
  br label %303, !llvm.loop !11

329:                                              ; preds = %303
  %330 = load i8, ptr %6, align 1, !tbaa !33
  %331 = zext i8 %330 to i32
  %332 = icmp slt i32 %301, %331
  br i1 %332, label %333, label %334

333:                                              ; preds = %329
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.10) #9
  br label %519

334:                                              ; preds = %329
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %5) #9
  br label %335

335:                                              ; preds = %357, %334
  %336 = phi ptr [ %5, %334 ], [ %358, %357 ]
  %337 = phi ptr [ %300, %334 ], [ %359, %357 ]
  %338 = phi ptr [ @.str.5, %334 ], [ %360, %357 ]
  %339 = load i8, ptr %338, align 1, !tbaa !6
  switch i8 %339, label %357 [
    i8 0, label %361
    i8 98, label %340
    i8 119, label %344
  ]

340:                                              ; preds = %335
  %341 = getelementptr inbounds i8, ptr %337, i64 1
  %342 = load i8, ptr %337, align 1, !tbaa !6
  %343 = getelementptr inbounds i8, ptr %336, i64 1
  store i8 %342, ptr %336, align 1, !tbaa !6
  br label %357

344:                                              ; preds = %335
  %345 = ptrtoint ptr %336 to i64
  %346 = and i64 %345, 1
  %347 = getelementptr inbounds i8, ptr %336, i64 %346
  %348 = getelementptr inbounds i8, ptr %337, i64 1
  %349 = load i8, ptr %348, align 1, !tbaa !6
  %350 = zext i8 %349 to i16
  %351 = shl nuw i16 %350, 8
  %352 = load i8, ptr %337, align 1, !tbaa !6
  %353 = zext i8 %352 to i16
  %354 = or disjoint i16 %351, %353
  store i16 %354, ptr %347, align 2, !tbaa !9
  %355 = getelementptr inbounds i8, ptr %337, i64 2
  %356 = getelementptr inbounds i8, ptr %347, i64 2
  br label %357

357:                                              ; preds = %344, %340, %335
  %358 = phi ptr [ %356, %344 ], [ %343, %340 ], [ %336, %335 ]
  %359 = phi ptr [ %355, %344 ], [ %341, %340 ], [ %337, %335 ]
  %360 = getelementptr inbounds i8, ptr %338, i64 1
  br label %335, !llvm.loop !11

361:                                              ; preds = %335
  %362 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %295, i64 %299
  %363 = load i8, ptr %5, align 1, !tbaa !33
  %364 = zext i8 %363 to i32
  %365 = icmp slt i32 %301, %364
  br i1 %365, label %366, label %367

366:                                              ; preds = %361
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.10) #9
  br label %507

367:                                              ; preds = %361
  %368 = load i8, ptr %67, align 1, !tbaa !35
  %369 = icmp eq i8 %368, 5
  br i1 %369, label %372, label %370

370:                                              ; preds = %367
  %371 = zext i8 %368 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.11, i32 noundef %371, i32 noundef 5) #9
  br label %507

372:                                              ; preds = %367
  %373 = icmp ugt i8 %363, 8
  br i1 %373, label %374, label %404

374:                                              ; preds = %372, %400
  %375 = phi ptr [ %401, %400 ], [ %362, %372 ]
  %376 = phi ptr [ %402, %400 ], [ %300, %372 ]
  %377 = phi ptr [ %403, %400 ], [ @.str.12, %372 ]
  %378 = load i8, ptr %377, align 1, !tbaa !6
  switch i8 %378, label %400 [
    i8 0, label %436
    i8 98, label %379
    i8 119, label %383
  ]

379:                                              ; preds = %374
  %380 = getelementptr inbounds i8, ptr %376, i64 1
  %381 = load i8, ptr %376, align 1, !tbaa !6
  %382 = getelementptr inbounds i8, ptr %375, i64 1
  store i8 %381, ptr %375, align 1, !tbaa !6
  br label %400

383:                                              ; preds = %374
  %384 = ptrtoint ptr %375 to i64
  %385 = and i64 %384, 1
  %386 = getelementptr inbounds i8, ptr %375, i64 %385
  br i1 %8, label %389, label %387

387:                                              ; preds = %383
  %388 = load i16, ptr %376, align 1
  store i16 %388, ptr %386, align 1
  br label %397

389:                                              ; preds = %383
  %390 = getelementptr inbounds i8, ptr %376, i64 1
  %391 = load i8, ptr %390, align 1, !tbaa !6
  %392 = zext i8 %391 to i16
  %393 = shl nuw i16 %392, 8
  %394 = load i8, ptr %376, align 1, !tbaa !6
  %395 = zext i8 %394 to i16
  %396 = or disjoint i16 %393, %395
  store i16 %396, ptr %386, align 2, !tbaa !9
  br label %397

397:                                              ; preds = %389, %387
  %398 = getelementptr inbounds i8, ptr %376, i64 2
  %399 = getelementptr inbounds i8, ptr %386, i64 2
  br label %400

400:                                              ; preds = %397, %379, %374
  %401 = phi ptr [ %399, %397 ], [ %382, %379 ], [ %375, %374 ]
  %402 = phi ptr [ %398, %397 ], [ %380, %379 ], [ %376, %374 ]
  %403 = getelementptr inbounds i8, ptr %377, i64 1
  br label %374, !llvm.loop !11

404:                                              ; preds = %372
  %405 = icmp ugt i8 %363, 6
  br i1 %405, label %406, label %436

406:                                              ; preds = %404, %432
  %407 = phi ptr [ %433, %432 ], [ %362, %404 ]
  %408 = phi ptr [ %434, %432 ], [ %300, %404 ]
  %409 = phi ptr [ %435, %432 ], [ @.str.13, %404 ]
  %410 = load i8, ptr %409, align 1, !tbaa !6
  switch i8 %410, label %432 [
    i8 0, label %436
    i8 98, label %411
    i8 119, label %415
  ]

411:                                              ; preds = %406
  %412 = getelementptr inbounds i8, ptr %408, i64 1
  %413 = load i8, ptr %408, align 1, !tbaa !6
  %414 = getelementptr inbounds i8, ptr %407, i64 1
  store i8 %413, ptr %407, align 1, !tbaa !6
  br label %432

415:                                              ; preds = %406
  %416 = ptrtoint ptr %407 to i64
  %417 = and i64 %416, 1
  %418 = getelementptr inbounds i8, ptr %407, i64 %417
  br i1 %8, label %421, label %419

419:                                              ; preds = %415
  %420 = load i16, ptr %408, align 1
  store i16 %420, ptr %418, align 1
  br label %429

421:                                              ; preds = %415
  %422 = getelementptr inbounds i8, ptr %408, i64 1
  %423 = load i8, ptr %422, align 1, !tbaa !6
  %424 = zext i8 %423 to i16
  %425 = shl nuw i16 %424, 8
  %426 = load i8, ptr %408, align 1, !tbaa !6
  %427 = zext i8 %426 to i16
  %428 = or disjoint i16 %425, %427
  store i16 %428, ptr %418, align 2, !tbaa !9
  br label %429

429:                                              ; preds = %421, %419
  %430 = getelementptr inbounds i8, ptr %408, i64 2
  %431 = getelementptr inbounds i8, ptr %418, i64 2
  br label %432

432:                                              ; preds = %429, %411, %406
  %433 = phi ptr [ %431, %429 ], [ %414, %411 ], [ %407, %406 ]
  %434 = phi ptr [ %430, %429 ], [ %412, %411 ], [ %408, %406 ]
  %435 = getelementptr inbounds i8, ptr %409, i64 1
  br label %406, !llvm.loop !11

436:                                              ; preds = %406, %374, %404
  %437 = load i8, ptr %5, align 1, !tbaa !33
  %438 = zext i8 %437 to i32
  %439 = zext i8 %437 to i64
  %440 = getelementptr inbounds i8, ptr %300, i64 %439
  %441 = sub nsw i32 %301, %438
  %442 = icmp sgt i32 %441, 1
  br i1 %442, label %443, label %486

443:                                              ; preds = %436, %480
  %444 = phi i32 [ %484, %480 ], [ %438, %436 ]
  %445 = phi ptr [ %482, %480 ], [ %440, %436 ]
  %446 = phi i32 [ %483, %480 ], [ %441, %436 ]
  br label %447

447:                                              ; preds = %469, %443
  %448 = phi ptr [ %470, %469 ], [ %5, %443 ]
  %449 = phi ptr [ %471, %469 ], [ %445, %443 ]
  %450 = phi ptr [ %472, %469 ], [ @.str.5, %443 ]
  %451 = load i8, ptr %450, align 1, !tbaa !6
  switch i8 %451, label %469 [
    i8 0, label %473
    i8 98, label %452
    i8 119, label %456
  ]

452:                                              ; preds = %447
  %453 = getelementptr inbounds i8, ptr %449, i64 1
  %454 = load i8, ptr %449, align 1, !tbaa !6
  %455 = getelementptr inbounds i8, ptr %448, i64 1
  store i8 %454, ptr %448, align 1, !tbaa !6
  br label %469

456:                                              ; preds = %447
  %457 = ptrtoint ptr %448 to i64
  %458 = and i64 %457, 1
  %459 = getelementptr inbounds i8, ptr %448, i64 %458
  %460 = getelementptr inbounds i8, ptr %449, i64 1
  %461 = load i8, ptr %460, align 1, !tbaa !6
  %462 = zext i8 %461 to i16
  %463 = shl nuw i16 %462, 8
  %464 = load i8, ptr %449, align 1, !tbaa !6
  %465 = zext i8 %464 to i16
  %466 = or disjoint i16 %463, %465
  store i16 %466, ptr %459, align 2, !tbaa !9
  %467 = getelementptr inbounds i8, ptr %449, i64 2
  %468 = getelementptr inbounds i8, ptr %459, i64 2
  br label %469

469:                                              ; preds = %456, %452, %447
  %470 = phi ptr [ %468, %456 ], [ %455, %452 ], [ %448, %447 ]
  %471 = phi ptr [ %467, %456 ], [ %453, %452 ], [ %449, %447 ]
  %472 = getelementptr inbounds i8, ptr %450, i64 1
  br label %447, !llvm.loop !11

473:                                              ; preds = %447
  %474 = load i8, ptr %5, align 1, !tbaa !33
  %475 = zext i8 %474 to i32
  %476 = icmp ult i8 %474, 2
  br i1 %476, label %477, label %478

477:                                              ; preds = %473
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.14, i32 noundef %475) #9
  br label %507

478:                                              ; preds = %473
  %479 = load i8, ptr %67, align 1, !tbaa !35
  switch i8 %479, label %480 [
    i8 5, label %486
    i8 4, label %486
    i8 2, label %486
    i8 1, label %486
  ]

480:                                              ; preds = %478
  %481 = zext i8 %474 to i64
  %482 = getelementptr inbounds i8, ptr %445, i64 %481
  %483 = sub nsw i32 %446, %475
  %484 = add nuw nsw i32 %444, %475
  %485 = icmp sgt i32 %483, 1
  br i1 %485, label %443, label %486, !llvm.loop !47

486:                                              ; preds = %480, %478, %478, %478, %478, %436
  %487 = phi ptr [ %440, %436 ], [ %482, %480 ], [ %445, %478 ], [ %445, %478 ], [ %445, %478 ], [ %445, %478 ]
  %488 = phi i32 [ %438, %436 ], [ %484, %480 ], [ %444, %478 ], [ %444, %478 ], [ %444, %478 ], [ %444, %478 ]
  %489 = ptrtoint ptr %487 to i64
  %490 = ptrtoint ptr %440 to i64
  %491 = sub i64 %489, %490
  %492 = trunc i64 %491 to i32
  %493 = icmp eq i32 %492, 0
  br i1 %493, label %494, label %497

494:                                              ; preds = %486
  %495 = getelementptr inbounds i8, ptr %362, i64 16
  store ptr null, ptr %495, align 8, !tbaa !48
  %496 = getelementptr inbounds i8, ptr %362, i64 24
  store i32 0, ptr %496, align 8, !tbaa !50
  br label %507

497:                                              ; preds = %486
  %498 = shl i64 %491, 32
  %499 = ashr exact i64 %498, 32
  %500 = call ptr @malloc(i64 noundef %499) #10
  %501 = getelementptr inbounds i8, ptr %362, i64 16
  store ptr %500, ptr %501, align 8, !tbaa !48
  %502 = icmp eq ptr %500, null
  br i1 %502, label %503, label %505

503:                                              ; preds = %497
  %504 = getelementptr inbounds i8, ptr %362, i64 24
  store i32 0, ptr %504, align 8, !tbaa !50
  br label %507

505:                                              ; preds = %497
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %500, ptr noundef align 1 %440, i64 noundef %499, i1 noundef false) #9
  %506 = getelementptr inbounds i8, ptr %362, i64 24
  store i32 %492, ptr %506, align 8, !tbaa !50
  br label %507

507:                                              ; preds = %505, %503, %494, %477, %370, %366
  %508 = phi i32 [ -1, %366 ], [ 0, %370 ], [ -1, %477 ], [ %488, %505 ], [ -11, %503 ], [ %488, %494 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %5) #9
  %509 = icmp sgt i32 %508, -1
  br i1 %509, label %510, label %519

510:                                              ; preds = %507
  %511 = zext nneg i32 %508 to i64
  %512 = getelementptr inbounds i8, ptr %300, i64 %511
  %513 = add nsw i32 %508, %302
  %514 = sub nsw i32 %301, %508
  %515 = add nuw nsw i64 %299, 1
  %516 = load i8, ptr %285, align 4, !tbaa !45
  %517 = zext i8 %516 to i64
  %518 = icmp ult i64 %515, %517
  br i1 %518, label %298, label %519, !llvm.loop !51

519:                                              ; preds = %510, %507, %333, %292
  %520 = phi i32 [ -1, %333 ], [ -11, %292 ], [ %508, %507 ], [ %508, %510 ]
  %521 = phi i32 [ %302, %333 ], [ %238, %292 ], [ %513, %510 ], [ %302, %507 ]
  %522 = phi i32 [ %301, %333 ], [ %239, %292 ], [ %514, %510 ], [ %301, %507 ]
  %523 = phi ptr [ %300, %333 ], [ %240, %292 ], [ %512, %510 ], [ %300, %507 ]
  %524 = phi i1 [ false, %333 ], [ false, %292 ], [ true, %510 ], [ %509, %507 ]
  %525 = phi i32 [ 4, %333 ], [ 4, %292 ], [ 0, %510 ], [ 4, %507 ]
  br i1 %524, label %526, label %542

526:                                              ; preds = %519, %290
  %527 = phi i32 [ %520, %519 ], [ %137, %290 ]
  %528 = phi i32 [ %521, %519 ], [ %238, %290 ]
  %529 = phi i32 [ %522, %519 ], [ %239, %290 ]
  %530 = phi ptr [ %523, %519 ], [ %240, %290 ]
  %531 = icmp slt i32 %529, 9
  br i1 %531, label %542, label %532

532:                                              ; preds = %526
  %533 = getelementptr inbounds i8, ptr %530, i64 1
  %534 = load i8, ptr %533, align 1, !tbaa !52
  %535 = icmp eq i8 %534, 4
  br i1 %535, label %536, label %542

536:                                              ; preds = %532
  %537 = getelementptr inbounds i8, ptr %530, i64 3
  %538 = load i8, ptr %537, align 1, !tbaa !53
  %539 = icmp eq i8 %538, 0
  %540 = zext i1 %539 to i32
  %541 = select i1 %539, i32 %528, i32 %141
  br label %542

542:                                              ; preds = %536, %532, %526, %519, %288, %280, %247, %228, %143
  %543 = phi i32 [ -1, %228 ], [ -1, %288 ], [ %520, %519 ], [ -11, %143 ], [ -11, %247 ], [ %137, %280 ], [ %527, %532 ], [ %527, %526 ], [ %527, %536 ]
  %544 = phi i32 [ %197, %228 ], [ %238, %288 ], [ %521, %519 ], [ %138, %143 ], [ %238, %247 ], [ %238, %280 ], [ %528, %532 ], [ %528, %526 ], [ %528, %536 ]
  %545 = phi i32 [ %196, %228 ], [ %239, %288 ], [ %522, %519 ], [ %139, %143 ], [ %239, %247 ], [ %239, %280 ], [ %529, %532 ], [ %529, %526 ], [ %529, %536 ]
  %546 = phi ptr [ %195, %228 ], [ %240, %288 ], [ %523, %519 ], [ %140, %143 ], [ %240, %247 ], [ %240, %280 ], [ %530, %532 ], [ %530, %526 ], [ %530, %536 ]
  %547 = phi i32 [ 4, %228 ], [ 4, %288 ], [ %525, %519 ], [ 4, %143 ], [ 4, %247 ], [ 1, %280 ], [ 1, %532 ], [ 1, %526 ], [ %540, %536 ]
  %548 = phi i32 [ %141, %228 ], [ %141, %288 ], [ %141, %519 ], [ %141, %143 ], [ %141, %247 ], [ %238, %280 ], [ %528, %532 ], [ %528, %526 ], [ %541, %536 ]
  switch i32 %547, label %550 [
    i32 0, label %136
    i32 4, label %549
  ], !llvm.loop !54

549:                                              ; preds = %542
  call fastcc void @clear_interface(ptr noundef nonnull %134)
  br label %550

550:                                              ; preds = %136, %542, %549
  %551 = phi i32 [ %543, %549 ], [ %548, %542 ], [ %138, %136 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %6) #9
  %552 = icmp slt i32 %551, 0
  br i1 %552, label %557, label %553

553:                                              ; preds = %550
  %554 = zext nneg i32 %551 to i64
  %555 = getelementptr inbounds i8, ptr %118, i64 %554
  %556 = sub nsw i32 %117, %551
  br label %557

557:                                              ; preds = %550, %127, %108, %553
  %558 = phi i32 [ %75, %108 ], [ %556, %553 ], [ %117, %127 ], [ %117, %550 ]
  %559 = phi i32 [ -1, %108 ], [ %551, %553 ], [ -11, %127 ], [ %551, %550 ]
  %560 = phi i32 [ 7, %108 ], [ 0, %553 ], [ 7, %127 ], [ 7, %550 ]
  %561 = phi ptr [ %74, %108 ], [ %555, %553 ], [ %118, %127 ], [ %118, %550 ]
  switch i32 %560, label %587 [
    i32 0, label %562
    i32 7, label %567
  ]

562:                                              ; preds = %557
  %563 = add nuw nsw i64 %69, 1
  %564 = load i8, ptr %43, align 4, !tbaa !28
  %565 = zext i8 %564 to i64
  %566 = icmp ult i64 %563, %565
  br i1 %566, label %68, label %587, !llvm.loop !55

567:                                              ; preds = %557
  %568 = load ptr, ptr %52, align 8, !tbaa !29
  %569 = icmp eq ptr %568, null
  br i1 %569, label %583, label %570

570:                                              ; preds = %567
  %571 = load i8, ptr %43, align 4, !tbaa !28
  %572 = icmp eq i8 %571, 0
  br i1 %572, label %581, label %573

573:                                              ; preds = %570, %573
  %574 = phi i64 [ %577, %573 ], [ 0, %570 ]
  %575 = load ptr, ptr %52, align 8, !tbaa !29
  %576 = getelementptr inbounds %struct.libusb_interface, ptr %575, i64 %574
  call fastcc void @clear_interface(ptr noundef %576)
  %577 = add nuw nsw i64 %574, 1
  %578 = load i8, ptr %43, align 4, !tbaa !28
  %579 = zext i8 %578 to i64
  %580 = icmp ult i64 %577, %579
  br i1 %580, label %573, label %581, !llvm.loop !56

581:                                              ; preds = %573, %570
  %582 = load ptr, ptr %52, align 8, !tbaa !29
  call void @free(ptr noundef %582)
  br label %583

583:                                              ; preds = %581, %567
  %584 = load ptr, ptr %58, align 8, !tbaa !31
  %585 = icmp eq ptr %584, null
  br i1 %585, label %587, label %586

586:                                              ; preds = %583
  call void @free(ptr noundef %584)
  br label %587

587:                                              ; preds = %557, %562, %54, %586, %583, %48, %46
  %588 = phi i32 [ -1, %46 ], [ -11, %48 ], [ %559, %583 ], [ %559, %586 ], [ %57, %54 ], [ %558, %562 ], [ %558, %557 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %7) #9
  ret i32 %588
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
  store i32 0, ptr %5, align 4, !tbaa !14
  %6 = getelementptr inbounds i8, ptr %0, i64 82
  %7 = load i8, ptr %6, align 2, !tbaa !57
  %8 = icmp ugt i8 %7, %1
  br i1 %8, label %9, label %79

9:                                                ; preds = %3
  %10 = tail call dereferenceable_or_null(40) ptr @malloc(i64 noundef 40) #10
  %11 = icmp eq ptr %10, null
  br i1 %11, label %79, label %12

12:                                               ; preds = %9
  %13 = load ptr, ptr @usbi_backend, align 8, !tbaa !16
  %14 = getelementptr inbounds i8, ptr %13, i64 64
  %15 = load ptr, ptr %14, align 8, !tbaa !58
  %16 = call i32 %15(ptr noundef %0, i8 noundef zeroext %1, ptr noundef nonnull %4, i64 noundef 8, ptr noundef nonnull %5) #9
  %17 = icmp slt i32 %16, 0
  br i1 %17, label %74, label %18

18:                                               ; preds = %12
  %19 = load i32, ptr %5, align 4, !tbaa !14
  %20 = icmp eq i32 %19, 0
  br label %21

21:                                               ; preds = %47, %18
  %22 = phi ptr [ %10, %18 ], [ %48, %47 ]
  %23 = phi ptr [ %4, %18 ], [ %49, %47 ]
  %24 = phi ptr [ @.str, %18 ], [ %50, %47 ]
  %25 = load i8, ptr %24, align 1, !tbaa !6
  switch i8 %25, label %47 [
    i8 0, label %51
    i8 98, label %26
    i8 119, label %30
  ]

26:                                               ; preds = %21
  %27 = getelementptr inbounds i8, ptr %23, i64 1
  %28 = load i8, ptr %23, align 1, !tbaa !6
  %29 = getelementptr inbounds i8, ptr %22, i64 1
  store i8 %28, ptr %22, align 1, !tbaa !6
  br label %47

30:                                               ; preds = %21
  %31 = ptrtoint ptr %22 to i64
  %32 = and i64 %31, 1
  %33 = getelementptr inbounds i8, ptr %22, i64 %32
  br i1 %20, label %36, label %34

34:                                               ; preds = %30
  %35 = load i16, ptr %23, align 1
  store i16 %35, ptr %33, align 1
  br label %44

36:                                               ; preds = %30
  %37 = getelementptr inbounds i8, ptr %23, i64 1
  %38 = load i8, ptr %37, align 1, !tbaa !6
  %39 = zext i8 %38 to i16
  %40 = shl nuw i16 %39, 8
  %41 = load i8, ptr %23, align 1, !tbaa !6
  %42 = zext i8 %41 to i16
  %43 = or disjoint i16 %40, %42
  store i16 %43, ptr %33, align 2, !tbaa !9
  br label %44

44:                                               ; preds = %36, %34
  %45 = getelementptr inbounds i8, ptr %23, i64 2
  %46 = getelementptr inbounds i8, ptr %33, i64 2
  br label %47

47:                                               ; preds = %44, %26, %21
  %48 = phi ptr [ %46, %44 ], [ %29, %26 ], [ %22, %21 ]
  %49 = phi ptr [ %45, %44 ], [ %27, %26 ], [ %23, %21 ]
  %50 = getelementptr inbounds i8, ptr %24, i64 1
  br label %21, !llvm.loop !11

51:                                               ; preds = %21
  %52 = getelementptr inbounds i8, ptr %10, i64 2
  %53 = load i16, ptr %52, align 2, !tbaa !22
  %54 = zext i16 %53 to i64
  %55 = call ptr @malloc(i64 noundef %54) #10
  %56 = icmp eq ptr %55, null
  br i1 %56, label %74, label %57

57:                                               ; preds = %51
  store i32 0, ptr %5, align 4, !tbaa !14
  %58 = load ptr, ptr %14, align 8, !tbaa !58
  %59 = call i32 %58(ptr noundef %0, i8 noundef zeroext %1, ptr noundef nonnull %55, i64 noundef %54, ptr noundef nonnull %5) #9
  %60 = icmp slt i32 %59, 0
  br i1 %60, label %74, label %61

61:                                               ; preds = %57
  %62 = getelementptr inbounds i8, ptr %0, i64 72
  %63 = load ptr, ptr %62, align 8, !tbaa !24
  %64 = load i32, ptr %5, align 4, !tbaa !14
  %65 = call fastcc i32 @parse_configuration(ptr noundef %63, ptr noundef nonnull %10, ptr noundef nonnull %55, i32 noundef %64)
  %66 = icmp slt i32 %65, 0
  br i1 %66, label %67, label %69

67:                                               ; preds = %61
  %68 = load ptr, ptr %62, align 8, !tbaa !24
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %68, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_config_descriptor, ptr noundef nonnull @.str.1, i32 noundef %65) #9
  br label %74

69:                                               ; preds = %61
  %70 = icmp eq i32 %65, 0
  br i1 %70, label %73, label %71

71:                                               ; preds = %69
  %72 = load ptr, ptr %62, align 8, !tbaa !24
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %72, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_get_config_descriptor, ptr noundef nonnull @.str.2) #9
  br label %73

73:                                               ; preds = %69, %71
  call void @free(ptr noundef %55)
  store ptr %10, ptr %2, align 8, !tbaa !16
  br label %79

74:                                               ; preds = %51, %57, %12, %67
  %75 = phi ptr [ null, %12 ], [ %55, %57 ], [ %55, %67 ], [ null, %51 ]
  %76 = phi i32 [ %16, %12 ], [ %59, %57 ], [ %65, %67 ], [ -11, %51 ]
  call void @free(ptr noundef %10)
  %77 = icmp eq ptr %75, null
  br i1 %77, label %79, label %78

78:                                               ; preds = %74
  call void @free(ptr noundef %75)
  br label %79

79:                                               ; preds = %74, %78, %9, %3, %73
  %80 = phi i32 [ 0, %73 ], [ -5, %3 ], [ -11, %9 ], [ %76, %78 ], [ %76, %74 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #9
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %4) #9
  ret i32 %80
}

; Function Attrs: nounwind uwtable
define hidden i32 @usbi_get_config_index_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2) local_unnamed_addr #2 {
  %4 = alloca [6 x i8], align 1
  %5 = alloca i32, align 4
  %6 = getelementptr inbounds i8, ptr %0, i64 82
  %7 = load i8, ptr %6, align 2, !tbaa !57
  %8 = icmp eq i8 %7, 0
  br i1 %8, label %32, label %9

9:                                                ; preds = %3
  %10 = load ptr, ptr @usbi_backend, align 8, !tbaa !16
  %11 = getelementptr inbounds i8, ptr %10, i64 64
  %12 = getelementptr inbounds i8, ptr %4, i64 5
  br label %18

13:                                               ; preds = %29
  %14 = add nuw nsw i32 %19, 1
  %15 = load i8, ptr %6, align 2, !tbaa !57
  %16 = zext i8 %15 to i32
  %17 = icmp ult i32 %14, %16
  br i1 %17, label %18, label %32, !llvm.loop !59

18:                                               ; preds = %9, %13
  %19 = phi i32 [ 0, %9 ], [ %14, %13 ]
  %20 = phi i32 [ undef, %9 ], [ %30, %13 ]
  call void @llvm.lifetime.start.p0(i64 6, ptr nonnull %4) #9
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %5) #9
  %21 = load ptr, ptr %11, align 8, !tbaa !58
  %22 = trunc nuw i32 %19 to i8
  %23 = call i32 %21(ptr noundef %0, i8 noundef zeroext %22, ptr noundef nonnull %4, i64 noundef 6, ptr noundef nonnull %5) #9
  %24 = icmp slt i32 %23, 0
  br i1 %24, label %29, label %25

25:                                               ; preds = %18
  %26 = load i8, ptr %12, align 1, !tbaa !6
  %27 = icmp eq i8 %26, %1
  br i1 %27, label %28, label %29

28:                                               ; preds = %25
  store i32 %19, ptr %2, align 4, !tbaa !14
  br label %29

29:                                               ; preds = %25, %18, %28
  %30 = phi i32 [ 0, %28 ], [ %23, %18 ], [ %20, %25 ]
  %31 = phi i1 [ false, %28 ], [ false, %18 ], [ true, %25 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #9
  call void @llvm.lifetime.end.p0(i64 6, ptr nonnull %4) #9
  br i1 %31, label %13, label %33

32:                                               ; preds = %13, %3
  store i32 -1, ptr %2, align 4, !tbaa !14
  br label %33

33:                                               ; preds = %29, %32
  %34 = phi i32 [ 0, %32 ], [ %30, %29 ]
  ret i32 %34
}

; Function Attrs: nounwind uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_config_descriptor_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2) local_unnamed_addr #2 {
  %4 = alloca [6 x i8], align 1
  %5 = alloca i32, align 4
  %6 = getelementptr inbounds i8, ptr %0, i64 82
  %7 = load i8, ptr %6, align 2, !tbaa !57
  %8 = icmp eq i8 %7, 0
  br i1 %8, label %34, label %9

9:                                                ; preds = %3
  %10 = load ptr, ptr @usbi_backend, align 8, !tbaa !16
  %11 = getelementptr inbounds i8, ptr %10, i64 64
  %12 = getelementptr inbounds i8, ptr %4, i64 5
  br label %18

13:                                               ; preds = %30
  %14 = add nuw nsw i32 %20, 1
  %15 = load i8, ptr %6, align 2, !tbaa !57
  %16 = zext i8 %15 to i32
  %17 = icmp ult i32 %14, %16
  br i1 %17, label %18, label %34, !llvm.loop !59

18:                                               ; preds = %13, %9
  %19 = phi i32 [ undef, %9 ], [ %31, %13 ]
  %20 = phi i32 [ 0, %9 ], [ %14, %13 ]
  %21 = phi i32 [ undef, %9 ], [ %32, %13 ]
  call void @llvm.lifetime.start.p0(i64 6, ptr nonnull %4) #9
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %5) #9
  %22 = load ptr, ptr %11, align 8, !tbaa !58
  %23 = trunc nuw i32 %20 to i8
  %24 = call i32 %22(ptr noundef %0, i8 noundef zeroext %23, ptr noundef nonnull %4, i64 noundef 6, ptr noundef nonnull %5) #9
  %25 = icmp slt i32 %24, 0
  br i1 %25, label %30, label %26

26:                                               ; preds = %18
  %27 = load i8, ptr %12, align 1, !tbaa !6
  %28 = icmp eq i8 %27, %1
  br i1 %28, label %29, label %30

29:                                               ; preds = %26
  br label %30

30:                                               ; preds = %29, %26, %18
  %31 = phi i32 [ %19, %18 ], [ %20, %29 ], [ %19, %26 ]
  %32 = phi i32 [ %24, %18 ], [ 0, %29 ], [ %21, %26 ]
  %33 = phi i1 [ false, %18 ], [ false, %29 ], [ true, %26 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #9
  call void @llvm.lifetime.end.p0(i64 6, ptr nonnull %4) #9
  br i1 %33, label %13, label %34

34:                                               ; preds = %13, %30, %3
  %35 = phi i32 [ -1, %3 ], [ %31, %30 ], [ -1, %13 ]
  %36 = phi i32 [ 0, %3 ], [ %32, %30 ], [ 0, %13 ]
  %37 = icmp slt i32 %36, 0
  br i1 %37, label %43, label %38

38:                                               ; preds = %34
  %39 = icmp eq i32 %35, -1
  br i1 %39, label %43, label %40

40:                                               ; preds = %38
  %41 = trunc i32 %35 to i8
  %42 = call i32 @libusb_get_config_descriptor(ptr noundef %0, i8 noundef zeroext %41, ptr noundef %2)
  br label %43

43:                                               ; preds = %38, %34, %40
  %44 = phi i32 [ %42, %40 ], [ %36, %34 ], [ -5, %38 ]
  ret i32 %44
}

; Function Attrs: nounwind uwtable
define void @libusb_free_config_descriptor(ptr noundef %0) local_unnamed_addr #2 {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %27, label %3

3:                                                ; preds = %1
  %4 = getelementptr inbounds i8, ptr %0, i64 16
  %5 = load ptr, ptr %4, align 8, !tbaa !29
  %6 = icmp eq ptr %5, null
  br i1 %6, label %21, label %7

7:                                                ; preds = %3
  %8 = getelementptr inbounds i8, ptr %0, i64 4
  %9 = load i8, ptr %8, align 4, !tbaa !28
  %10 = icmp eq i8 %9, 0
  br i1 %10, label %19, label %11

11:                                               ; preds = %7, %11
  %12 = phi i64 [ %15, %11 ], [ 0, %7 ]
  %13 = load ptr, ptr %4, align 8, !tbaa !29
  %14 = getelementptr inbounds %struct.libusb_interface, ptr %13, i64 %12
  tail call fastcc void @clear_interface(ptr noundef %14)
  %15 = add nuw nsw i64 %12, 1
  %16 = load i8, ptr %8, align 4, !tbaa !28
  %17 = zext i8 %16 to i64
  %18 = icmp ult i64 %15, %17
  br i1 %18, label %11, label %19, !llvm.loop !56

19:                                               ; preds = %11, %7
  %20 = load ptr, ptr %4, align 8, !tbaa !29
  tail call void @free(ptr noundef %20)
  br label %21

21:                                               ; preds = %19, %3
  %22 = getelementptr inbounds i8, ptr %0, i64 24
  %23 = load ptr, ptr %22, align 8, !tbaa !31
  %24 = icmp eq ptr %23, null
  br i1 %24, label %26, label %25

25:                                               ; preds = %21
  tail call void @free(ptr noundef %23)
  br label %26

26:                                               ; preds = %21, %25
  tail call void @free(ptr noundef %0)
  br label %27

27:                                               ; preds = %1, %26
  ret void
}

; Function Attrs: nounwind uwtable
define i32 @libusb_get_string_descriptor_ascii(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2, i32 noundef %3) local_unnamed_addr #2 {
  %5 = alloca [255 x i8], align 16
  call void @llvm.lifetime.start.p0(i64 255, ptr nonnull %5) #9
  %6 = icmp eq i8 %1, 0
  br i1 %6, label %65, label %7

7:                                                ; preds = %4
  %8 = call i32 @libusb_control_transfer(ptr noundef %0, i8 noundef zeroext -128, i8 noundef zeroext 6, i16 noundef zeroext 768, i16 noundef zeroext 0, ptr noundef nonnull %5, i16 noundef zeroext 255, i32 noundef 1000) #9
  %9 = icmp slt i32 %8, 0
  br i1 %9, label %65, label %10

10:                                               ; preds = %7
  %11 = icmp slt i32 %8, 4
  br i1 %11, label %65, label %12

12:                                               ; preds = %10
  %13 = getelementptr inbounds i8, ptr %5, i64 2
  %14 = load i8, ptr %13, align 2, !tbaa !6
  %15 = zext i8 %14 to i16
  %16 = getelementptr inbounds i8, ptr %5, i64 3
  %17 = load i8, ptr %16, align 1, !tbaa !6
  %18 = zext i8 %17 to i16
  %19 = shl nuw i16 %18, 8
  %20 = or disjoint i16 %19, %15
  %21 = zext i8 %1 to i16
  %22 = or disjoint i16 %21, 768
  %23 = call i32 @libusb_control_transfer(ptr noundef %0, i8 noundef zeroext -128, i8 noundef zeroext 6, i16 noundef zeroext %22, i16 noundef zeroext %20, ptr noundef nonnull %5, i16 noundef zeroext 255, i32 noundef 1000) #9
  %24 = icmp slt i32 %23, 0
  br i1 %24, label %65, label %25

25:                                               ; preds = %12
  %26 = getelementptr inbounds i8, ptr %5, i64 1
  %27 = load i8, ptr %26, align 1, !tbaa !6
  %28 = icmp ne i8 %27, 3
  %29 = load i8, ptr %5, align 16
  %30 = zext i8 %29 to i32
  %31 = icmp slt i32 %23, %30
  %32 = select i1 %28, i1 true, i1 %31
  br i1 %32, label %65, label %33

33:                                               ; preds = %25
  %34 = icmp ugt i8 %29, 2
  %35 = icmp sgt i32 %3, 1
  %36 = and i1 %34, %35
  br i1 %36, label %37, label %61

37:                                               ; preds = %33
  %38 = add nsw i32 %3, -1
  %39 = sext i32 %38 to i64
  %40 = zext i8 %29 to i64
  br label %41

41:                                               ; preds = %37, %51
  %42 = phi i64 [ 2, %37 ], [ %55, %51 ]
  %43 = phi i64 [ 0, %37 ], [ %54, %51 ]
  %44 = or disjoint i64 %42, 1
  %45 = getelementptr inbounds [255 x i8], ptr %5, i64 0, i64 %44
  %46 = load i8, ptr %45, align 1, !tbaa !6
  %47 = icmp eq i8 %46, 0
  br i1 %47, label %48, label %51

48:                                               ; preds = %41
  %49 = getelementptr inbounds [255 x i8], ptr %5, i64 0, i64 %42
  %50 = load i8, ptr %49, align 2, !tbaa !6
  br label %51

51:                                               ; preds = %41, %48
  %52 = phi i8 [ %50, %48 ], [ 63, %41 ]
  %53 = getelementptr inbounds i8, ptr %2, i64 %43
  store i8 %52, ptr %53, align 1, !tbaa !6
  %54 = add nuw nsw i64 %43, 1
  %55 = add nuw nsw i64 %42, 2
  %56 = icmp ult i64 %55, %40
  %57 = icmp slt i64 %54, %39
  %58 = select i1 %56, i1 %57, i1 false
  br i1 %58, label %41, label %59, !llvm.loop !60

59:                                               ; preds = %51
  %60 = trunc nuw nsw i64 %54 to i32
  br label %61

61:                                               ; preds = %59, %33
  %62 = phi i32 [ 0, %33 ], [ %60, %59 ]
  %63 = zext nneg i32 %62 to i64
  %64 = getelementptr inbounds i8, ptr %2, i64 %63
  store i8 0, ptr %64, align 1, !tbaa !6
  br label %65

65:                                               ; preds = %25, %12, %10, %7, %4, %61
  %66 = phi i32 [ %62, %61 ], [ -2, %4 ], [ %8, %7 ], [ -1, %10 ], [ %23, %12 ], [ -1, %25 ]
  call void @llvm.lifetime.end.p0(i64 255, ptr nonnull %5) #9
  ret i32 %66
}

; Function Attrs: mustprogress nounwind willreturn allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite)
declare noalias noundef ptr @realloc(ptr allocptr nocapture noundef, i64 noundef) local_unnamed_addr #6

; Function Attrs: nounwind uwtable
define internal fastcc void @clear_interface(ptr nocapture noundef %0) unnamed_addr #2 {
  %2 = load ptr, ptr %0, align 8, !tbaa !39
  %3 = icmp eq ptr %2, null
  br i1 %3, label %45, label %4

4:                                                ; preds = %1
  %5 = getelementptr inbounds i8, ptr %0, i64 8
  %6 = load i32, ptr %5, align 8, !tbaa !37
  %7 = icmp sgt i32 %6, 0
  br i1 %7, label %8, label %43

8:                                                ; preds = %4, %38
  %9 = phi i64 [ %39, %38 ], [ 0, %4 ]
  %10 = load ptr, ptr %0, align 8, !tbaa !39
  %11 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %10, i64 %9
  %12 = getelementptr inbounds i8, ptr %11, i64 24
  %13 = load ptr, ptr %12, align 8, !tbaa !43
  %14 = icmp eq ptr %13, null
  br i1 %14, label %16, label %15

15:                                               ; preds = %8
  tail call void @free(ptr noundef %13)
  br label %16

16:                                               ; preds = %15, %8
  %17 = getelementptr inbounds i8, ptr %11, i64 16
  %18 = load ptr, ptr %17, align 8, !tbaa !46
  %19 = icmp eq ptr %18, null
  br i1 %19, label %38, label %20

20:                                               ; preds = %16
  %21 = getelementptr inbounds i8, ptr %11, i64 4
  %22 = load i8, ptr %21, align 4, !tbaa !45
  %23 = icmp eq i8 %22, 0
  br i1 %23, label %36, label %24

24:                                               ; preds = %20, %31
  %25 = phi i64 [ %32, %31 ], [ 0, %20 ]
  %26 = load ptr, ptr %17, align 8, !tbaa !46
  %27 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %26, i64 %25, i32 8
  %28 = load ptr, ptr %27, align 8, !tbaa !48
  %29 = icmp eq ptr %28, null
  br i1 %29, label %31, label %30

30:                                               ; preds = %24
  tail call void @free(ptr noundef %28)
  br label %31

31:                                               ; preds = %24, %30
  %32 = add nuw nsw i64 %25, 1
  %33 = load i8, ptr %21, align 4, !tbaa !45
  %34 = zext i8 %33 to i64
  %35 = icmp ult i64 %32, %34
  br i1 %35, label %24, label %36, !llvm.loop !61

36:                                               ; preds = %31, %20
  %37 = load ptr, ptr %17, align 8, !tbaa !46
  tail call void @free(ptr noundef %37)
  br label %38

38:                                               ; preds = %36, %16
  %39 = add nuw nsw i64 %9, 1
  %40 = load i32, ptr %5, align 8, !tbaa !37
  %41 = sext i32 %40 to i64
  %42 = icmp slt i64 %39, %41
  br i1 %42, label %8, label %43, !llvm.loop !62

43:                                               ; preds = %38, %4
  %44 = load ptr, ptr %0, align 8, !tbaa !39
  tail call void @free(ptr noundef %44)
  store ptr null, ptr %0, align 8, !tbaa !39
  br label %45

45:                                               ; preds = %43, %1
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
!11 = distinct !{!11, !12, !13}
!12 = !{!"llvm.loop.mustprogress"}
!13 = !{!"llvm.loop.unroll.disable"}
!14 = !{!15, !15, i64 0}
!15 = !{!"int", !7, i64 0}
!16 = !{!17, !17, i64 0}
!17 = !{!"any pointer", !7, i64 0}
!18 = !{!19, !17, i64 48}
!19 = !{!"usbi_os_backend", !17, i64 0, !17, i64 8, !17, i64 16, !17, i64 24, !17, i64 32, !17, i64 40, !17, i64 48, !17, i64 56, !17, i64 64, !17, i64 72, !17, i64 80, !17, i64 88, !17, i64 96, !17, i64 104, !17, i64 112, !17, i64 120, !17, i64 128, !17, i64 136, !17, i64 144, !17, i64 152, !17, i64 160, !17, i64 168, !17, i64 176, !17, i64 184, !17, i64 192, !20, i64 200, !20, i64 208, !20, i64 216, !20, i64 224}
!20 = !{!"long", !7, i64 0}
!21 = !{!19, !17, i64 56}
!22 = !{!23, !10, i64 2}
!23 = !{!"libusb_config_descriptor", !7, i64 0, !7, i64 1, !10, i64 2, !7, i64 4, !7, i64 5, !7, i64 6, !7, i64 7, !7, i64 8, !17, i64 16, !17, i64 24, !15, i64 32}
!24 = !{!25, !17, i64 72}
!25 = !{!"libusb_device", !26, i64 0, !15, i64 64, !17, i64 72, !7, i64 80, !7, i64 81, !7, i64 82, !15, i64 84, !27, i64 88, !20, i64 104, !7, i64 112}
!26 = !{!"_opaque_pthread_mutex_t", !20, i64 0, !7, i64 8}
!27 = !{!"list_head", !17, i64 0, !17, i64 8}
!28 = !{!23, !7, i64 4}
!29 = !{!23, !17, i64 16}
!30 = !{!23, !7, i64 0}
!31 = !{!23, !17, i64 24}
!32 = !{!23, !15, i64 32}
!33 = !{!34, !7, i64 0}
!34 = !{!"usb_descriptor_header", !7, i64 0, !7, i64 1}
!35 = !{!34, !7, i64 1}
!36 = distinct !{!36, !12, !13}
!37 = !{!38, !15, i64 8}
!38 = !{!"libusb_interface", !17, i64 0, !15, i64 8}
!39 = !{!38, !17, i64 0}
!40 = !{!41, !7, i64 0}
!41 = !{!"libusb_interface_descriptor", !7, i64 0, !7, i64 1, !7, i64 2, !7, i64 3, !7, i64 4, !7, i64 5, !7, i64 6, !7, i64 7, !7, i64 8, !17, i64 16, !17, i64 24, !15, i64 32}
!42 = distinct !{!42, !12, !13}
!43 = !{!41, !17, i64 24}
!44 = !{!41, !15, i64 32}
!45 = !{!41, !7, i64 4}
!46 = !{!41, !17, i64 16}
!47 = distinct !{!47, !12, !13}
!48 = !{!49, !17, i64 16}
!49 = !{!"libusb_endpoint_descriptor", !7, i64 0, !7, i64 1, !7, i64 2, !7, i64 3, !10, i64 4, !7, i64 6, !7, i64 7, !7, i64 8, !17, i64 16, !15, i64 24}
!50 = !{!49, !15, i64 24}
!51 = distinct !{!51, !12, !13}
!52 = !{!41, !7, i64 1}
!53 = !{!41, !7, i64 3}
!54 = distinct !{!54, !12, !13}
!55 = distinct !{!55, !12, !13}
!56 = distinct !{!56, !12, !13}
!57 = !{!25, !7, i64 82}
!58 = !{!19, !17, i64 64}
!59 = distinct !{!59, !12, !13}
!60 = distinct !{!60, !12, !13}
!61 = distinct !{!61, !12, !13}
!62 = distinct !{!62, !12, !13}
