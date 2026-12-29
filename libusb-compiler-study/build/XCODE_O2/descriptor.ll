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

6:                                                ; preds = %25, %4
  %7 = phi ptr [ %2, %4 ], [ %26, %25 ]
  %8 = phi ptr [ %0, %4 ], [ %27, %25 ]
  %9 = phi ptr [ %1, %4 ], [ %28, %25 ]
  %10 = load i8, ptr %9, align 1, !tbaa !6
  switch i8 %10, label %25 [
    i8 0, label %29
    i8 98, label %11
    i8 119, label %15
  ]

11:                                               ; preds = %6
  %12 = getelementptr inbounds i8, ptr %8, i64 1
  %13 = load i8, ptr %8, align 1, !tbaa !6
  %14 = getelementptr inbounds i8, ptr %7, i64 1
  store i8 %13, ptr %7, align 1, !tbaa !6
  br label %25

15:                                               ; preds = %6
  %16 = ptrtoint ptr %7 to i64
  %17 = and i64 %16, 1
  %18 = getelementptr inbounds i8, ptr %7, i64 %17
  %19 = load i16, ptr %8, align 1
  br i1 %5, label %21, label %20

20:                                               ; preds = %15
  store i16 %19, ptr %18, align 1
  br label %22

21:                                               ; preds = %15
  store i16 %19, ptr %18, align 2, !tbaa !9
  br label %22

22:                                               ; preds = %21, %20
  %23 = getelementptr inbounds i8, ptr %8, i64 2
  %24 = getelementptr inbounds i8, ptr %18, i64 2
  br label %25

25:                                               ; preds = %6, %11, %22
  %26 = phi ptr [ %24, %22 ], [ %14, %11 ], [ %7, %6 ]
  %27 = phi ptr [ %23, %22 ], [ %12, %11 ], [ %8, %6 ]
  %28 = getelementptr inbounds i8, ptr %9, i64 1
  br label %6, !llvm.loop !11

29:                                               ; preds = %6
  %30 = ptrtoint ptr %8 to i64
  %31 = ptrtoint ptr %0 to i64
  %32 = sub i64 %30, %31
  %33 = trunc i64 %32 to i32
  ret i32 %33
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
  %7 = load ptr, ptr %6, align 8, !tbaa !17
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
  br i1 %6, label %66, label %7

7:                                                ; preds = %2
  %8 = load ptr, ptr @usbi_backend, align 8, !tbaa !15
  %9 = getelementptr inbounds i8, ptr %8, i64 56
  %10 = load ptr, ptr %9, align 8, !tbaa !20
  %11 = call i32 %10(ptr noundef %0, ptr noundef nonnull %3, i64 noundef 8, ptr noundef nonnull %4) #9
  %12 = icmp slt i32 %11, 0
  br i1 %12, label %62, label %13

13:                                               ; preds = %7
  %14 = load i32, ptr %4, align 4, !tbaa !13
  %15 = icmp eq i32 %14, 0
  br label %16

16:                                               ; preds = %35, %13
  %17 = phi ptr [ %5, %13 ], [ %36, %35 ]
  %18 = phi ptr [ %3, %13 ], [ %37, %35 ]
  %19 = phi ptr [ @.str, %13 ], [ %38, %35 ]
  %20 = load i8, ptr %19, align 1, !tbaa !6
  switch i8 %20, label %35 [
    i8 0, label %39
    i8 98, label %21
    i8 119, label %25
  ]

21:                                               ; preds = %16
  %22 = getelementptr inbounds i8, ptr %18, i64 1
  %23 = load i8, ptr %18, align 1, !tbaa !6
  %24 = getelementptr inbounds i8, ptr %17, i64 1
  store i8 %23, ptr %17, align 1, !tbaa !6
  br label %35

25:                                               ; preds = %16
  %26 = ptrtoint ptr %17 to i64
  %27 = and i64 %26, 1
  %28 = getelementptr inbounds i8, ptr %17, i64 %27
  %29 = load i16, ptr %18, align 1
  br i1 %15, label %31, label %30

30:                                               ; preds = %25
  store i16 %29, ptr %28, align 1
  br label %32

31:                                               ; preds = %25
  store i16 %29, ptr %28, align 2, !tbaa !9
  br label %32

32:                                               ; preds = %31, %30
  %33 = getelementptr inbounds i8, ptr %18, i64 2
  %34 = getelementptr inbounds i8, ptr %28, i64 2
  br label %35

35:                                               ; preds = %32, %21, %16
  %36 = phi ptr [ %34, %32 ], [ %24, %21 ], [ %17, %16 ]
  %37 = phi ptr [ %33, %32 ], [ %22, %21 ], [ %18, %16 ]
  %38 = getelementptr inbounds i8, ptr %19, i64 1
  br label %16, !llvm.loop !11

39:                                               ; preds = %16
  %40 = getelementptr inbounds i8, ptr %5, i64 2
  %41 = load i16, ptr %40, align 2, !tbaa !21
  %42 = zext i16 %41 to i64
  %43 = call ptr @malloc(i64 noundef %42) #10
  %44 = icmp eq ptr %43, null
  br i1 %44, label %62, label %45

45:                                               ; preds = %39
  %46 = load ptr, ptr %9, align 8, !tbaa !20
  %47 = call i32 %46(ptr noundef %0, ptr noundef nonnull %43, i64 noundef %42, ptr noundef nonnull %4) #9
  %48 = icmp slt i32 %47, 0
  br i1 %48, label %64, label %49

49:                                               ; preds = %45
  %50 = getelementptr inbounds i8, ptr %0, i64 72
  %51 = load ptr, ptr %50, align 8, !tbaa !23
  %52 = load i32, ptr %4, align 4, !tbaa !13
  %53 = call fastcc i32 @parse_configuration(ptr noundef %51, ptr noundef nonnull %5, ptr noundef nonnull %43, i32 noundef %52)
  %54 = icmp slt i32 %53, 0
  br i1 %54, label %55, label %57

55:                                               ; preds = %49
  %56 = load ptr, ptr %50, align 8, !tbaa !23
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %56, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_active_config_descriptor, ptr noundef nonnull @.str.1, i32 noundef %53) #9
  br label %64

57:                                               ; preds = %49
  %58 = icmp eq i32 %53, 0
  br i1 %58, label %61, label %59

59:                                               ; preds = %57
  %60 = load ptr, ptr %50, align 8, !tbaa !23
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %60, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_get_active_config_descriptor, ptr noundef nonnull @.str.2) #9
  br label %61

61:                                               ; preds = %57, %59
  call void @free(ptr noundef nonnull %43)
  store ptr %5, ptr %1, align 8, !tbaa !15
  br label %66

62:                                               ; preds = %7, %39
  %63 = phi i32 [ -11, %39 ], [ %11, %7 ]
  call void @free(ptr noundef nonnull %5)
  br label %66

64:                                               ; preds = %55, %45
  %65 = phi i32 [ %47, %45 ], [ %53, %55 ]
  call void @free(ptr noundef nonnull %5)
  call void @free(ptr noundef nonnull %43)
  br label %66

66:                                               ; preds = %62, %64, %2, %61
  %67 = phi i32 [ 0, %61 ], [ -11, %2 ], [ %65, %64 ], [ %63, %62 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %4) #9
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3) #9
  ret i32 %67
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

9:                                                ; preds = %28, %4
  %10 = phi ptr [ %1, %4 ], [ %29, %28 ]
  %11 = phi ptr [ %2, %4 ], [ %30, %28 ]
  %12 = phi ptr [ @.str.3, %4 ], [ %31, %28 ]
  %13 = load i8, ptr %12, align 1, !tbaa !6
  switch i8 %13, label %28 [
    i8 0, label %32
    i8 98, label %14
    i8 119, label %18
  ]

14:                                               ; preds = %9
  %15 = getelementptr inbounds i8, ptr %11, i64 1
  %16 = load i8, ptr %11, align 1, !tbaa !6
  %17 = getelementptr inbounds i8, ptr %10, i64 1
  store i8 %16, ptr %10, align 1, !tbaa !6
  br label %28

18:                                               ; preds = %9
  %19 = ptrtoint ptr %10 to i64
  %20 = and i64 %19, 1
  %21 = getelementptr inbounds i8, ptr %10, i64 %20
  %22 = load i16, ptr %11, align 1
  br i1 %8, label %24, label %23

23:                                               ; preds = %18
  store i16 %22, ptr %21, align 1
  br label %25

24:                                               ; preds = %18
  store i16 %22, ptr %21, align 2, !tbaa !9
  br label %25

25:                                               ; preds = %24, %23
  %26 = getelementptr inbounds i8, ptr %11, i64 2
  %27 = getelementptr inbounds i8, ptr %21, i64 2
  br label %28

28:                                               ; preds = %25, %14, %9
  %29 = phi ptr [ %27, %25 ], [ %17, %14 ], [ %10, %9 ]
  %30 = phi ptr [ %26, %25 ], [ %15, %14 ], [ %11, %9 ]
  %31 = getelementptr inbounds i8, ptr %12, i64 1
  br label %9, !llvm.loop !11

32:                                               ; preds = %9
  %33 = getelementptr inbounds i8, ptr %1, i64 2
  %34 = load i16, ptr %33, align 2, !tbaa !21
  %35 = zext i16 %34 to i32
  %36 = getelementptr inbounds i8, ptr %1, i64 4
  %37 = load i8, ptr %36, align 4, !tbaa !27
  %38 = icmp ugt i8 %37, 32
  br i1 %38, label %39, label %41

39:                                               ; preds = %32
  %40 = zext i8 %37 to i32
  tail call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_configuration, ptr noundef nonnull @.str.4, i32 noundef %40) #9
  br label %501

41:                                               ; preds = %32
  %42 = zext nneg i8 %37 to i64
  %43 = shl nuw nsw i64 %42, 4
  %44 = tail call ptr @malloc(i64 noundef %43) #10
  %45 = getelementptr inbounds i8, ptr %1, i64 16
  store ptr %44, ptr %45, align 8, !tbaa !28
  %46 = icmp eq ptr %44, null
  br i1 %46, label %501, label %47

47:                                               ; preds = %41
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %44, i8 noundef 0, i64 noundef %43, i1 noundef false) #9
  %48 = load i8, ptr %1, align 8, !tbaa !29
  %49 = zext i8 %48 to i32
  %50 = sub nsw i32 %35, %49
  %51 = getelementptr inbounds i8, ptr %1, i64 24
  store ptr null, ptr %51, align 8, !tbaa !30
  %52 = getelementptr inbounds i8, ptr %1, i64 32
  store i32 0, ptr %52, align 8, !tbaa !31
  %53 = icmp eq i8 %37, 0
  br i1 %53, label %501, label %54

54:                                               ; preds = %47
  %55 = zext i8 %48 to i64
  %56 = getelementptr inbounds i8, ptr %2, i64 %55
  %57 = getelementptr inbounds i8, ptr %7, i64 1
  %58 = getelementptr inbounds i8, ptr %6, i64 1
  %59 = getelementptr inbounds i8, ptr %5, i64 1
  br label %60

60:                                               ; preds = %54, %470
  %61 = phi i64 [ 0, %54 ], [ %474, %470 ]
  %62 = phi ptr [ %56, %54 ], [ %472, %470 ]
  %63 = phi i32 [ %50, %54 ], [ %473, %470 ]
  %64 = icmp sgt i32 %63, 1
  br i1 %64, label %65, label %102

65:                                               ; preds = %60, %97
  %66 = phi ptr [ %99, %97 ], [ %62, %60 ]
  %67 = phi i32 [ %100, %97 ], [ %63, %60 ]
  br label %68

68:                                               ; preds = %65, %84
  %69 = phi ptr [ %85, %84 ], [ %7, %65 ]
  %70 = phi ptr [ %86, %84 ], [ %66, %65 ]
  %71 = phi ptr [ %87, %84 ], [ @.str.5, %65 ]
  %72 = load i8, ptr %71, align 1, !tbaa !6
  switch i8 %72, label %84 [
    i8 0, label %88
    i8 98, label %73
    i8 119, label %77
  ]

73:                                               ; preds = %68
  %74 = getelementptr inbounds i8, ptr %70, i64 1
  %75 = load i8, ptr %70, align 1, !tbaa !6
  %76 = getelementptr inbounds i8, ptr %69, i64 1
  store i8 %75, ptr %69, align 1, !tbaa !6
  br label %84

77:                                               ; preds = %68
  %78 = ptrtoint ptr %69 to i64
  %79 = and i64 %78, 1
  %80 = getelementptr inbounds i8, ptr %69, i64 %79
  %81 = load i16, ptr %70, align 1
  store i16 %81, ptr %80, align 2, !tbaa !9
  %82 = getelementptr inbounds i8, ptr %70, i64 2
  %83 = getelementptr inbounds i8, ptr %80, i64 2
  br label %84

84:                                               ; preds = %77, %73, %68
  %85 = phi ptr [ %83, %77 ], [ %76, %73 ], [ %69, %68 ]
  %86 = phi ptr [ %82, %77 ], [ %74, %73 ], [ %70, %68 ]
  %87 = getelementptr inbounds i8, ptr %71, i64 1
  br label %68, !llvm.loop !11

88:                                               ; preds = %68
  %89 = load i8, ptr %7, align 1, !tbaa !32
  %90 = zext i8 %89 to i32
  %91 = icmp slt i32 %67, %90
  %92 = icmp ult i8 %89, 2
  %93 = or i1 %92, %91
  br i1 %93, label %94, label %95

94:                                               ; preds = %88
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_configuration, ptr noundef nonnull @.str.6, i32 noundef %90) #9
  br label %478

95:                                               ; preds = %88
  %96 = load i8, ptr %57, align 1, !tbaa !34
  switch i8 %96, label %97 [
    i8 5, label %102
    i8 4, label %102
    i8 2, label %102
    i8 1, label %102
  ]

97:                                               ; preds = %95
  %98 = zext i8 %89 to i64
  %99 = getelementptr inbounds i8, ptr %66, i64 %98
  %100 = sub nsw i32 %67, %90
  %101 = icmp sgt i32 %100, 1
  br i1 %101, label %65, label %102, !llvm.loop !35

102:                                              ; preds = %97, %95, %95, %95, %95, %60
  %103 = phi i32 [ %63, %60 ], [ %67, %95 ], [ %67, %95 ], [ %67, %95 ], [ %67, %95 ], [ %100, %97 ]
  %104 = phi ptr [ %62, %60 ], [ %66, %95 ], [ %66, %95 ], [ %66, %95 ], [ %66, %95 ], [ %99, %97 ]
  %105 = ptrtoint ptr %104 to i64
  %106 = ptrtoint ptr %62 to i64
  %107 = sub i64 %105, %106
  %108 = trunc i64 %107 to i32
  %109 = icmp eq i32 %108, 0
  br i1 %109, label %119, label %110

110:                                              ; preds = %102
  %111 = load i32, ptr %52, align 8, !tbaa !31
  %112 = icmp eq i32 %111, 0
  br i1 %112, label %113, label %119

113:                                              ; preds = %110
  %114 = shl i64 %107, 32
  %115 = ashr exact i64 %114, 32
  %116 = call ptr @malloc(i64 noundef %115) #10
  store ptr %116, ptr %51, align 8, !tbaa !30
  %117 = icmp eq ptr %116, null
  br i1 %117, label %478, label %118

118:                                              ; preds = %113
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %116, ptr noundef align 1 %62, i64 noundef %115, i1 noundef false) #9
  store i32 %108, ptr %52, align 8, !tbaa !31
  br label %119

119:                                              ; preds = %110, %118, %102
  %120 = getelementptr inbounds %struct.libusb_interface, ptr %44, i64 %61
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %6) #9
  %121 = getelementptr inbounds i8, ptr %120, i64 8
  store i32 0, ptr %121, align 8, !tbaa !36
  br label %122

122:                                              ; preds = %461, %119
  %123 = phi i32 [ 0, %119 ], [ %453, %461 ]
  %124 = phi i32 [ %103, %119 ], [ %454, %461 ]
  %125 = phi ptr [ %104, %119 ], [ %455, %461 ]
  %126 = icmp sgt i32 %124, 8
  br i1 %126, label %127, label %467

127:                                              ; preds = %122
  %128 = load ptr, ptr %120, align 8, !tbaa !38
  %129 = load i32, ptr %121, align 8, !tbaa !36
  %130 = add nsw i32 %129, 1
  %131 = sext i32 %130 to i64
  %132 = mul nsw i64 %131, 40
  %133 = call ptr @realloc(ptr noundef %128, i64 noundef %132) #11
  %134 = icmp eq ptr %133, null
  br i1 %134, label %465, label %135

135:                                              ; preds = %127
  store ptr %133, ptr %120, align 8, !tbaa !38
  %136 = load i32, ptr %121, align 8, !tbaa !36
  %137 = sext i32 %136 to i64
  %138 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %133, i64 %137
  %139 = add nsw i32 %136, 1
  store i32 %139, ptr %121, align 8, !tbaa !36
  br label %140

140:                                              ; preds = %156, %135
  %141 = phi ptr [ %138, %135 ], [ %157, %156 ]
  %142 = phi ptr [ %125, %135 ], [ %158, %156 ]
  %143 = phi ptr [ @.str.7, %135 ], [ %159, %156 ]
  %144 = load i8, ptr %143, align 1, !tbaa !6
  switch i8 %144, label %156 [
    i8 0, label %160
    i8 98, label %145
    i8 119, label %149
  ]

145:                                              ; preds = %140
  %146 = getelementptr inbounds i8, ptr %142, i64 1
  %147 = load i8, ptr %142, align 1, !tbaa !6
  %148 = getelementptr inbounds i8, ptr %141, i64 1
  store i8 %147, ptr %141, align 1, !tbaa !6
  br label %156

149:                                              ; preds = %140
  %150 = ptrtoint ptr %141 to i64
  %151 = and i64 %150, 1
  %152 = getelementptr inbounds i8, ptr %141, i64 %151
  %153 = load i16, ptr %142, align 1
  store i16 %153, ptr %152, align 2, !tbaa !9
  %154 = getelementptr inbounds i8, ptr %142, i64 2
  %155 = getelementptr inbounds i8, ptr %152, i64 2
  br label %156

156:                                              ; preds = %149, %145, %140
  %157 = phi ptr [ %155, %149 ], [ %148, %145 ], [ %141, %140 ]
  %158 = phi ptr [ %154, %149 ], [ %146, %145 ], [ %142, %140 ]
  %159 = getelementptr inbounds i8, ptr %143, i64 1
  br label %140, !llvm.loop !11

160:                                              ; preds = %140
  %161 = getelementptr inbounds i8, ptr %138, i64 24
  %162 = getelementptr inbounds i8, ptr %138, i64 32
  %163 = getelementptr inbounds i8, ptr %138, i64 16
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(20) %163, i8 0, i64 20, i1 false)
  %164 = load i8, ptr %138, align 8, !tbaa !39
  %165 = zext i8 %164 to i32
  %166 = zext i8 %164 to i64
  %167 = getelementptr inbounds i8, ptr %125, i64 %166
  %168 = add nsw i32 %123, %165
  %169 = sub nsw i32 %124, %165
  %170 = icmp sgt i32 %169, 1
  br i1 %170, label %171, label %208

171:                                              ; preds = %160, %202
  %172 = phi ptr [ %204, %202 ], [ %167, %160 ]
  %173 = phi i32 [ %206, %202 ], [ %169, %160 ]
  %174 = phi i32 [ %205, %202 ], [ %168, %160 ]
  br label %175

175:                                              ; preds = %191, %171
  %176 = phi ptr [ %192, %191 ], [ %6, %171 ]
  %177 = phi ptr [ %193, %191 ], [ %172, %171 ]
  %178 = phi ptr [ %194, %191 ], [ @.str.5, %171 ]
  %179 = load i8, ptr %178, align 1, !tbaa !6
  switch i8 %179, label %191 [
    i8 0, label %195
    i8 98, label %180
    i8 119, label %184
  ]

180:                                              ; preds = %175
  %181 = getelementptr inbounds i8, ptr %177, i64 1
  %182 = load i8, ptr %177, align 1, !tbaa !6
  %183 = getelementptr inbounds i8, ptr %176, i64 1
  store i8 %182, ptr %176, align 1, !tbaa !6
  br label %191

184:                                              ; preds = %175
  %185 = ptrtoint ptr %176 to i64
  %186 = and i64 %185, 1
  %187 = getelementptr inbounds i8, ptr %176, i64 %186
  %188 = load i16, ptr %177, align 1
  store i16 %188, ptr %187, align 2, !tbaa !9
  %189 = getelementptr inbounds i8, ptr %177, i64 2
  %190 = getelementptr inbounds i8, ptr %187, i64 2
  br label %191

191:                                              ; preds = %184, %180, %175
  %192 = phi ptr [ %190, %184 ], [ %183, %180 ], [ %176, %175 ]
  %193 = phi ptr [ %189, %184 ], [ %181, %180 ], [ %177, %175 ]
  %194 = getelementptr inbounds i8, ptr %178, i64 1
  br label %175, !llvm.loop !11

195:                                              ; preds = %175
  %196 = load i8, ptr %6, align 1, !tbaa !32
  %197 = zext i8 %196 to i32
  %198 = icmp ult i8 %196, 2
  br i1 %198, label %199, label %200

199:                                              ; preds = %195
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.8, i32 noundef %197) #9
  br label %465

200:                                              ; preds = %195
  %201 = load i8, ptr %58, align 1, !tbaa !34
  switch i8 %201, label %202 [
    i8 5, label %208
    i8 4, label %208
    i8 2, label %208
    i8 1, label %208
  ]

202:                                              ; preds = %200
  %203 = zext i8 %196 to i64
  %204 = getelementptr inbounds i8, ptr %172, i64 %203
  %205 = add nsw i32 %174, %197
  %206 = sub nsw i32 %173, %197
  %207 = icmp sgt i32 %206, 1
  br i1 %207, label %171, label %208, !llvm.loop !41

208:                                              ; preds = %202, %200, %200, %200, %200, %160
  %209 = phi i32 [ %168, %160 ], [ %205, %202 ], [ %174, %200 ], [ %174, %200 ], [ %174, %200 ], [ %174, %200 ]
  %210 = phi i32 [ %169, %160 ], [ %206, %202 ], [ %173, %200 ], [ %173, %200 ], [ %173, %200 ], [ %173, %200 ]
  %211 = phi ptr [ %167, %160 ], [ %204, %202 ], [ %172, %200 ], [ %172, %200 ], [ %172, %200 ], [ %172, %200 ]
  %212 = phi i1 [ false, %160 ], [ false, %202 ], [ true, %200 ], [ true, %200 ], [ true, %200 ], [ true, %200 ]
  %213 = ptrtoint ptr %211 to i64
  %214 = ptrtoint ptr %167 to i64
  %215 = sub i64 %213, %214
  %216 = trunc i64 %215 to i32
  %217 = icmp eq i32 %216, 0
  br i1 %217, label %224, label %218

218:                                              ; preds = %208
  %219 = shl i64 %215, 32
  %220 = ashr exact i64 %219, 32
  %221 = call ptr @malloc(i64 noundef %220) #10
  store ptr %221, ptr %161, align 8, !tbaa !42
  %222 = icmp eq ptr %221, null
  br i1 %222, label %465, label %223

223:                                              ; preds = %218
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %221, ptr noundef align 1 %167, i64 noundef %220, i1 noundef false) #9
  store i32 %216, ptr %162, align 8, !tbaa !43
  br label %224

224:                                              ; preds = %223, %208
  br i1 %212, label %225, label %249

225:                                              ; preds = %224, %241
  %226 = phi ptr [ %242, %241 ], [ %6, %224 ]
  %227 = phi ptr [ %243, %241 ], [ %211, %224 ]
  %228 = phi ptr [ %244, %241 ], [ @.str.5, %224 ]
  %229 = load i8, ptr %228, align 1, !tbaa !6
  switch i8 %229, label %241 [
    i8 0, label %245
    i8 98, label %230
    i8 119, label %234
  ]

230:                                              ; preds = %225
  %231 = getelementptr inbounds i8, ptr %227, i64 1
  %232 = load i8, ptr %227, align 1, !tbaa !6
  %233 = getelementptr inbounds i8, ptr %226, i64 1
  store i8 %232, ptr %226, align 1, !tbaa !6
  br label %241

234:                                              ; preds = %225
  %235 = ptrtoint ptr %226 to i64
  %236 = and i64 %235, 1
  %237 = getelementptr inbounds i8, ptr %226, i64 %236
  %238 = load i16, ptr %227, align 1
  store i16 %238, ptr %237, align 2, !tbaa !9
  %239 = getelementptr inbounds i8, ptr %227, i64 2
  %240 = getelementptr inbounds i8, ptr %237, i64 2
  br label %241

241:                                              ; preds = %234, %230, %225
  %242 = phi ptr [ %240, %234 ], [ %233, %230 ], [ %226, %225 ]
  %243 = phi ptr [ %239, %234 ], [ %231, %230 ], [ %227, %225 ]
  %244 = getelementptr inbounds i8, ptr %228, i64 1
  br label %225, !llvm.loop !11

245:                                              ; preds = %225
  %246 = load i8, ptr %58, align 1, !tbaa !34
  %247 = add i8 %246, -1
  %248 = icmp ult i8 %247, 2
  br i1 %248, label %467, label %249

249:                                              ; preds = %245, %224
  %250 = getelementptr inbounds i8, ptr %138, i64 4
  %251 = load i8, ptr %250, align 4, !tbaa !44
  %252 = icmp ugt i8 %251, 32
  br i1 %252, label %253, label %255

253:                                              ; preds = %249
  %254 = zext i8 %251 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.9, i32 noundef %254) #9
  br label %465

255:                                              ; preds = %249
  %256 = icmp eq i8 %251, 0
  br i1 %256, label %452, label %257

257:                                              ; preds = %255
  %258 = zext nneg i8 %251 to i64
  %259 = shl nuw nsw i64 %258, 5
  %260 = call ptr @malloc(i64 noundef %259) #10
  store ptr %260, ptr %163, align 8, !tbaa !45
  %261 = icmp eq ptr %260, null
  br i1 %261, label %465, label %262

262:                                              ; preds = %257
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %260, i8 noundef 0, i64 noundef %259, i1 noundef false) #9
  br label %263

263:                                              ; preds = %442, %262
  %264 = phi i64 [ 0, %262 ], [ %448, %442 ]
  %265 = phi ptr [ %211, %262 ], [ %445, %442 ]
  %266 = phi i32 [ %210, %262 ], [ %447, %442 ]
  %267 = phi i32 [ %209, %262 ], [ %446, %442 ]
  br label %268

268:                                              ; preds = %284, %263
  %269 = phi ptr [ %285, %284 ], [ %6, %263 ]
  %270 = phi ptr [ %286, %284 ], [ %265, %263 ]
  %271 = phi ptr [ %287, %284 ], [ @.str.5, %263 ]
  %272 = load i8, ptr %271, align 1, !tbaa !6
  switch i8 %272, label %284 [
    i8 0, label %288
    i8 98, label %273
    i8 119, label %277
  ]

273:                                              ; preds = %268
  %274 = getelementptr inbounds i8, ptr %270, i64 1
  %275 = load i8, ptr %270, align 1, !tbaa !6
  %276 = getelementptr inbounds i8, ptr %269, i64 1
  store i8 %275, ptr %269, align 1, !tbaa !6
  br label %284

277:                                              ; preds = %268
  %278 = ptrtoint ptr %269 to i64
  %279 = and i64 %278, 1
  %280 = getelementptr inbounds i8, ptr %269, i64 %279
  %281 = load i16, ptr %270, align 1
  store i16 %281, ptr %280, align 2, !tbaa !9
  %282 = getelementptr inbounds i8, ptr %270, i64 2
  %283 = getelementptr inbounds i8, ptr %280, i64 2
  br label %284

284:                                              ; preds = %277, %273, %268
  %285 = phi ptr [ %283, %277 ], [ %276, %273 ], [ %269, %268 ]
  %286 = phi ptr [ %282, %277 ], [ %274, %273 ], [ %270, %268 ]
  %287 = getelementptr inbounds i8, ptr %271, i64 1
  br label %268, !llvm.loop !11

288:                                              ; preds = %268
  %289 = load i8, ptr %6, align 1, !tbaa !32
  %290 = zext i8 %289 to i32
  %291 = icmp slt i32 %266, %290
  br i1 %291, label %292, label %293

292:                                              ; preds = %288
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.10) #9
  br label %465

293:                                              ; preds = %288
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %5) #9
  br label %294

294:                                              ; preds = %310, %293
  %295 = phi ptr [ %5, %293 ], [ %311, %310 ]
  %296 = phi ptr [ %265, %293 ], [ %312, %310 ]
  %297 = phi ptr [ @.str.5, %293 ], [ %313, %310 ]
  %298 = load i8, ptr %297, align 1, !tbaa !6
  switch i8 %298, label %310 [
    i8 0, label %314
    i8 98, label %299
    i8 119, label %303
  ]

299:                                              ; preds = %294
  %300 = getelementptr inbounds i8, ptr %296, i64 1
  %301 = load i8, ptr %296, align 1, !tbaa !6
  %302 = getelementptr inbounds i8, ptr %295, i64 1
  store i8 %301, ptr %295, align 1, !tbaa !6
  br label %310

303:                                              ; preds = %294
  %304 = ptrtoint ptr %295 to i64
  %305 = and i64 %304, 1
  %306 = getelementptr inbounds i8, ptr %295, i64 %305
  %307 = load i16, ptr %296, align 1
  store i16 %307, ptr %306, align 2, !tbaa !9
  %308 = getelementptr inbounds i8, ptr %296, i64 2
  %309 = getelementptr inbounds i8, ptr %306, i64 2
  br label %310

310:                                              ; preds = %303, %299, %294
  %311 = phi ptr [ %309, %303 ], [ %302, %299 ], [ %295, %294 ]
  %312 = phi ptr [ %308, %303 ], [ %300, %299 ], [ %296, %294 ]
  %313 = getelementptr inbounds i8, ptr %297, i64 1
  br label %294, !llvm.loop !11

314:                                              ; preds = %294
  %315 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %260, i64 %264
  %316 = load i8, ptr %5, align 1, !tbaa !32
  %317 = zext i8 %316 to i32
  %318 = icmp slt i32 %266, %317
  br i1 %318, label %319, label %320

319:                                              ; preds = %314
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.10) #9
  br label %440

320:                                              ; preds = %314
  %321 = load i8, ptr %59, align 1, !tbaa !34
  %322 = icmp eq i8 %321, 5
  br i1 %322, label %325, label %323

323:                                              ; preds = %320
  %324 = zext i8 %321 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.11, i32 noundef %324, i32 noundef 5) #9
  br label %442

325:                                              ; preds = %320
  %326 = icmp ugt i8 %316, 8
  br i1 %326, label %327, label %350

327:                                              ; preds = %325, %346
  %328 = phi ptr [ %347, %346 ], [ %315, %325 ]
  %329 = phi ptr [ %348, %346 ], [ %265, %325 ]
  %330 = phi ptr [ %349, %346 ], [ @.str.12, %325 ]
  %331 = load i8, ptr %330, align 1, !tbaa !6
  switch i8 %331, label %346 [
    i8 0, label %375
    i8 98, label %332
    i8 119, label %336
  ]

332:                                              ; preds = %327
  %333 = getelementptr inbounds i8, ptr %329, i64 1
  %334 = load i8, ptr %329, align 1, !tbaa !6
  %335 = getelementptr inbounds i8, ptr %328, i64 1
  store i8 %334, ptr %328, align 1, !tbaa !6
  br label %346

336:                                              ; preds = %327
  %337 = ptrtoint ptr %328 to i64
  %338 = and i64 %337, 1
  %339 = getelementptr inbounds i8, ptr %328, i64 %338
  %340 = load i16, ptr %329, align 1
  br i1 %8, label %342, label %341

341:                                              ; preds = %336
  store i16 %340, ptr %339, align 1
  br label %343

342:                                              ; preds = %336
  store i16 %340, ptr %339, align 2, !tbaa !9
  br label %343

343:                                              ; preds = %342, %341
  %344 = getelementptr inbounds i8, ptr %329, i64 2
  %345 = getelementptr inbounds i8, ptr %339, i64 2
  br label %346

346:                                              ; preds = %343, %332, %327
  %347 = phi ptr [ %345, %343 ], [ %335, %332 ], [ %328, %327 ]
  %348 = phi ptr [ %344, %343 ], [ %333, %332 ], [ %329, %327 ]
  %349 = getelementptr inbounds i8, ptr %330, i64 1
  br label %327, !llvm.loop !11

350:                                              ; preds = %325
  %351 = icmp ugt i8 %316, 6
  br i1 %351, label %352, label %375

352:                                              ; preds = %350, %371
  %353 = phi ptr [ %372, %371 ], [ %315, %350 ]
  %354 = phi ptr [ %373, %371 ], [ %265, %350 ]
  %355 = phi ptr [ %374, %371 ], [ @.str.13, %350 ]
  %356 = load i8, ptr %355, align 1, !tbaa !6
  switch i8 %356, label %371 [
    i8 0, label %375
    i8 98, label %357
    i8 119, label %361
  ]

357:                                              ; preds = %352
  %358 = getelementptr inbounds i8, ptr %354, i64 1
  %359 = load i8, ptr %354, align 1, !tbaa !6
  %360 = getelementptr inbounds i8, ptr %353, i64 1
  store i8 %359, ptr %353, align 1, !tbaa !6
  br label %371

361:                                              ; preds = %352
  %362 = ptrtoint ptr %353 to i64
  %363 = and i64 %362, 1
  %364 = getelementptr inbounds i8, ptr %353, i64 %363
  %365 = load i16, ptr %354, align 1
  br i1 %8, label %367, label %366

366:                                              ; preds = %361
  store i16 %365, ptr %364, align 1
  br label %368

367:                                              ; preds = %361
  store i16 %365, ptr %364, align 2, !tbaa !9
  br label %368

368:                                              ; preds = %367, %366
  %369 = getelementptr inbounds i8, ptr %354, i64 2
  %370 = getelementptr inbounds i8, ptr %364, i64 2
  br label %371

371:                                              ; preds = %368, %357, %352
  %372 = phi ptr [ %370, %368 ], [ %360, %357 ], [ %353, %352 ]
  %373 = phi ptr [ %369, %368 ], [ %358, %357 ], [ %354, %352 ]
  %374 = getelementptr inbounds i8, ptr %355, i64 1
  br label %352, !llvm.loop !11

375:                                              ; preds = %352, %327, %350
  %376 = load i8, ptr %5, align 1, !tbaa !32
  %377 = zext i8 %376 to i32
  %378 = zext i8 %376 to i64
  %379 = getelementptr inbounds i8, ptr %265, i64 %378
  %380 = sub nsw i32 %266, %377
  %381 = icmp sgt i32 %380, 1
  br i1 %381, label %382, label %419

382:                                              ; preds = %375, %413
  %383 = phi i32 [ %417, %413 ], [ %377, %375 ]
  %384 = phi ptr [ %415, %413 ], [ %379, %375 ]
  %385 = phi i32 [ %416, %413 ], [ %380, %375 ]
  br label %386

386:                                              ; preds = %402, %382
  %387 = phi ptr [ %403, %402 ], [ %5, %382 ]
  %388 = phi ptr [ %404, %402 ], [ %384, %382 ]
  %389 = phi ptr [ %405, %402 ], [ @.str.5, %382 ]
  %390 = load i8, ptr %389, align 1, !tbaa !6
  switch i8 %390, label %402 [
    i8 0, label %406
    i8 98, label %391
    i8 119, label %395
  ]

391:                                              ; preds = %386
  %392 = getelementptr inbounds i8, ptr %388, i64 1
  %393 = load i8, ptr %388, align 1, !tbaa !6
  %394 = getelementptr inbounds i8, ptr %387, i64 1
  store i8 %393, ptr %387, align 1, !tbaa !6
  br label %402

395:                                              ; preds = %386
  %396 = ptrtoint ptr %387 to i64
  %397 = and i64 %396, 1
  %398 = getelementptr inbounds i8, ptr %387, i64 %397
  %399 = load i16, ptr %388, align 1
  store i16 %399, ptr %398, align 2, !tbaa !9
  %400 = getelementptr inbounds i8, ptr %388, i64 2
  %401 = getelementptr inbounds i8, ptr %398, i64 2
  br label %402

402:                                              ; preds = %395, %391, %386
  %403 = phi ptr [ %401, %395 ], [ %394, %391 ], [ %387, %386 ]
  %404 = phi ptr [ %400, %395 ], [ %392, %391 ], [ %388, %386 ]
  %405 = getelementptr inbounds i8, ptr %389, i64 1
  br label %386, !llvm.loop !11

406:                                              ; preds = %386
  %407 = load i8, ptr %5, align 1, !tbaa !32
  %408 = zext i8 %407 to i32
  %409 = icmp ult i8 %407, 2
  br i1 %409, label %410, label %411

410:                                              ; preds = %406
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.14, i32 noundef %408) #9
  br label %440

411:                                              ; preds = %406
  %412 = load i8, ptr %59, align 1, !tbaa !34
  switch i8 %412, label %413 [
    i8 5, label %419
    i8 4, label %419
    i8 2, label %419
    i8 1, label %419
  ]

413:                                              ; preds = %411
  %414 = zext i8 %407 to i64
  %415 = getelementptr inbounds i8, ptr %384, i64 %414
  %416 = sub nsw i32 %385, %408
  %417 = add nuw nsw i32 %383, %408
  %418 = icmp sgt i32 %416, 1
  br i1 %418, label %382, label %419, !llvm.loop !46

419:                                              ; preds = %413, %411, %411, %411, %411, %375
  %420 = phi ptr [ %379, %375 ], [ %384, %411 ], [ %384, %411 ], [ %384, %411 ], [ %384, %411 ], [ %415, %413 ]
  %421 = phi i32 [ %377, %375 ], [ %383, %411 ], [ %383, %411 ], [ %383, %411 ], [ %383, %411 ], [ %417, %413 ]
  %422 = ptrtoint ptr %420 to i64
  %423 = ptrtoint ptr %379 to i64
  %424 = sub i64 %422, %423
  %425 = trunc i64 %424 to i32
  %426 = icmp eq i32 %425, 0
  br i1 %426, label %427, label %430

427:                                              ; preds = %419
  %428 = getelementptr inbounds i8, ptr %315, i64 16
  store ptr null, ptr %428, align 8, !tbaa !47
  %429 = getelementptr inbounds i8, ptr %315, i64 24
  store i32 0, ptr %429, align 8, !tbaa !49
  br label %442

430:                                              ; preds = %419
  %431 = shl i64 %424, 32
  %432 = ashr exact i64 %431, 32
  %433 = call ptr @malloc(i64 noundef %432) #10
  %434 = getelementptr inbounds i8, ptr %315, i64 16
  store ptr %433, ptr %434, align 8, !tbaa !47
  %435 = icmp eq ptr %433, null
  br i1 %435, label %436, label %438

436:                                              ; preds = %430
  %437 = getelementptr inbounds i8, ptr %315, i64 24
  store i32 0, ptr %437, align 8, !tbaa !49
  br label %440

438:                                              ; preds = %430
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %433, ptr noundef align 1 %379, i64 noundef %432, i1 noundef false) #9
  %439 = getelementptr inbounds i8, ptr %315, i64 24
  store i32 %425, ptr %439, align 8, !tbaa !49
  br label %442

440:                                              ; preds = %436, %410, %319
  %441 = phi i32 [ -11, %436 ], [ -1, %410 ], [ -1, %319 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %5) #9
  br label %465

442:                                              ; preds = %438, %427, %323
  %443 = phi i32 [ 0, %323 ], [ %421, %438 ], [ %421, %427 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %5) #9
  %444 = zext nneg i32 %443 to i64
  %445 = getelementptr inbounds i8, ptr %265, i64 %444
  %446 = add nsw i32 %443, %267
  %447 = sub nsw i32 %266, %443
  %448 = add nuw nsw i64 %264, 1
  %449 = load i8, ptr %250, align 4, !tbaa !44
  %450 = zext i8 %449 to i64
  %451 = icmp ult i64 %448, %450
  br i1 %451, label %263, label %452, !llvm.loop !50

452:                                              ; preds = %442, %255
  %453 = phi i32 [ %209, %255 ], [ %446, %442 ]
  %454 = phi i32 [ %210, %255 ], [ %447, %442 ]
  %455 = phi ptr [ %211, %255 ], [ %445, %442 ]
  %456 = icmp slt i32 %454, 9
  br i1 %456, label %467, label %457

457:                                              ; preds = %452
  %458 = getelementptr inbounds i8, ptr %455, i64 1
  %459 = load i8, ptr %458, align 1, !tbaa !51
  %460 = icmp eq i8 %459, 4
  br i1 %460, label %461, label %467

461:                                              ; preds = %457
  %462 = getelementptr inbounds i8, ptr %455, i64 3
  %463 = load i8, ptr %462, align 1, !tbaa !52
  %464 = icmp eq i8 %463, 0
  br i1 %464, label %467, label %122

465:                                              ; preds = %127, %218, %257, %199, %253, %292, %440
  %466 = phi i32 [ -1, %253 ], [ -1, %199 ], [ %441, %440 ], [ -1, %292 ], [ -11, %257 ], [ -11, %218 ], [ -11, %127 ]
  call fastcc void @clear_interface(ptr noundef nonnull %120)
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %6) #9
  br label %478

467:                                              ; preds = %122, %245, %452, %457, %461
  %468 = phi i32 [ %453, %461 ], [ %209, %245 ], [ %453, %457 ], [ %453, %452 ], [ %123, %122 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %6) #9
  %469 = icmp slt i32 %468, 0
  br i1 %469, label %478, label %470

470:                                              ; preds = %467
  %471 = zext nneg i32 %468 to i64
  %472 = getelementptr inbounds i8, ptr %104, i64 %471
  %473 = sub nsw i32 %103, %468
  %474 = add nuw nsw i64 %61, 1
  %475 = load i8, ptr %36, align 4, !tbaa !27
  %476 = zext i8 %475 to i64
  %477 = icmp ult i64 %474, %476
  br i1 %477, label %60, label %501, !llvm.loop !53

478:                                              ; preds = %113, %467, %94, %465
  %479 = phi i32 [ %466, %465 ], [ -1, %94 ], [ -11, %113 ], [ %468, %467 ]
  %480 = load ptr, ptr %45, align 8, !tbaa !28
  %481 = icmp eq ptr %480, null
  br i1 %481, label %497, label %482

482:                                              ; preds = %478
  %483 = load i8, ptr %36, align 4, !tbaa !27
  %484 = icmp eq i8 %483, 0
  br i1 %484, label %495, label %485

485:                                              ; preds = %482, %485
  %486 = phi i64 [ %489, %485 ], [ 0, %482 ]
  %487 = load ptr, ptr %45, align 8, !tbaa !28
  %488 = getelementptr inbounds %struct.libusb_interface, ptr %487, i64 %486
  call fastcc void @clear_interface(ptr noundef %488)
  %489 = add nuw nsw i64 %486, 1
  %490 = load i8, ptr %36, align 4, !tbaa !27
  %491 = zext i8 %490 to i64
  %492 = icmp ult i64 %489, %491
  br i1 %492, label %485, label %493, !llvm.loop !54

493:                                              ; preds = %485
  %494 = load ptr, ptr %45, align 8, !tbaa !28
  br label %495

495:                                              ; preds = %493, %482
  %496 = phi ptr [ %494, %493 ], [ %480, %482 ]
  call void @free(ptr noundef %496)
  br label %497

497:                                              ; preds = %495, %478
  %498 = load ptr, ptr %51, align 8, !tbaa !30
  %499 = icmp eq ptr %498, null
  br i1 %499, label %501, label %500

500:                                              ; preds = %497
  call void @free(ptr noundef nonnull %498)
  br label %501

501:                                              ; preds = %470, %47, %500, %497, %41, %39
  %502 = phi i32 [ -1, %39 ], [ -11, %41 ], [ %479, %497 ], [ %479, %500 ], [ %50, %47 ], [ %473, %470 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %7) #9
  ret i32 %502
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
  %7 = load i8, ptr %6, align 2, !tbaa !55
  %8 = icmp ugt i8 %7, %1
  br i1 %8, label %9, label %71

9:                                                ; preds = %3
  %10 = tail call dereferenceable_or_null(40) ptr @malloc(i64 noundef 40) #10
  %11 = icmp eq ptr %10, null
  br i1 %11, label %71, label %12

12:                                               ; preds = %9
  %13 = load ptr, ptr @usbi_backend, align 8, !tbaa !15
  %14 = getelementptr inbounds i8, ptr %13, i64 64
  %15 = load ptr, ptr %14, align 8, !tbaa !56
  %16 = call i32 %15(ptr noundef nonnull %0, i8 noundef zeroext %1, ptr noundef nonnull %4, i64 noundef 8, ptr noundef nonnull %5) #9
  %17 = icmp slt i32 %16, 0
  br i1 %17, label %67, label %18

18:                                               ; preds = %12
  %19 = load i32, ptr %5, align 4, !tbaa !13
  %20 = icmp eq i32 %19, 0
  br label %21

21:                                               ; preds = %40, %18
  %22 = phi ptr [ %10, %18 ], [ %41, %40 ]
  %23 = phi ptr [ %4, %18 ], [ %42, %40 ]
  %24 = phi ptr [ @.str, %18 ], [ %43, %40 ]
  %25 = load i8, ptr %24, align 1, !tbaa !6
  switch i8 %25, label %40 [
    i8 0, label %44
    i8 98, label %26
    i8 119, label %30
  ]

26:                                               ; preds = %21
  %27 = getelementptr inbounds i8, ptr %23, i64 1
  %28 = load i8, ptr %23, align 1, !tbaa !6
  %29 = getelementptr inbounds i8, ptr %22, i64 1
  store i8 %28, ptr %22, align 1, !tbaa !6
  br label %40

30:                                               ; preds = %21
  %31 = ptrtoint ptr %22 to i64
  %32 = and i64 %31, 1
  %33 = getelementptr inbounds i8, ptr %22, i64 %32
  %34 = load i16, ptr %23, align 1
  br i1 %20, label %36, label %35

35:                                               ; preds = %30
  store i16 %34, ptr %33, align 1
  br label %37

36:                                               ; preds = %30
  store i16 %34, ptr %33, align 2, !tbaa !9
  br label %37

37:                                               ; preds = %36, %35
  %38 = getelementptr inbounds i8, ptr %23, i64 2
  %39 = getelementptr inbounds i8, ptr %33, i64 2
  br label %40

40:                                               ; preds = %37, %26, %21
  %41 = phi ptr [ %39, %37 ], [ %29, %26 ], [ %22, %21 ]
  %42 = phi ptr [ %38, %37 ], [ %27, %26 ], [ %23, %21 ]
  %43 = getelementptr inbounds i8, ptr %24, i64 1
  br label %21, !llvm.loop !11

44:                                               ; preds = %21
  %45 = getelementptr inbounds i8, ptr %10, i64 2
  %46 = load i16, ptr %45, align 2, !tbaa !21
  %47 = zext i16 %46 to i64
  %48 = call ptr @malloc(i64 noundef %47) #10
  %49 = icmp eq ptr %48, null
  br i1 %49, label %67, label %50

50:                                               ; preds = %44
  store i32 0, ptr %5, align 4, !tbaa !13
  %51 = load ptr, ptr %14, align 8, !tbaa !56
  %52 = call i32 %51(ptr noundef %0, i8 noundef zeroext %1, ptr noundef nonnull %48, i64 noundef %47, ptr noundef nonnull %5) #9
  %53 = icmp slt i32 %52, 0
  br i1 %53, label %69, label %54

54:                                               ; preds = %50
  %55 = getelementptr inbounds i8, ptr %0, i64 72
  %56 = load ptr, ptr %55, align 8, !tbaa !23
  %57 = load i32, ptr %5, align 4, !tbaa !13
  %58 = call fastcc i32 @parse_configuration(ptr noundef %56, ptr noundef nonnull %10, ptr noundef nonnull %48, i32 noundef %57)
  %59 = icmp slt i32 %58, 0
  br i1 %59, label %60, label %62

60:                                               ; preds = %54
  %61 = load ptr, ptr %55, align 8, !tbaa !23
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %61, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_config_descriptor, ptr noundef nonnull @.str.1, i32 noundef %58) #9
  br label %69

62:                                               ; preds = %54
  %63 = icmp eq i32 %58, 0
  br i1 %63, label %66, label %64

64:                                               ; preds = %62
  %65 = load ptr, ptr %55, align 8, !tbaa !23
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %65, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_get_config_descriptor, ptr noundef nonnull @.str.2) #9
  br label %66

66:                                               ; preds = %62, %64
  call void @free(ptr noundef nonnull %48)
  store ptr %10, ptr %2, align 8, !tbaa !15
  br label %71

67:                                               ; preds = %12, %44
  %68 = phi i32 [ -11, %44 ], [ %16, %12 ]
  call void @free(ptr noundef nonnull %10)
  br label %71

69:                                               ; preds = %60, %50
  %70 = phi i32 [ %52, %50 ], [ %58, %60 ]
  call void @free(ptr noundef nonnull %10)
  call void @free(ptr noundef nonnull %48)
  br label %71

71:                                               ; preds = %67, %69, %9, %3, %66
  %72 = phi i32 [ 0, %66 ], [ -5, %3 ], [ -11, %9 ], [ %70, %69 ], [ %68, %67 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #9
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %4) #9
  ret i32 %72
}

; Function Attrs: nounwind uwtable
define hidden i32 @usbi_get_config_index_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2) local_unnamed_addr #2 {
  %4 = alloca [6 x i8], align 1
  %5 = alloca i32, align 4
  %6 = getelementptr inbounds i8, ptr %0, i64 82
  %7 = load i8, ptr %6, align 2, !tbaa !55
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
  %15 = load ptr, ptr %11, align 8, !tbaa !56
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
  %27 = load i8, ptr %6, align 2, !tbaa !55
  %28 = icmp ult i8 %26, %27
  br i1 %28, label %13, label %29, !llvm.loop !57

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
  %7 = load i8, ptr %6, align 2, !tbaa !55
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
  %15 = load ptr, ptr %11, align 8, !tbaa !56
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
  %24 = load i8, ptr %6, align 2, !tbaa !55
  %25 = icmp ult i8 %23, %24
  br i1 %25, label %13, label %28, !llvm.loop !57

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
  %5 = load ptr, ptr %4, align 8, !tbaa !28
  %6 = icmp eq ptr %5, null
  br i1 %6, label %23, label %7

7:                                                ; preds = %3
  %8 = getelementptr inbounds i8, ptr %0, i64 4
  %9 = load i8, ptr %8, align 4, !tbaa !27
  %10 = icmp eq i8 %9, 0
  br i1 %10, label %21, label %11

11:                                               ; preds = %7, %11
  %12 = phi i64 [ %15, %11 ], [ 0, %7 ]
  %13 = load ptr, ptr %4, align 8, !tbaa !28
  %14 = getelementptr inbounds %struct.libusb_interface, ptr %13, i64 %12
  tail call fastcc void @clear_interface(ptr noundef %14)
  %15 = add nuw nsw i64 %12, 1
  %16 = load i8, ptr %8, align 4, !tbaa !27
  %17 = zext i8 %16 to i64
  %18 = icmp ult i64 %15, %17
  br i1 %18, label %11, label %19, !llvm.loop !54

19:                                               ; preds = %11
  %20 = load ptr, ptr %4, align 8, !tbaa !28
  br label %21

21:                                               ; preds = %19, %7
  %22 = phi ptr [ %20, %19 ], [ %5, %7 ]
  tail call void @free(ptr noundef %22)
  br label %23

23:                                               ; preds = %21, %3
  %24 = getelementptr inbounds i8, ptr %0, i64 24
  %25 = load ptr, ptr %24, align 8, !tbaa !30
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
  br i1 %52, label %35, label %53, !llvm.loop !58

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
  %2 = load ptr, ptr %0, align 8, !tbaa !38
  %3 = icmp eq ptr %2, null
  br i1 %3, label %51, label %4

4:                                                ; preds = %1
  %5 = getelementptr inbounds i8, ptr %0, i64 8
  %6 = load i32, ptr %5, align 8, !tbaa !36
  %7 = icmp sgt i32 %6, 0
  br i1 %7, label %8, label %49

8:                                                ; preds = %4, %42
  %9 = phi i64 [ %43, %42 ], [ 0, %4 ]
  %10 = load ptr, ptr %0, align 8, !tbaa !38
  %11 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %10, i64 %9
  %12 = getelementptr inbounds i8, ptr %11, i64 24
  %13 = load ptr, ptr %12, align 8, !tbaa !42
  %14 = icmp eq ptr %13, null
  br i1 %14, label %16, label %15

15:                                               ; preds = %8
  tail call void @free(ptr noundef nonnull %13)
  br label %16

16:                                               ; preds = %15, %8
  %17 = getelementptr inbounds i8, ptr %11, i64 16
  %18 = load ptr, ptr %17, align 8, !tbaa !45
  %19 = icmp eq ptr %18, null
  br i1 %19, label %42, label %20

20:                                               ; preds = %16
  %21 = getelementptr inbounds i8, ptr %11, i64 4
  %22 = load i8, ptr %21, align 4, !tbaa !44
  %23 = icmp eq i8 %22, 0
  br i1 %23, label %40, label %24

24:                                               ; preds = %20, %33
  %25 = phi i8 [ %34, %33 ], [ %22, %20 ]
  %26 = phi i64 [ %35, %33 ], [ 0, %20 ]
  %27 = load ptr, ptr %17, align 8, !tbaa !45
  %28 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %27, i64 %26, i32 8
  %29 = load ptr, ptr %28, align 8, !tbaa !47
  %30 = icmp eq ptr %29, null
  br i1 %30, label %33, label %31

31:                                               ; preds = %24
  tail call void @free(ptr noundef nonnull %29)
  %32 = load i8, ptr %21, align 4, !tbaa !44
  br label %33

33:                                               ; preds = %24, %31
  %34 = phi i8 [ %25, %24 ], [ %32, %31 ]
  %35 = add nuw nsw i64 %26, 1
  %36 = zext i8 %34 to i64
  %37 = icmp ult i64 %35, %36
  br i1 %37, label %24, label %38, !llvm.loop !59

38:                                               ; preds = %33
  %39 = load ptr, ptr %17, align 8, !tbaa !45
  br label %40

40:                                               ; preds = %38, %20
  %41 = phi ptr [ %39, %38 ], [ %18, %20 ]
  tail call void @free(ptr noundef %41)
  br label %42

42:                                               ; preds = %40, %16
  %43 = add nuw nsw i64 %9, 1
  %44 = load i32, ptr %5, align 8, !tbaa !36
  %45 = sext i32 %44 to i64
  %46 = icmp slt i64 %43, %45
  br i1 %46, label %8, label %47, !llvm.loop !60

47:                                               ; preds = %42
  %48 = load ptr, ptr %0, align 8, !tbaa !38
  br label %49

49:                                               ; preds = %47, %4
  %50 = phi ptr [ %48, %47 ], [ %2, %4 ]
  tail call void @free(ptr noundef %50)
  store ptr null, ptr %0, align 8, !tbaa !38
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
!16 = !{!"any pointer", !7, i64 0}
!17 = !{!18, !16, i64 48}
!18 = !{!"usbi_os_backend", !16, i64 0, !16, i64 8, !16, i64 16, !16, i64 24, !16, i64 32, !16, i64 40, !16, i64 48, !16, i64 56, !16, i64 64, !16, i64 72, !16, i64 80, !16, i64 88, !16, i64 96, !16, i64 104, !16, i64 112, !16, i64 120, !16, i64 128, !16, i64 136, !16, i64 144, !16, i64 152, !16, i64 160, !16, i64 168, !16, i64 176, !16, i64 184, !16, i64 192, !19, i64 200, !19, i64 208, !19, i64 216, !19, i64 224}
!19 = !{!"long", !7, i64 0}
!20 = !{!18, !16, i64 56}
!21 = !{!22, !10, i64 2}
!22 = !{!"libusb_config_descriptor", !7, i64 0, !7, i64 1, !10, i64 2, !7, i64 4, !7, i64 5, !7, i64 6, !7, i64 7, !7, i64 8, !16, i64 16, !16, i64 24, !14, i64 32}
!23 = !{!24, !16, i64 72}
!24 = !{!"libusb_device", !25, i64 0, !14, i64 64, !16, i64 72, !7, i64 80, !7, i64 81, !7, i64 82, !14, i64 84, !26, i64 88, !19, i64 104, !7, i64 112}
!25 = !{!"_opaque_pthread_mutex_t", !19, i64 0, !7, i64 8}
!26 = !{!"list_head", !16, i64 0, !16, i64 8}
!27 = !{!22, !7, i64 4}
!28 = !{!22, !16, i64 16}
!29 = !{!22, !7, i64 0}
!30 = !{!22, !16, i64 24}
!31 = !{!22, !14, i64 32}
!32 = !{!33, !7, i64 0}
!33 = !{!"usb_descriptor_header", !7, i64 0, !7, i64 1}
!34 = !{!33, !7, i64 1}
!35 = distinct !{!35, !12}
!36 = !{!37, !14, i64 8}
!37 = !{!"libusb_interface", !16, i64 0, !14, i64 8}
!38 = !{!37, !16, i64 0}
!39 = !{!40, !7, i64 0}
!40 = !{!"libusb_interface_descriptor", !7, i64 0, !7, i64 1, !7, i64 2, !7, i64 3, !7, i64 4, !7, i64 5, !7, i64 6, !7, i64 7, !7, i64 8, !16, i64 16, !16, i64 24, !14, i64 32}
!41 = distinct !{!41, !12}
!42 = !{!40, !16, i64 24}
!43 = !{!40, !14, i64 32}
!44 = !{!40, !7, i64 4}
!45 = !{!40, !16, i64 16}
!46 = distinct !{!46, !12}
!47 = !{!48, !16, i64 16}
!48 = !{!"libusb_endpoint_descriptor", !7, i64 0, !7, i64 1, !7, i64 2, !7, i64 3, !10, i64 4, !7, i64 6, !7, i64 7, !7, i64 8, !16, i64 16, !14, i64 24}
!49 = !{!48, !14, i64 24}
!50 = distinct !{!50, !12}
!51 = !{!40, !7, i64 1}
!52 = !{!40, !7, i64 3}
!53 = distinct !{!53, !12}
!54 = distinct !{!54, !12}
!55 = !{!24, !7, i64 82}
!56 = !{!18, !16, i64 64}
!57 = distinct !{!57, !12}
!58 = distinct !{!58, !12}
!59 = distinct !{!59, !12}
!60 = distinct !{!60, !12}
