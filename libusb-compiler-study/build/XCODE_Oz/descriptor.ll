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

; Function Attrs: minsize nofree nounwind optsize memory(readwrite, inaccessiblemem: none) uwtable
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

; Function Attrs: minsize nounwind optsize uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_device_descriptor(ptr noundef %0, ptr noundef %1) local_unnamed_addr #2 {
  %3 = alloca [18 x i8], align 16
  %4 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(i64 18, ptr nonnull %3) #10
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %4) #10
  store i32 0, ptr %4, align 4, !tbaa !13
  %5 = load ptr, ptr @usbi_backend, align 8, !tbaa !15
  %6 = getelementptr inbounds i8, ptr %5, i64 48
  %7 = load ptr, ptr %6, align 8, !tbaa !17
  %8 = call i32 %7(ptr noundef %0, ptr noundef nonnull %3, ptr noundef nonnull %4) #11
  %9 = icmp slt i32 %8, 0
  br i1 %9, label %11, label %10

10:                                               ; preds = %2
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(18) %1, ptr noundef nonnull align 16 dereferenceable(18) %3, i64 noundef 18, i1 noundef false) #11
  br label %11

11:                                               ; preds = %10, %2
  %12 = phi i32 [ %8, %2 ], [ 0, %10 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %4) #10
  call void @llvm.lifetime.end.p0(i64 18, ptr nonnull %3) #10
  ret i32 %12
}

; Function Attrs: minsize nounwind optsize uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_active_config_descriptor(ptr noundef %0, ptr nocapture noundef writeonly %1) local_unnamed_addr #2 {
  %3 = alloca [8 x i8], align 1
  %4 = alloca i32, align 4
  %5 = tail call dereferenceable_or_null(40) ptr @malloc(i64 noundef 40) #12
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %3) #10
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %4) #10
  store i32 0, ptr %4, align 4, !tbaa !13
  %6 = icmp eq ptr %5, null
  br i1 %6, label %41, label %7

7:                                                ; preds = %2
  %8 = load ptr, ptr @usbi_backend, align 8, !tbaa !15
  %9 = getelementptr inbounds i8, ptr %8, i64 56
  %10 = load ptr, ptr %9, align 8, !tbaa !20
  %11 = call i32 %10(ptr noundef %0, ptr noundef nonnull %3, i64 noundef 8, ptr noundef nonnull %4) #11
  %12 = icmp slt i32 %11, 0
  br i1 %12, label %38, label %13

13:                                               ; preds = %7
  %14 = load i32, ptr %4, align 4, !tbaa !13
  %15 = call i32 @usbi_parse_descriptor(ptr noundef nonnull %3, ptr noundef nonnull @.str, ptr noundef nonnull %5, i32 noundef %14) #13
  %16 = getelementptr inbounds i8, ptr %5, i64 2
  %17 = load i16, ptr %16, align 2, !tbaa !21
  %18 = zext i16 %17 to i64
  %19 = call ptr @malloc(i64 noundef %18) #12
  %20 = icmp eq ptr %19, null
  br i1 %20, label %38, label %21

21:                                               ; preds = %13
  %22 = load ptr, ptr %9, align 8, !tbaa !20
  %23 = call i32 %22(ptr noundef %0, ptr noundef nonnull %19, i64 noundef %18, ptr noundef nonnull %4) #11
  %24 = icmp slt i32 %23, 0
  br i1 %24, label %38, label %25

25:                                               ; preds = %21
  %26 = getelementptr inbounds i8, ptr %0, i64 72
  %27 = load ptr, ptr %26, align 8, !tbaa !23
  %28 = load i32, ptr %4, align 4, !tbaa !13
  %29 = call fastcc i32 @parse_configuration(ptr noundef %27, ptr noundef nonnull %5, ptr noundef nonnull %19, i32 noundef %28) #13
  %30 = icmp slt i32 %29, 0
  br i1 %30, label %31, label %33

31:                                               ; preds = %25
  %32 = load ptr, ptr %26, align 8, !tbaa !23
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %32, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_active_config_descriptor, ptr noundef nonnull @.str.1, i32 noundef %29) #11
  br label %38

33:                                               ; preds = %25
  %34 = icmp eq i32 %29, 0
  br i1 %34, label %37, label %35

35:                                               ; preds = %33
  %36 = load ptr, ptr %26, align 8, !tbaa !23
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %36, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_get_active_config_descriptor, ptr noundef nonnull @.str.2) #11
  br label %37

37:                                               ; preds = %33, %35
  call void @free(ptr noundef nonnull %19) #13
  store ptr %5, ptr %1, align 8, !tbaa !15
  br label %41

38:                                               ; preds = %13, %21, %7, %31
  %39 = phi ptr [ null, %7 ], [ %19, %21 ], [ %19, %31 ], [ null, %13 ]
  %40 = phi i32 [ %11, %7 ], [ %23, %21 ], [ %29, %31 ], [ -11, %13 ]
  call void @free(ptr noundef nonnull %5) #13
  call void @free(ptr noundef %39) #13
  br label %41

41:                                               ; preds = %2, %38, %37
  %42 = phi i32 [ %40, %38 ], [ 0, %37 ], [ -11, %2 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %4) #10
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3) #10
  ret i32 %42
}

; Function Attrs: minsize mustprogress nofree nounwind optsize willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #3

; Function Attrs: minsize nounwind optsize uwtable
define internal fastcc i32 @parse_configuration(ptr noundef %0, ptr noundef %1, ptr noundef %2, i32 noundef %3) unnamed_addr #2 {
  %5 = alloca %struct.usb_descriptor_header, align 1
  %6 = alloca %struct.usb_descriptor_header, align 1
  %7 = alloca %struct.usb_descriptor_header, align 1
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %7) #10
  %8 = tail call i32 @usbi_parse_descriptor(ptr noundef %2, ptr noundef nonnull @.str.3, ptr noundef %1, i32 noundef %3) #13
  %9 = getelementptr inbounds i8, ptr %1, i64 2
  %10 = load i16, ptr %9, align 2, !tbaa !21
  %11 = zext i16 %10 to i32
  %12 = getelementptr inbounds i8, ptr %1, i64 4
  %13 = load i8, ptr %12, align 4, !tbaa !27
  %14 = icmp ugt i8 %13, 32
  br i1 %14, label %15, label %17

15:                                               ; preds = %4
  %16 = zext i8 %13 to i32
  tail call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_configuration, ptr noundef nonnull @.str.4, i32 noundef %16) #11
  br label %269

17:                                               ; preds = %4
  %18 = zext nneg i8 %13 to i64
  %19 = shl nuw nsw i64 %18, 4
  %20 = tail call ptr @malloc(i64 noundef %19) #12
  %21 = getelementptr inbounds i8, ptr %1, i64 16
  store ptr %20, ptr %21, align 8, !tbaa !28
  %22 = icmp eq ptr %20, null
  br i1 %22, label %269, label %23

23:                                               ; preds = %17
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %20, i8 noundef 0, i64 noundef %19, i1 noundef false) #11
  %24 = load i8, ptr %1, align 8, !tbaa !29
  %25 = zext i8 %24 to i32
  %26 = zext i8 %24 to i64
  %27 = getelementptr inbounds i8, ptr %2, i64 %26
  %28 = sub nsw i32 %11, %25
  %29 = getelementptr inbounds i8, ptr %1, i64 24
  store ptr null, ptr %29, align 8, !tbaa !30
  %30 = getelementptr inbounds i8, ptr %1, i64 32
  store i32 0, ptr %30, align 8, !tbaa !31
  %31 = getelementptr inbounds i8, ptr %7, i64 1
  %32 = getelementptr inbounds i8, ptr %6, i64 1
  %33 = getelementptr inbounds i8, ptr %5, i64 1
  br label %34

34:                                               ; preds = %261, %23
  %35 = phi i8 [ %266, %261 ], [ %13, %23 ]
  %36 = phi i64 [ %265, %261 ], [ 0, %23 ]
  %37 = phi i32 [ %264, %261 ], [ %28, %23 ]
  %38 = phi ptr [ %263, %261 ], [ %27, %23 ]
  %39 = zext i8 %35 to i64
  %40 = icmp ult i64 %36, %39
  br i1 %40, label %41, label %269

41:                                               ; preds = %34, %55
  %42 = phi i32 [ %58, %55 ], [ %37, %34 ]
  %43 = phi ptr [ %57, %55 ], [ %38, %34 ]
  %44 = icmp sgt i32 %42, 1
  br i1 %44, label %45, label %59

45:                                               ; preds = %41
  %46 = call i32 @usbi_parse_descriptor(ptr noundef %43, ptr noundef nonnull @.str.5, ptr noundef nonnull %7, i32 noundef 0) #13
  %47 = load i8, ptr %7, align 1, !tbaa !32
  %48 = zext i8 %47 to i32
  %49 = icmp ult i32 %42, %48
  %50 = icmp ult i8 %47, 2
  %51 = or i1 %50, %49
  br i1 %51, label %52, label %53

52:                                               ; preds = %45
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_configuration, ptr noundef nonnull @.str.6, i32 noundef %48) #11
  br label %267

53:                                               ; preds = %45
  %54 = load i8, ptr %31, align 1, !tbaa !34
  switch i8 %54, label %55 [
    i8 5, label %59
    i8 4, label %59
    i8 2, label %59
    i8 1, label %59
  ]

55:                                               ; preds = %53
  %56 = zext i8 %47 to i64
  %57 = getelementptr inbounds i8, ptr %43, i64 %56
  %58 = sub nsw i32 %42, %48
  br label %41, !llvm.loop !35

59:                                               ; preds = %53, %53, %53, %53, %41
  %60 = ptrtoint ptr %43 to i64
  %61 = ptrtoint ptr %38 to i64
  %62 = sub i64 %60, %61
  %63 = trunc i64 %62 to i32
  %64 = icmp eq i32 %63, 0
  br i1 %64, label %74, label %65

65:                                               ; preds = %59
  %66 = load i32, ptr %30, align 8, !tbaa !31
  %67 = icmp eq i32 %66, 0
  br i1 %67, label %68, label %74

68:                                               ; preds = %65
  %69 = shl i64 %62, 32
  %70 = ashr exact i64 %69, 32
  %71 = call ptr @malloc(i64 noundef %70) #12
  store ptr %71, ptr %29, align 8, !tbaa !30
  %72 = icmp eq ptr %71, null
  br i1 %72, label %267, label %73

73:                                               ; preds = %68
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %71, ptr noundef align 1 %38, i64 noundef %70, i1 noundef false) #11
  store i32 %63, ptr %30, align 8, !tbaa !31
  br label %74

74:                                               ; preds = %65, %73, %59
  %75 = getelementptr inbounds %struct.libusb_interface, ptr %20, i64 %36
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %6) #10
  %76 = getelementptr inbounds i8, ptr %75, i64 8
  store i32 0, ptr %76, align 8, !tbaa !36
  br label %77

77:                                               ; preds = %252, %74
  %78 = phi i32 [ 0, %74 ], [ %244, %252 ]
  %79 = phi i32 [ %42, %74 ], [ %245, %252 ]
  %80 = phi ptr [ %43, %74 ], [ %246, %252 ]
  %81 = icmp sgt i32 %79, 8
  br i1 %81, label %82, label %258

82:                                               ; preds = %77
  %83 = load ptr, ptr %75, align 8, !tbaa !38
  %84 = load i32, ptr %76, align 8, !tbaa !36
  %85 = add nsw i32 %84, 1
  %86 = sext i32 %85 to i64
  %87 = mul nsw i64 %86, 40
  %88 = call ptr @realloc(ptr noundef %83, i64 noundef %87) #14
  %89 = icmp eq ptr %88, null
  br i1 %89, label %256, label %90

90:                                               ; preds = %82
  store ptr %88, ptr %75, align 8, !tbaa !38
  %91 = load i32, ptr %76, align 8, !tbaa !36
  %92 = sext i32 %91 to i64
  %93 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %88, i64 %92
  %94 = add nsw i32 %91, 1
  store i32 %94, ptr %76, align 8, !tbaa !36
  %95 = call i32 @usbi_parse_descriptor(ptr noundef %80, ptr noundef nonnull @.str.7, ptr noundef nonnull %93, i32 noundef 0) #13
  %96 = getelementptr inbounds i8, ptr %93, i64 24
  %97 = getelementptr inbounds i8, ptr %93, i64 32
  %98 = getelementptr inbounds i8, ptr %93, i64 16
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(20) %98, i8 0, i64 20, i1 false)
  %99 = load i8, ptr %93, align 8, !tbaa !39
  %100 = zext i8 %99 to i32
  %101 = zext i8 %99 to i64
  %102 = getelementptr inbounds i8, ptr %80, i64 %101
  %103 = add nsw i32 %78, %100
  %104 = sub nsw i32 %79, %100
  br label %105

105:                                              ; preds = %118, %90
  %106 = phi i32 [ %103, %90 ], [ %121, %118 ]
  %107 = phi i32 [ %104, %90 ], [ %122, %118 ]
  %108 = phi ptr [ %102, %90 ], [ %120, %118 ]
  %109 = icmp sgt i32 %107, 1
  br i1 %109, label %110, label %123

110:                                              ; preds = %105
  %111 = call i32 @usbi_parse_descriptor(ptr noundef %108, ptr noundef nonnull @.str.5, ptr noundef nonnull %6, i32 noundef 0) #13
  %112 = load i8, ptr %6, align 1, !tbaa !32
  %113 = zext i8 %112 to i32
  %114 = icmp ult i8 %112, 2
  br i1 %114, label %115, label %116

115:                                              ; preds = %110
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.8, i32 noundef %113) #11
  br label %256

116:                                              ; preds = %110
  %117 = load i8, ptr %32, align 1, !tbaa !34
  switch i8 %117, label %118 [
    i8 5, label %123
    i8 4, label %123
    i8 2, label %123
    i8 1, label %123
  ]

118:                                              ; preds = %116
  %119 = zext i8 %112 to i64
  %120 = getelementptr inbounds i8, ptr %108, i64 %119
  %121 = add nsw i32 %106, %113
  %122 = sub nsw i32 %107, %113
  br label %105, !llvm.loop !41

123:                                              ; preds = %116, %116, %116, %116, %105
  %124 = ptrtoint ptr %108 to i64
  %125 = ptrtoint ptr %102 to i64
  %126 = sub i64 %124, %125
  %127 = trunc i64 %126 to i32
  %128 = icmp eq i32 %127, 0
  br i1 %128, label %135, label %129

129:                                              ; preds = %123
  %130 = shl i64 %126, 32
  %131 = ashr exact i64 %130, 32
  %132 = call ptr @malloc(i64 noundef %131) #12
  store ptr %132, ptr %96, align 8, !tbaa !42
  %133 = icmp eq ptr %132, null
  br i1 %133, label %256, label %134

134:                                              ; preds = %129
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %132, ptr noundef align 1 %102, i64 noundef %131, i1 noundef false) #11
  store i32 %127, ptr %97, align 8, !tbaa !43
  br label %135

135:                                              ; preds = %134, %123
  br i1 %109, label %136, label %141

136:                                              ; preds = %135
  %137 = call i32 @usbi_parse_descriptor(ptr noundef %108, ptr noundef nonnull @.str.5, ptr noundef nonnull %6, i32 noundef 0) #13
  %138 = load i8, ptr %32, align 1, !tbaa !34
  %139 = add i8 %138, -1
  %140 = icmp ult i8 %139, 2
  br i1 %140, label %258, label %141

141:                                              ; preds = %136, %135
  %142 = getelementptr inbounds i8, ptr %93, i64 4
  %143 = load i8, ptr %142, align 4, !tbaa !44
  %144 = icmp ugt i8 %143, 32
  br i1 %144, label %145, label %147

145:                                              ; preds = %141
  %146 = zext i8 %143 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.9, i32 noundef %146) #11
  br label %256

147:                                              ; preds = %141
  %148 = icmp eq i8 %143, 0
  br i1 %148, label %243, label %149

149:                                              ; preds = %147
  %150 = zext nneg i8 %143 to i64
  %151 = shl nuw nsw i64 %150, 5
  %152 = call ptr @malloc(i64 noundef %151) #12
  store ptr %152, ptr %98, align 8, !tbaa !45
  %153 = icmp eq ptr %152, null
  br i1 %153, label %256, label %154

154:                                              ; preds = %149
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %152, i8 noundef 0, i64 noundef %151, i1 noundef false) #11
  br label %155

155:                                              ; preds = %235, %154
  %156 = phi i8 [ %242, %235 ], [ %143, %154 ]
  %157 = phi i64 [ %241, %235 ], [ 0, %154 ]
  %158 = phi i32 [ %239, %235 ], [ %106, %154 ]
  %159 = phi i32 [ %240, %235 ], [ %107, %154 ]
  %160 = phi ptr [ %238, %235 ], [ %108, %154 ]
  %161 = zext i8 %156 to i64
  %162 = icmp ult i64 %157, %161
  br i1 %162, label %163, label %243

163:                                              ; preds = %155
  %164 = call i32 @usbi_parse_descriptor(ptr noundef %160, ptr noundef nonnull @.str.5, ptr noundef nonnull %6, i32 noundef 0) #13
  %165 = load i8, ptr %6, align 1, !tbaa !32
  %166 = zext i8 %165 to i32
  %167 = icmp slt i32 %159, %166
  br i1 %167, label %168, label %169

168:                                              ; preds = %163
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.10) #11
  br label %256

169:                                              ; preds = %163
  %170 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %152, i64 %157
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %5) #10
  %171 = call i32 @usbi_parse_descriptor(ptr noundef %160, ptr noundef nonnull @.str.5, ptr noundef nonnull %5, i32 noundef 0) #13
  %172 = load i8, ptr %5, align 1, !tbaa !32
  %173 = zext i8 %172 to i32
  %174 = icmp ult i32 %159, %173
  br i1 %174, label %175, label %176

175:                                              ; preds = %169
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.10) #11
  br label %233

176:                                              ; preds = %169
  %177 = load i8, ptr %33, align 1, !tbaa !34
  %178 = icmp eq i8 %177, 5
  br i1 %178, label %181, label %179

179:                                              ; preds = %176
  %180 = zext i8 %177 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.11, i32 noundef %180, i32 noundef 5) #11
  br label %235

181:                                              ; preds = %176
  %182 = icmp ugt i8 %172, 8
  br i1 %182, label %185, label %183

183:                                              ; preds = %181
  %184 = icmp ugt i8 %172, 6
  br i1 %184, label %185, label %190

185:                                              ; preds = %183, %181
  %186 = phi ptr [ @.str.12, %181 ], [ @.str.13, %183 ]
  %187 = call i32 @usbi_parse_descriptor(ptr noundef %160, ptr noundef nonnull %186, ptr noundef nonnull %170, i32 noundef %3) #13
  %188 = load i8, ptr %5, align 1, !tbaa !32
  %189 = zext i8 %188 to i32
  br label %190

190:                                              ; preds = %185, %183
  %191 = phi i32 [ %189, %185 ], [ %173, %183 ]
  %192 = phi i8 [ %188, %185 ], [ %172, %183 ]
  %193 = zext i8 %192 to i64
  %194 = getelementptr inbounds i8, ptr %160, i64 %193
  %195 = sub nsw i32 %159, %191
  br label %196

196:                                              ; preds = %209, %190
  %197 = phi i32 [ %195, %190 ], [ %212, %209 ]
  %198 = phi ptr [ %194, %190 ], [ %211, %209 ]
  %199 = phi i32 [ %191, %190 ], [ %213, %209 ]
  %200 = icmp sgt i32 %197, 1
  br i1 %200, label %201, label %214

201:                                              ; preds = %196
  %202 = call i32 @usbi_parse_descriptor(ptr noundef %198, ptr noundef nonnull @.str.5, ptr noundef nonnull %5, i32 noundef 0) #13
  %203 = load i8, ptr %5, align 1, !tbaa !32
  %204 = zext i8 %203 to i32
  %205 = icmp ult i8 %203, 2
  br i1 %205, label %206, label %207

206:                                              ; preds = %201
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.14, i32 noundef %204) #11
  br label %233

207:                                              ; preds = %201
  %208 = load i8, ptr %33, align 1, !tbaa !34
  switch i8 %208, label %209 [
    i8 5, label %214
    i8 4, label %214
    i8 2, label %214
    i8 1, label %214
  ]

209:                                              ; preds = %207
  %210 = zext i8 %203 to i64
  %211 = getelementptr inbounds i8, ptr %198, i64 %210
  %212 = sub nsw i32 %197, %204
  %213 = add nuw nsw i32 %199, %204
  br label %196, !llvm.loop !46

214:                                              ; preds = %207, %207, %207, %207, %196
  %215 = ptrtoint ptr %198 to i64
  %216 = ptrtoint ptr %194 to i64
  %217 = sub i64 %215, %216
  %218 = trunc i64 %217 to i32
  %219 = icmp eq i32 %218, 0
  br i1 %219, label %220, label %223

220:                                              ; preds = %214
  %221 = getelementptr inbounds i8, ptr %170, i64 16
  store ptr null, ptr %221, align 8, !tbaa !47
  %222 = getelementptr inbounds i8, ptr %170, i64 24
  store i32 0, ptr %222, align 8, !tbaa !49
  br label %235

223:                                              ; preds = %214
  %224 = shl i64 %217, 32
  %225 = ashr exact i64 %224, 32
  %226 = call ptr @malloc(i64 noundef %225) #12
  %227 = getelementptr inbounds i8, ptr %170, i64 16
  store ptr %226, ptr %227, align 8, !tbaa !47
  %228 = icmp eq ptr %226, null
  br i1 %228, label %229, label %231

229:                                              ; preds = %223
  %230 = getelementptr inbounds i8, ptr %170, i64 24
  store i32 0, ptr %230, align 8, !tbaa !49
  br label %233

231:                                              ; preds = %223
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %226, ptr noundef align 1 %194, i64 noundef %225, i1 noundef false) #11
  %232 = getelementptr inbounds i8, ptr %170, i64 24
  store i32 %218, ptr %232, align 8, !tbaa !49
  br label %235

233:                                              ; preds = %229, %206, %175
  %234 = phi i32 [ -11, %229 ], [ -1, %206 ], [ -1, %175 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %5) #10
  br label %256

235:                                              ; preds = %231, %220, %179
  %236 = phi i32 [ 0, %179 ], [ %199, %231 ], [ %199, %220 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %5) #10
  %237 = zext nneg i32 %236 to i64
  %238 = getelementptr inbounds i8, ptr %160, i64 %237
  %239 = add nsw i32 %236, %158
  %240 = sub nsw i32 %159, %236
  %241 = add nuw nsw i64 %157, 1
  %242 = load i8, ptr %142, align 4, !tbaa !44
  br label %155, !llvm.loop !50

243:                                              ; preds = %155, %147
  %244 = phi i32 [ %106, %147 ], [ %158, %155 ]
  %245 = phi i32 [ %107, %147 ], [ %159, %155 ]
  %246 = phi ptr [ %108, %147 ], [ %160, %155 ]
  %247 = icmp slt i32 %245, 9
  br i1 %247, label %258, label %248

248:                                              ; preds = %243
  %249 = getelementptr inbounds i8, ptr %246, i64 1
  %250 = load i8, ptr %249, align 1, !tbaa !51
  %251 = icmp eq i8 %250, 4
  br i1 %251, label %252, label %258

252:                                              ; preds = %248
  %253 = getelementptr inbounds i8, ptr %246, i64 3
  %254 = load i8, ptr %253, align 1, !tbaa !52
  %255 = icmp eq i8 %254, 0
  br i1 %255, label %258, label %77

256:                                              ; preds = %82, %129, %149, %115, %145, %168, %233
  %257 = phi i32 [ -1, %145 ], [ -1, %115 ], [ %234, %233 ], [ -1, %168 ], [ -11, %149 ], [ -11, %129 ], [ -11, %82 ]
  call fastcc void @clear_interface(ptr noundef nonnull %75) #13
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %6) #10
  br label %267

258:                                              ; preds = %77, %136, %243, %248, %252
  %259 = phi i32 [ %244, %252 ], [ %106, %136 ], [ %244, %248 ], [ %244, %243 ], [ %78, %77 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %6) #10
  %260 = icmp slt i32 %259, 0
  br i1 %260, label %267, label %261

261:                                              ; preds = %258
  %262 = zext nneg i32 %259 to i64
  %263 = getelementptr inbounds i8, ptr %43, i64 %262
  %264 = sub nsw i32 %42, %259
  %265 = add nuw nsw i64 %36, 1
  %266 = load i8, ptr %12, align 4, !tbaa !27
  br label %34, !llvm.loop !53

267:                                              ; preds = %68, %258, %52, %256
  %268 = phi i32 [ %257, %256 ], [ -1, %52 ], [ -11, %68 ], [ %259, %258 ]
  call fastcc void @clear_configuration(ptr noundef nonnull %1) #13
  br label %269

269:                                              ; preds = %34, %17, %267, %15
  %270 = phi i32 [ -1, %15 ], [ %268, %267 ], [ -11, %17 ], [ %37, %34 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %7) #10
  ret i32 %270
}

; Function Attrs: minsize optsize
declare void @usbi_log(ptr noundef, i32 noundef, ptr noundef, ptr noundef, ...) local_unnamed_addr #4

; Function Attrs: minsize mustprogress nounwind optsize willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr nocapture noundef) local_unnamed_addr #5

; Function Attrs: minsize nounwind optsize uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_config_descriptor(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2) local_unnamed_addr #2 {
  %4 = alloca [8 x i8], align 1
  %5 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %4) #10
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %5) #10
  store i32 0, ptr %5, align 4, !tbaa !13
  %6 = getelementptr inbounds i8, ptr %0, i64 82
  %7 = load i8, ptr %6, align 2, !tbaa !54
  %8 = icmp ugt i8 %7, %1
  br i1 %8, label %9, label %46

9:                                                ; preds = %3
  %10 = tail call dereferenceable_or_null(40) ptr @malloc(i64 noundef 40) #12
  %11 = icmp eq ptr %10, null
  br i1 %11, label %46, label %12

12:                                               ; preds = %9
  %13 = load ptr, ptr @usbi_backend, align 8, !tbaa !15
  %14 = getelementptr inbounds i8, ptr %13, i64 64
  %15 = load ptr, ptr %14, align 8, !tbaa !55
  %16 = call i32 %15(ptr noundef nonnull %0, i8 noundef zeroext %1, ptr noundef nonnull %4, i64 noundef 8, ptr noundef nonnull %5) #11
  %17 = icmp slt i32 %16, 0
  br i1 %17, label %43, label %18

18:                                               ; preds = %12
  %19 = load i32, ptr %5, align 4, !tbaa !13
  %20 = call i32 @usbi_parse_descriptor(ptr noundef nonnull %4, ptr noundef nonnull @.str, ptr noundef nonnull %10, i32 noundef %19) #13
  %21 = getelementptr inbounds i8, ptr %10, i64 2
  %22 = load i16, ptr %21, align 2, !tbaa !21
  %23 = zext i16 %22 to i64
  %24 = call ptr @malloc(i64 noundef %23) #12
  %25 = icmp eq ptr %24, null
  br i1 %25, label %43, label %26

26:                                               ; preds = %18
  store i32 0, ptr %5, align 4, !tbaa !13
  %27 = load ptr, ptr %14, align 8, !tbaa !55
  %28 = call i32 %27(ptr noundef nonnull %0, i8 noundef zeroext %1, ptr noundef nonnull %24, i64 noundef %23, ptr noundef nonnull %5) #11
  %29 = icmp slt i32 %28, 0
  br i1 %29, label %43, label %30

30:                                               ; preds = %26
  %31 = getelementptr inbounds i8, ptr %0, i64 72
  %32 = load ptr, ptr %31, align 8, !tbaa !23
  %33 = load i32, ptr %5, align 4, !tbaa !13
  %34 = call fastcc i32 @parse_configuration(ptr noundef %32, ptr noundef nonnull %10, ptr noundef nonnull %24, i32 noundef %33) #13
  %35 = icmp slt i32 %34, 0
  br i1 %35, label %36, label %38

36:                                               ; preds = %30
  %37 = load ptr, ptr %31, align 8, !tbaa !23
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %37, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_config_descriptor, ptr noundef nonnull @.str.1, i32 noundef %34) #11
  br label %43

38:                                               ; preds = %30
  %39 = icmp eq i32 %34, 0
  br i1 %39, label %42, label %40

40:                                               ; preds = %38
  %41 = load ptr, ptr %31, align 8, !tbaa !23
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %41, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_get_config_descriptor, ptr noundef nonnull @.str.2) #11
  br label %42

42:                                               ; preds = %38, %40
  call void @free(ptr noundef nonnull %24) #13
  store ptr %10, ptr %2, align 8, !tbaa !15
  br label %46

43:                                               ; preds = %18, %26, %12, %36
  %44 = phi ptr [ null, %12 ], [ %24, %26 ], [ %24, %36 ], [ null, %18 ]
  %45 = phi i32 [ %16, %12 ], [ %28, %26 ], [ %34, %36 ], [ -11, %18 ]
  call void @free(ptr noundef nonnull %10) #13
  call void @free(ptr noundef %44) #13
  br label %46

46:                                               ; preds = %9, %3, %43, %42
  %47 = phi i32 [ %45, %43 ], [ 0, %42 ], [ -5, %3 ], [ -11, %9 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #10
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %4) #10
  ret i32 %47
}

; Function Attrs: minsize nounwind optsize uwtable
define hidden i32 @usbi_get_config_index_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2) local_unnamed_addr #2 {
  %4 = alloca [6 x i8], align 1
  %5 = alloca i32, align 4
  %6 = getelementptr inbounds i8, ptr %0, i64 82
  %7 = load ptr, ptr @usbi_backend, align 8
  %8 = getelementptr inbounds i8, ptr %7, i64 64
  %9 = getelementptr inbounds i8, ptr %4, i64 5
  br label %10

10:                                               ; preds = %25, %3
  %11 = phi i8 [ 0, %3 ], [ %26, %25 ]
  %12 = load i8, ptr %6, align 2, !tbaa !54
  %13 = icmp ult i8 %11, %12
  br i1 %13, label %14, label %27

14:                                               ; preds = %10
  call void @llvm.lifetime.start.p0(i64 6, ptr nonnull %4) #10
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %5) #10
  %15 = load ptr, ptr %8, align 8, !tbaa !55
  %16 = call i32 %15(ptr noundef nonnull %0, i8 noundef zeroext %11, ptr noundef nonnull %4, i64 noundef 6, ptr noundef nonnull %5) #11
  %17 = icmp slt i32 %16, 0
  br i1 %17, label %23, label %18

18:                                               ; preds = %14
  %19 = load i8, ptr %9, align 1, !tbaa !6
  %20 = icmp eq i8 %19, %1
  br i1 %20, label %21, label %25

21:                                               ; preds = %18
  %22 = zext i8 %11 to i32
  store i32 %22, ptr %2, align 4, !tbaa !13
  br label %23

23:                                               ; preds = %14, %21
  %24 = phi i32 [ 0, %21 ], [ %16, %14 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #10
  call void @llvm.lifetime.end.p0(i64 6, ptr nonnull %4) #10
  br label %28

25:                                               ; preds = %18
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #10
  call void @llvm.lifetime.end.p0(i64 6, ptr nonnull %4) #10
  %26 = add nuw i8 %11, 1
  br label %10, !llvm.loop !56

27:                                               ; preds = %10
  store i32 -1, ptr %2, align 4, !tbaa !13
  br label %28

28:                                               ; preds = %23, %27
  %29 = phi i32 [ 0, %27 ], [ %24, %23 ]
  ret i32 %29
}

; Function Attrs: minsize nounwind optsize uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_config_descriptor_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2) local_unnamed_addr #2 {
  %4 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %4) #10
  %5 = call i32 @usbi_get_config_index_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr noundef nonnull %4) #13
  %6 = icmp slt i32 %5, 0
  br i1 %6, label %13, label %7

7:                                                ; preds = %3
  %8 = load i32, ptr %4, align 4, !tbaa !13
  %9 = icmp eq i32 %8, -1
  br i1 %9, label %13, label %10

10:                                               ; preds = %7
  %11 = trunc i32 %8 to i8
  %12 = tail call i32 @libusb_get_config_descriptor(ptr noundef %0, i8 noundef zeroext %11, ptr noundef %2) #13
  br label %13

13:                                               ; preds = %7, %3, %10
  %14 = phi i32 [ %12, %10 ], [ %5, %3 ], [ -5, %7 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %4) #10
  ret i32 %14
}

; Function Attrs: minsize nounwind optsize uwtable
define void @libusb_free_config_descriptor(ptr noundef %0) local_unnamed_addr #2 {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %4, label %3

3:                                                ; preds = %1
  tail call fastcc void @clear_configuration(ptr noundef nonnull %0) #13
  tail call void @free(ptr noundef nonnull %0) #13
  br label %4

4:                                                ; preds = %1, %3
  ret void
}

; Function Attrs: minsize nounwind optsize uwtable
define internal fastcc void @clear_configuration(ptr nocapture noundef readonly %0) unnamed_addr #2 {
  %2 = getelementptr inbounds i8, ptr %0, i64 16
  %3 = load ptr, ptr %2, align 8, !tbaa !28
  %4 = icmp eq ptr %3, null
  br i1 %4, label %17, label %5

5:                                                ; preds = %1
  %6 = getelementptr inbounds i8, ptr %0, i64 4
  br label %7

7:                                                ; preds = %5, %13
  %8 = phi i64 [ 0, %5 ], [ %15, %13 ]
  %9 = load i8, ptr %6, align 4, !tbaa !27
  %10 = zext i8 %9 to i64
  %11 = icmp ult i64 %8, %10
  %12 = load ptr, ptr %2, align 8, !tbaa !28
  br i1 %11, label %13, label %16

13:                                               ; preds = %7
  %14 = getelementptr inbounds %struct.libusb_interface, ptr %12, i64 %8
  tail call fastcc void @clear_interface(ptr noundef %14) #13
  %15 = add nuw nsw i64 %8, 1
  br label %7, !llvm.loop !57

16:                                               ; preds = %7
  tail call void @free(ptr noundef %12) #13
  br label %17

17:                                               ; preds = %16, %1
  %18 = getelementptr inbounds i8, ptr %0, i64 24
  %19 = load ptr, ptr %18, align 8, !tbaa !30
  tail call void @free(ptr noundef %19) #13
  ret void
}

; Function Attrs: minsize nounwind optsize uwtable
define i32 @libusb_get_string_descriptor_ascii(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2, i32 noundef %3) local_unnamed_addr #2 {
  %5 = alloca [255 x i8], align 16
  call void @llvm.lifetime.start.p0(i64 255, ptr nonnull %5) #10
  %6 = icmp eq i8 %1, 0
  br i1 %6, label %52, label %7

7:                                                ; preds = %4
  %8 = call fastcc i32 @libusb_get_string_descriptor(ptr noundef %0, i8 noundef zeroext 0, i16 noundef zeroext 0, ptr noundef nonnull %5) #13
  %9 = icmp slt i32 %8, 0
  br i1 %9, label %52, label %10

10:                                               ; preds = %7
  %11 = icmp ult i32 %8, 4
  br i1 %11, label %52, label %12

12:                                               ; preds = %10
  %13 = getelementptr inbounds i8, ptr %5, i64 2
  %14 = load i16, ptr %13, align 2
  %15 = call fastcc i32 @libusb_get_string_descriptor(ptr noundef %0, i8 noundef zeroext %1, i16 noundef zeroext %14, ptr noundef nonnull %5) #13
  %16 = icmp slt i32 %15, 0
  br i1 %16, label %52, label %17

17:                                               ; preds = %12
  %18 = getelementptr inbounds i8, ptr %5, i64 1
  %19 = load i8, ptr %18, align 1, !tbaa !6
  %20 = icmp ne i8 %19, 3
  %21 = load i8, ptr %5, align 16
  %22 = zext i8 %21 to i32
  %23 = icmp ult i32 %15, %22
  %24 = select i1 %20, i1 true, i1 %23
  br i1 %24, label %52, label %25

25:                                               ; preds = %17
  %26 = add nsw i32 %3, -1
  %27 = zext i8 %21 to i64
  %28 = sext i32 %26 to i64
  br label %29

29:                                               ; preds = %25, %43
  %30 = phi i64 [ 0, %25 ], [ %46, %43 ]
  %31 = phi i64 [ 2, %25 ], [ %47, %43 ]
  %32 = icmp ult i64 %31, %27
  %33 = icmp slt i64 %30, %28
  %34 = select i1 %32, i1 %33, i1 false
  br i1 %34, label %35, label %48

35:                                               ; preds = %29
  %36 = or disjoint i64 %31, 1
  %37 = getelementptr inbounds [255 x i8], ptr %5, i64 0, i64 %36
  %38 = load i8, ptr %37, align 1, !tbaa !6
  %39 = icmp eq i8 %38, 0
  br i1 %39, label %40, label %43

40:                                               ; preds = %35
  %41 = getelementptr inbounds [255 x i8], ptr %5, i64 0, i64 %31
  %42 = load i8, ptr %41, align 2, !tbaa !6
  br label %43

43:                                               ; preds = %35, %40
  %44 = phi i8 [ %42, %40 ], [ 63, %35 ]
  %45 = getelementptr inbounds i8, ptr %2, i64 %30
  store i8 %44, ptr %45, align 1, !tbaa !6
  %46 = add nuw nsw i64 %30, 1
  %47 = add nuw nsw i64 %31, 2
  br label %29, !llvm.loop !58

48:                                               ; preds = %29
  %49 = trunc nuw nsw i64 %30 to i32
  %50 = and i64 %30, 4294967295
  %51 = getelementptr inbounds i8, ptr %2, i64 %50
  store i8 0, ptr %51, align 1, !tbaa !6
  br label %52

52:                                               ; preds = %17, %12, %10, %7, %4, %48
  %53 = phi i32 [ %49, %48 ], [ -2, %4 ], [ %8, %7 ], [ -1, %10 ], [ %15, %12 ], [ -1, %17 ]
  call void @llvm.lifetime.end.p0(i64 255, ptr nonnull %5) #10
  ret i32 %53
}

; Function Attrs: inlinehint minsize nounwind optsize uwtable
define internal fastcc i32 @libusb_get_string_descriptor(ptr noundef %0, i8 noundef zeroext %1, i16 noundef zeroext %2, ptr noundef %3) unnamed_addr #6 {
  %5 = zext i8 %1 to i16
  %6 = or disjoint i16 %5, 768
  %7 = tail call i32 @libusb_control_transfer(ptr noundef %0, i8 noundef zeroext -128, i8 noundef zeroext 6, i16 noundef zeroext %6, i16 noundef zeroext %2, ptr noundef %3, i16 noundef zeroext 255, i32 noundef 1000) #11
  ret i32 %7
}

; Function Attrs: minsize mustprogress nounwind optsize willreturn allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite)
declare noalias noundef ptr @realloc(ptr allocptr nocapture noundef, i64 noundef) local_unnamed_addr #7

; Function Attrs: minsize nounwind optsize uwtable
define internal fastcc void @clear_interface(ptr nocapture noundef %0) unnamed_addr #2 {
  %2 = load ptr, ptr %0, align 8, !tbaa !38
  %3 = icmp eq ptr %2, null
  br i1 %3, label %35, label %4

4:                                                ; preds = %1
  %5 = getelementptr inbounds i8, ptr %0, i64 8
  br label %6

6:                                                ; preds = %4, %32
  %7 = phi i64 [ 0, %4 ], [ %33, %32 ]
  %8 = load i32, ptr %5, align 8, !tbaa !36
  %9 = sext i32 %8 to i64
  %10 = icmp slt i64 %7, %9
  %11 = load ptr, ptr %0, align 8, !tbaa !38
  br i1 %10, label %12, label %34

12:                                               ; preds = %6
  %13 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %11, i64 %7
  %14 = getelementptr inbounds i8, ptr %13, i64 24
  %15 = load ptr, ptr %14, align 8, !tbaa !42
  tail call void @free(ptr noundef %15) #13
  %16 = getelementptr inbounds i8, ptr %13, i64 16
  %17 = load ptr, ptr %16, align 8, !tbaa !45
  %18 = icmp eq ptr %17, null
  br i1 %18, label %32, label %19

19:                                               ; preds = %12
  %20 = getelementptr inbounds i8, ptr %13, i64 4
  br label %21

21:                                               ; preds = %19, %27
  %22 = phi i64 [ 0, %19 ], [ %30, %27 ]
  %23 = load i8, ptr %20, align 4, !tbaa !44
  %24 = zext i8 %23 to i64
  %25 = icmp ult i64 %22, %24
  %26 = load ptr, ptr %16, align 8, !tbaa !45
  br i1 %25, label %27, label %31

27:                                               ; preds = %21
  %28 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %26, i64 %22, i32 8
  %29 = load ptr, ptr %28, align 8, !tbaa !47
  tail call void @free(ptr noundef %29) #13
  %30 = add nuw nsw i64 %22, 1
  br label %21, !llvm.loop !59

31:                                               ; preds = %21
  tail call void @free(ptr noundef %26) #13
  br label %32

32:                                               ; preds = %31, %12
  %33 = add nuw nsw i64 %7, 1
  br label %6, !llvm.loop !60

34:                                               ; preds = %6
  tail call void @free(ptr noundef %11) #13
  store ptr null, ptr %0, align 8, !tbaa !38
  br label %35

35:                                               ; preds = %34, %1
  ret void
}

; Function Attrs: minsize optsize
declare i32 @libusb_control_transfer(ptr noundef, i8 noundef zeroext, i8 noundef zeroext, i16 noundef zeroext, i16 noundef zeroext, ptr noundef, i16 noundef zeroext, i32 noundef) local_unnamed_addr #4

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg) #8

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias nocapture writeonly, ptr noalias nocapture readonly, i64, i1 immarg) #9

attributes #0 = { minsize nofree nounwind optsize memory(readwrite, inaccessiblemem: none) uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { minsize nounwind optsize uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #3 = { minsize mustprogress nofree nounwind optsize willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #4 = { minsize optsize "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #5 = { minsize mustprogress nounwind optsize willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #6 = { inlinehint minsize nounwind optsize uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #7 = { minsize mustprogress nounwind optsize willreturn allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #8 = { nocallback nofree nounwind willreturn memory(argmem: write) }
attributes #9 = { nocallback nofree nounwind willreturn memory(argmem: readwrite) }
attributes #10 = { nounwind }
attributes #11 = { minsize nounwind optsize }
attributes #12 = { minsize optsize allocsize(0) }
attributes #13 = { minsize optsize }
attributes #14 = { minsize optsize allocsize(1) }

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
!54 = !{!24, !7, i64 82}
!55 = !{!18, !16, i64 64}
!56 = distinct !{!56, !12}
!57 = distinct !{!57, !12}
!58 = distinct !{!58, !12}
!59 = distinct !{!59, !12}
!60 = distinct !{!60, !12}
