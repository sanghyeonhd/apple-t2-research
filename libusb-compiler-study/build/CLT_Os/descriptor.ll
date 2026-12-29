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

; Function Attrs: nofree nounwind optsize memory(readwrite, inaccessiblemem: none) uwtable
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

; Function Attrs: nounwind optsize uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_device_descriptor(ptr noundef %0, ptr noundef %1) local_unnamed_addr #2 {
  %3 = alloca [18 x i8], align 16
  %4 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(i64 18, ptr nonnull %3) #9
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %4) #9
  store i32 0, ptr %4, align 4, !tbaa !13
  %5 = load ptr, ptr @usbi_backend, align 8, !tbaa !15
  %6 = getelementptr inbounds i8, ptr %5, i64 48
  %7 = load ptr, ptr %6, align 8, !tbaa !17
  %8 = call i32 %7(ptr noundef %0, ptr noundef nonnull %3, ptr noundef nonnull %4) #10
  %9 = icmp slt i32 %8, 0
  br i1 %9, label %11, label %10

10:                                               ; preds = %2
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(18) %1, ptr noundef nonnull align 16 dereferenceable(18) %3, i64 noundef 18, i1 noundef false) #10
  br label %11

11:                                               ; preds = %10, %2
  %12 = phi i32 [ %8, %2 ], [ 0, %10 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %4) #9
  call void @llvm.lifetime.end.p0(i64 18, ptr nonnull %3) #9
  ret i32 %12
}

; Function Attrs: nounwind optsize uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_active_config_descriptor(ptr noundef %0, ptr nocapture noundef writeonly %1) local_unnamed_addr #2 {
  %3 = alloca [8 x i8], align 1
  %4 = alloca i32, align 4
  %5 = tail call dereferenceable_or_null(40) ptr @malloc(i64 noundef 40) #11
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %3) #9
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %4) #9
  store i32 0, ptr %4, align 4, !tbaa !13
  %6 = icmp eq ptr %5, null
  br i1 %6, label %42, label %7

7:                                                ; preds = %2
  %8 = load ptr, ptr @usbi_backend, align 8, !tbaa !15
  %9 = getelementptr inbounds i8, ptr %8, i64 56
  %10 = load ptr, ptr %9, align 8, !tbaa !20
  %11 = call i32 %10(ptr noundef %0, ptr noundef nonnull %3, i64 noundef 8, ptr noundef nonnull %4) #10
  %12 = icmp slt i32 %11, 0
  br i1 %12, label %38, label %13

13:                                               ; preds = %7
  %14 = load i32, ptr %4, align 4, !tbaa !13
  %15 = call i32 @usbi_parse_descriptor(ptr noundef nonnull %3, ptr noundef nonnull @.str, ptr noundef nonnull %5, i32 noundef %14) #12
  %16 = getelementptr inbounds i8, ptr %5, i64 2
  %17 = load i16, ptr %16, align 2, !tbaa !21
  %18 = zext i16 %17 to i64
  %19 = call ptr @malloc(i64 noundef %18) #11
  %20 = icmp eq ptr %19, null
  br i1 %20, label %38, label %21

21:                                               ; preds = %13
  %22 = load ptr, ptr %9, align 8, !tbaa !20
  %23 = call i32 %22(ptr noundef %0, ptr noundef nonnull %19, i64 noundef %18, ptr noundef nonnull %4) #10
  %24 = icmp slt i32 %23, 0
  br i1 %24, label %40, label %25

25:                                               ; preds = %21
  %26 = getelementptr inbounds i8, ptr %0, i64 72
  %27 = load ptr, ptr %26, align 8, !tbaa !23
  %28 = load i32, ptr %4, align 4, !tbaa !13
  %29 = call fastcc i32 @parse_configuration(ptr noundef %27, ptr noundef nonnull %5, ptr noundef nonnull %19, i32 noundef %28) #12
  %30 = icmp slt i32 %29, 0
  br i1 %30, label %31, label %33

31:                                               ; preds = %25
  %32 = load ptr, ptr %26, align 8, !tbaa !23
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %32, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_active_config_descriptor, ptr noundef nonnull @.str.1, i32 noundef %29) #10
  br label %40

33:                                               ; preds = %25
  %34 = icmp eq i32 %29, 0
  br i1 %34, label %37, label %35

35:                                               ; preds = %33
  %36 = load ptr, ptr %26, align 8, !tbaa !23
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %36, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_get_active_config_descriptor, ptr noundef nonnull @.str.2) #10
  br label %37

37:                                               ; preds = %33, %35
  call void @free(ptr noundef nonnull %19) #12
  store ptr %5, ptr %1, align 8, !tbaa !15
  br label %42

38:                                               ; preds = %7, %13
  %39 = phi i32 [ -11, %13 ], [ %11, %7 ]
  call void @free(ptr noundef nonnull %5) #12
  br label %42

40:                                               ; preds = %31, %21
  %41 = phi i32 [ %23, %21 ], [ %29, %31 ]
  call void @free(ptr noundef nonnull %5) #12
  call void @free(ptr noundef nonnull %19) #12
  br label %42

42:                                               ; preds = %38, %40, %2, %37
  %43 = phi i32 [ 0, %37 ], [ -11, %2 ], [ %41, %40 ], [ %39, %38 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %4) #9
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3) #9
  ret i32 %43
}

; Function Attrs: mustprogress nofree nounwind optsize willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #3

; Function Attrs: nounwind optsize uwtable
define internal fastcc i32 @parse_configuration(ptr noundef %0, ptr noundef %1, ptr noundef %2, i32 noundef %3) unnamed_addr #2 {
  %5 = alloca %struct.usb_descriptor_header, align 1
  %6 = alloca %struct.usb_descriptor_header, align 1
  %7 = alloca %struct.usb_descriptor_header, align 1
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %7) #9
  %8 = tail call i32 @usbi_parse_descriptor(ptr noundef %2, ptr noundef nonnull @.str.3, ptr noundef %1, i32 noundef %3) #12
  %9 = getelementptr inbounds i8, ptr %1, i64 2
  %10 = load i16, ptr %9, align 2, !tbaa !21
  %11 = zext i16 %10 to i32
  %12 = getelementptr inbounds i8, ptr %1, i64 4
  %13 = load i8, ptr %12, align 4, !tbaa !27
  %14 = icmp ugt i8 %13, 32
  br i1 %14, label %15, label %17

15:                                               ; preds = %4
  %16 = zext i8 %13 to i32
  tail call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_configuration, ptr noundef nonnull @.str.4, i32 noundef %16) #10
  br label %415

17:                                               ; preds = %4
  %18 = zext nneg i8 %13 to i64
  %19 = shl nuw nsw i64 %18, 4
  %20 = tail call ptr @malloc(i64 noundef %19) #11
  %21 = getelementptr inbounds i8, ptr %1, i64 16
  store ptr %20, ptr %21, align 8, !tbaa !28
  %22 = icmp eq ptr %20, null
  br i1 %22, label %415, label %23

23:                                               ; preds = %17
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %20, i8 noundef 0, i64 noundef %19, i1 noundef false) #10
  %24 = load i8, ptr %1, align 8, !tbaa !29
  %25 = zext i8 %24 to i32
  %26 = sub nsw i32 %11, %25
  %27 = getelementptr inbounds i8, ptr %1, i64 24
  store ptr null, ptr %27, align 8, !tbaa !30
  %28 = getelementptr inbounds i8, ptr %1, i64 32
  store i32 0, ptr %28, align 8, !tbaa !31
  %29 = icmp eq i8 %13, 0
  br i1 %29, label %415, label %30

30:                                               ; preds = %23
  %31 = zext i8 %24 to i64
  %32 = getelementptr inbounds i8, ptr %2, i64 %31
  %33 = getelementptr inbounds i8, ptr %7, i64 1
  %34 = getelementptr inbounds i8, ptr %6, i64 1
  %35 = getelementptr inbounds i8, ptr %5, i64 1
  br label %36

36:                                               ; preds = %30, %405
  %37 = phi i64 [ 0, %30 ], [ %409, %405 ]
  %38 = phi ptr [ %32, %30 ], [ %407, %405 ]
  %39 = phi i32 [ %26, %30 ], [ %408, %405 ]
  %40 = icmp sgt i32 %39, 1
  br i1 %40, label %41, label %78

41:                                               ; preds = %36, %73
  %42 = phi ptr [ %75, %73 ], [ %38, %36 ]
  %43 = phi i32 [ %76, %73 ], [ %39, %36 ]
  br label %44

44:                                               ; preds = %41, %60
  %45 = phi ptr [ %61, %60 ], [ %7, %41 ]
  %46 = phi ptr [ %62, %60 ], [ %42, %41 ]
  %47 = phi ptr [ %63, %60 ], [ @.str.5, %41 ]
  %48 = load i8, ptr %47, align 1, !tbaa !6
  switch i8 %48, label %60 [
    i8 0, label %64
    i8 98, label %49
    i8 119, label %53
  ]

49:                                               ; preds = %44
  %50 = getelementptr inbounds i8, ptr %46, i64 1
  %51 = load i8, ptr %46, align 1, !tbaa !6
  %52 = getelementptr inbounds i8, ptr %45, i64 1
  store i8 %51, ptr %45, align 1, !tbaa !6
  br label %60

53:                                               ; preds = %44
  %54 = ptrtoint ptr %45 to i64
  %55 = and i64 %54, 1
  %56 = getelementptr inbounds i8, ptr %45, i64 %55
  %57 = load i16, ptr %46, align 1
  store i16 %57, ptr %56, align 2, !tbaa !9
  %58 = getelementptr inbounds i8, ptr %46, i64 2
  %59 = getelementptr inbounds i8, ptr %56, i64 2
  br label %60

60:                                               ; preds = %53, %49, %44
  %61 = phi ptr [ %59, %53 ], [ %52, %49 ], [ %45, %44 ]
  %62 = phi ptr [ %58, %53 ], [ %50, %49 ], [ %46, %44 ]
  %63 = getelementptr inbounds i8, ptr %47, i64 1
  br label %44, !llvm.loop !11

64:                                               ; preds = %44
  %65 = load i8, ptr %7, align 1
  %66 = zext i8 %65 to i32
  %67 = icmp slt i32 %43, %66
  %68 = icmp ult i8 %65, 2
  %69 = or i1 %68, %67
  br i1 %69, label %70, label %71

70:                                               ; preds = %64
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_configuration, ptr noundef nonnull @.str.6, i32 noundef %66) #10
  br label %413

71:                                               ; preds = %64
  %72 = load i8, ptr %33, align 1
  switch i8 %72, label %73 [
    i8 5, label %78
    i8 4, label %78
    i8 2, label %78
    i8 1, label %78
  ]

73:                                               ; preds = %71
  %74 = zext i8 %65 to i64
  %75 = getelementptr inbounds i8, ptr %42, i64 %74
  %76 = sub nsw i32 %43, %66
  %77 = icmp sgt i32 %76, 1
  br i1 %77, label %41, label %78, !llvm.loop !32

78:                                               ; preds = %73, %71, %71, %71, %71, %36
  %79 = phi i32 [ %39, %36 ], [ %43, %71 ], [ %43, %71 ], [ %43, %71 ], [ %43, %71 ], [ %76, %73 ]
  %80 = phi ptr [ %38, %36 ], [ %42, %71 ], [ %42, %71 ], [ %42, %71 ], [ %42, %71 ], [ %75, %73 ]
  %81 = ptrtoint ptr %80 to i64
  %82 = ptrtoint ptr %38 to i64
  %83 = sub i64 %81, %82
  %84 = trunc i64 %83 to i32
  %85 = icmp eq i32 %84, 0
  br i1 %85, label %95, label %86

86:                                               ; preds = %78
  %87 = load i32, ptr %28, align 8, !tbaa !31
  %88 = icmp eq i32 %87, 0
  br i1 %88, label %89, label %95

89:                                               ; preds = %86
  %90 = shl i64 %83, 32
  %91 = ashr exact i64 %90, 32
  %92 = call ptr @malloc(i64 noundef %91) #11
  store ptr %92, ptr %27, align 8, !tbaa !30
  %93 = icmp eq ptr %92, null
  br i1 %93, label %413, label %94

94:                                               ; preds = %89
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %92, ptr noundef align 1 %38, i64 noundef %91, i1 noundef false) #10
  store i32 %84, ptr %28, align 8, !tbaa !31
  br label %95

95:                                               ; preds = %86, %94, %78
  %96 = getelementptr inbounds %struct.libusb_interface, ptr %20, i64 %37
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %6) #9
  %97 = getelementptr inbounds i8, ptr %96, i64 8
  store i32 0, ptr %97, align 8, !tbaa !33
  br label %98

98:                                               ; preds = %396, %95
  %99 = phi i32 [ 0, %95 ], [ %388, %396 ]
  %100 = phi i32 [ %79, %95 ], [ %389, %396 ]
  %101 = phi ptr [ %80, %95 ], [ %390, %396 ]
  %102 = icmp sgt i32 %100, 8
  br i1 %102, label %103, label %402

103:                                              ; preds = %98
  %104 = load ptr, ptr %96, align 8, !tbaa !35
  %105 = load i32, ptr %97, align 8, !tbaa !33
  %106 = add nsw i32 %105, 1
  %107 = sext i32 %106 to i64
  %108 = mul nsw i64 %107, 40
  %109 = call ptr @realloc(ptr noundef %104, i64 noundef %108) #13
  %110 = icmp eq ptr %109, null
  br i1 %110, label %400, label %111

111:                                              ; preds = %103
  store ptr %109, ptr %96, align 8, !tbaa !35
  %112 = load i32, ptr %97, align 8, !tbaa !33
  %113 = sext i32 %112 to i64
  %114 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %109, i64 %113
  %115 = add nsw i32 %112, 1
  store i32 %115, ptr %97, align 8, !tbaa !33
  br label %116

116:                                              ; preds = %132, %111
  %117 = phi ptr [ %114, %111 ], [ %133, %132 ]
  %118 = phi ptr [ %101, %111 ], [ %134, %132 ]
  %119 = phi ptr [ @.str.7, %111 ], [ %135, %132 ]
  %120 = load i8, ptr %119, align 1, !tbaa !6
  switch i8 %120, label %132 [
    i8 0, label %136
    i8 98, label %121
    i8 119, label %125
  ]

121:                                              ; preds = %116
  %122 = getelementptr inbounds i8, ptr %118, i64 1
  %123 = load i8, ptr %118, align 1, !tbaa !6
  %124 = getelementptr inbounds i8, ptr %117, i64 1
  store i8 %123, ptr %117, align 1, !tbaa !6
  br label %132

125:                                              ; preds = %116
  %126 = ptrtoint ptr %117 to i64
  %127 = and i64 %126, 1
  %128 = getelementptr inbounds i8, ptr %117, i64 %127
  %129 = load i16, ptr %118, align 1
  store i16 %129, ptr %128, align 2, !tbaa !9
  %130 = getelementptr inbounds i8, ptr %118, i64 2
  %131 = getelementptr inbounds i8, ptr %128, i64 2
  br label %132

132:                                              ; preds = %125, %121, %116
  %133 = phi ptr [ %131, %125 ], [ %124, %121 ], [ %117, %116 ]
  %134 = phi ptr [ %130, %125 ], [ %122, %121 ], [ %118, %116 ]
  %135 = getelementptr inbounds i8, ptr %119, i64 1
  br label %116, !llvm.loop !11

136:                                              ; preds = %116
  %137 = getelementptr inbounds i8, ptr %114, i64 24
  %138 = getelementptr inbounds i8, ptr %114, i64 32
  %139 = getelementptr inbounds i8, ptr %114, i64 16
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(20) %139, i8 0, i64 20, i1 false)
  %140 = load i8, ptr %114, align 8, !tbaa !36
  %141 = zext i8 %140 to i32
  %142 = zext i8 %140 to i64
  %143 = getelementptr inbounds i8, ptr %101, i64 %142
  %144 = add nsw i32 %99, %141
  %145 = sub nsw i32 %100, %141
  %146 = icmp sgt i32 %145, 1
  br i1 %146, label %147, label %184

147:                                              ; preds = %136, %178
  %148 = phi ptr [ %180, %178 ], [ %143, %136 ]
  %149 = phi i32 [ %182, %178 ], [ %145, %136 ]
  %150 = phi i32 [ %181, %178 ], [ %144, %136 ]
  br label %151

151:                                              ; preds = %167, %147
  %152 = phi ptr [ %168, %167 ], [ %6, %147 ]
  %153 = phi ptr [ %169, %167 ], [ %148, %147 ]
  %154 = phi ptr [ %170, %167 ], [ @.str.5, %147 ]
  %155 = load i8, ptr %154, align 1, !tbaa !6
  switch i8 %155, label %167 [
    i8 0, label %171
    i8 98, label %156
    i8 119, label %160
  ]

156:                                              ; preds = %151
  %157 = getelementptr inbounds i8, ptr %153, i64 1
  %158 = load i8, ptr %153, align 1, !tbaa !6
  %159 = getelementptr inbounds i8, ptr %152, i64 1
  store i8 %158, ptr %152, align 1, !tbaa !6
  br label %167

160:                                              ; preds = %151
  %161 = ptrtoint ptr %152 to i64
  %162 = and i64 %161, 1
  %163 = getelementptr inbounds i8, ptr %152, i64 %162
  %164 = load i16, ptr %153, align 1
  store i16 %164, ptr %163, align 2, !tbaa !9
  %165 = getelementptr inbounds i8, ptr %153, i64 2
  %166 = getelementptr inbounds i8, ptr %163, i64 2
  br label %167

167:                                              ; preds = %160, %156, %151
  %168 = phi ptr [ %166, %160 ], [ %159, %156 ], [ %152, %151 ]
  %169 = phi ptr [ %165, %160 ], [ %157, %156 ], [ %153, %151 ]
  %170 = getelementptr inbounds i8, ptr %154, i64 1
  br label %151, !llvm.loop !11

171:                                              ; preds = %151
  %172 = load i8, ptr %6, align 1, !tbaa !38
  %173 = zext i8 %172 to i32
  %174 = icmp ult i8 %172, 2
  br i1 %174, label %175, label %176

175:                                              ; preds = %171
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.8, i32 noundef %173) #10
  br label %400

176:                                              ; preds = %171
  %177 = load i8, ptr %34, align 1
  switch i8 %177, label %178 [
    i8 5, label %184
    i8 4, label %184
    i8 2, label %184
    i8 1, label %184
  ]

178:                                              ; preds = %176
  %179 = zext i8 %172 to i64
  %180 = getelementptr inbounds i8, ptr %148, i64 %179
  %181 = add nsw i32 %150, %173
  %182 = sub nsw i32 %149, %173
  %183 = icmp sgt i32 %182, 1
  br i1 %183, label %147, label %184, !llvm.loop !40

184:                                              ; preds = %178, %176, %176, %176, %176, %136
  %185 = phi i32 [ %144, %136 ], [ %181, %178 ], [ %150, %176 ], [ %150, %176 ], [ %150, %176 ], [ %150, %176 ]
  %186 = phi i32 [ %145, %136 ], [ %182, %178 ], [ %149, %176 ], [ %149, %176 ], [ %149, %176 ], [ %149, %176 ]
  %187 = phi ptr [ %143, %136 ], [ %180, %178 ], [ %148, %176 ], [ %148, %176 ], [ %148, %176 ], [ %148, %176 ]
  %188 = phi i1 [ false, %136 ], [ false, %178 ], [ true, %176 ], [ true, %176 ], [ true, %176 ], [ true, %176 ]
  %189 = ptrtoint ptr %187 to i64
  %190 = ptrtoint ptr %143 to i64
  %191 = sub i64 %189, %190
  %192 = trunc i64 %191 to i32
  %193 = icmp eq i32 %192, 0
  br i1 %193, label %200, label %194

194:                                              ; preds = %184
  %195 = shl i64 %191, 32
  %196 = ashr exact i64 %195, 32
  %197 = call ptr @malloc(i64 noundef %196) #11
  store ptr %197, ptr %137, align 8, !tbaa !41
  %198 = icmp eq ptr %197, null
  br i1 %198, label %400, label %199

199:                                              ; preds = %194
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %197, ptr noundef align 1 %143, i64 noundef %196, i1 noundef false) #10
  store i32 %192, ptr %138, align 8, !tbaa !42
  br label %200

200:                                              ; preds = %199, %184
  br i1 %188, label %201, label %225

201:                                              ; preds = %200, %217
  %202 = phi ptr [ %218, %217 ], [ %6, %200 ]
  %203 = phi ptr [ %219, %217 ], [ %187, %200 ]
  %204 = phi ptr [ %220, %217 ], [ @.str.5, %200 ]
  %205 = load i8, ptr %204, align 1, !tbaa !6
  switch i8 %205, label %217 [
    i8 0, label %221
    i8 98, label %206
    i8 119, label %210
  ]

206:                                              ; preds = %201
  %207 = getelementptr inbounds i8, ptr %203, i64 1
  %208 = load i8, ptr %203, align 1, !tbaa !6
  %209 = getelementptr inbounds i8, ptr %202, i64 1
  store i8 %208, ptr %202, align 1, !tbaa !6
  br label %217

210:                                              ; preds = %201
  %211 = ptrtoint ptr %202 to i64
  %212 = and i64 %211, 1
  %213 = getelementptr inbounds i8, ptr %202, i64 %212
  %214 = load i16, ptr %203, align 1
  store i16 %214, ptr %213, align 2, !tbaa !9
  %215 = getelementptr inbounds i8, ptr %203, i64 2
  %216 = getelementptr inbounds i8, ptr %213, i64 2
  br label %217

217:                                              ; preds = %210, %206, %201
  %218 = phi ptr [ %216, %210 ], [ %209, %206 ], [ %202, %201 ]
  %219 = phi ptr [ %215, %210 ], [ %207, %206 ], [ %203, %201 ]
  %220 = getelementptr inbounds i8, ptr %204, i64 1
  br label %201, !llvm.loop !11

221:                                              ; preds = %201
  %222 = load i8, ptr %34, align 1
  %223 = add i8 %222, -1
  %224 = icmp ult i8 %223, 2
  br i1 %224, label %402, label %225

225:                                              ; preds = %221, %200
  %226 = getelementptr inbounds i8, ptr %114, i64 4
  %227 = load i8, ptr %226, align 4, !tbaa !43
  %228 = icmp ugt i8 %227, 32
  br i1 %228, label %229, label %231

229:                                              ; preds = %225
  %230 = zext i8 %227 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.9, i32 noundef %230) #10
  br label %400

231:                                              ; preds = %225
  %232 = icmp eq i8 %227, 0
  br i1 %232, label %387, label %233

233:                                              ; preds = %231
  %234 = zext nneg i8 %227 to i64
  %235 = shl nuw nsw i64 %234, 5
  %236 = call ptr @malloc(i64 noundef %235) #11
  store ptr %236, ptr %139, align 8, !tbaa !44
  %237 = icmp eq ptr %236, null
  br i1 %237, label %400, label %238

238:                                              ; preds = %233
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %236, i8 noundef 0, i64 noundef %235, i1 noundef false) #10
  br label %239

239:                                              ; preds = %377, %238
  %240 = phi i64 [ 0, %238 ], [ %383, %377 ]
  %241 = phi ptr [ %187, %238 ], [ %380, %377 ]
  %242 = phi i32 [ %186, %238 ], [ %382, %377 ]
  %243 = phi i32 [ %185, %238 ], [ %381, %377 ]
  br label %244

244:                                              ; preds = %260, %239
  %245 = phi ptr [ %261, %260 ], [ %6, %239 ]
  %246 = phi ptr [ %262, %260 ], [ %241, %239 ]
  %247 = phi ptr [ %263, %260 ], [ @.str.5, %239 ]
  %248 = load i8, ptr %247, align 1, !tbaa !6
  switch i8 %248, label %260 [
    i8 0, label %264
    i8 98, label %249
    i8 119, label %253
  ]

249:                                              ; preds = %244
  %250 = getelementptr inbounds i8, ptr %246, i64 1
  %251 = load i8, ptr %246, align 1, !tbaa !6
  %252 = getelementptr inbounds i8, ptr %245, i64 1
  store i8 %251, ptr %245, align 1, !tbaa !6
  br label %260

253:                                              ; preds = %244
  %254 = ptrtoint ptr %245 to i64
  %255 = and i64 %254, 1
  %256 = getelementptr inbounds i8, ptr %245, i64 %255
  %257 = load i16, ptr %246, align 1
  store i16 %257, ptr %256, align 2, !tbaa !9
  %258 = getelementptr inbounds i8, ptr %246, i64 2
  %259 = getelementptr inbounds i8, ptr %256, i64 2
  br label %260

260:                                              ; preds = %253, %249, %244
  %261 = phi ptr [ %259, %253 ], [ %252, %249 ], [ %245, %244 ]
  %262 = phi ptr [ %258, %253 ], [ %250, %249 ], [ %246, %244 ]
  %263 = getelementptr inbounds i8, ptr %247, i64 1
  br label %244, !llvm.loop !11

264:                                              ; preds = %244
  %265 = load i8, ptr %6, align 1, !tbaa !38
  %266 = zext i8 %265 to i32
  %267 = icmp slt i32 %242, %266
  br i1 %267, label %268, label %269

268:                                              ; preds = %264
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.10) #10
  br label %400

269:                                              ; preds = %264
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %5) #9
  br label %270

270:                                              ; preds = %286, %269
  %271 = phi ptr [ %5, %269 ], [ %287, %286 ]
  %272 = phi ptr [ %241, %269 ], [ %288, %286 ]
  %273 = phi ptr [ @.str.5, %269 ], [ %289, %286 ]
  %274 = load i8, ptr %273, align 1, !tbaa !6
  switch i8 %274, label %286 [
    i8 0, label %290
    i8 98, label %275
    i8 119, label %279
  ]

275:                                              ; preds = %270
  %276 = getelementptr inbounds i8, ptr %272, i64 1
  %277 = load i8, ptr %272, align 1, !tbaa !6
  %278 = getelementptr inbounds i8, ptr %271, i64 1
  store i8 %277, ptr %271, align 1, !tbaa !6
  br label %286

279:                                              ; preds = %270
  %280 = ptrtoint ptr %271 to i64
  %281 = and i64 %280, 1
  %282 = getelementptr inbounds i8, ptr %271, i64 %281
  %283 = load i16, ptr %272, align 1
  store i16 %283, ptr %282, align 2, !tbaa !9
  %284 = getelementptr inbounds i8, ptr %272, i64 2
  %285 = getelementptr inbounds i8, ptr %282, i64 2
  br label %286

286:                                              ; preds = %279, %275, %270
  %287 = phi ptr [ %285, %279 ], [ %278, %275 ], [ %271, %270 ]
  %288 = phi ptr [ %284, %279 ], [ %276, %275 ], [ %272, %270 ]
  %289 = getelementptr inbounds i8, ptr %273, i64 1
  br label %270, !llvm.loop !11

290:                                              ; preds = %270
  %291 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %236, i64 %240
  %292 = load i8, ptr %5, align 1, !tbaa !38
  %293 = zext i8 %292 to i32
  %294 = icmp slt i32 %242, %293
  br i1 %294, label %295, label %296

295:                                              ; preds = %290
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.10) #10
  br label %375

296:                                              ; preds = %290
  %297 = load i8, ptr %35, align 1, !tbaa !45
  %298 = icmp eq i8 %297, 5
  br i1 %298, label %301, label %299

299:                                              ; preds = %296
  %300 = zext i8 %297 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.11, i32 noundef %300, i32 noundef 5) #10
  br label %377

301:                                              ; preds = %296
  %302 = icmp ugt i8 %292, 8
  br i1 %302, label %305, label %303

303:                                              ; preds = %301
  %304 = icmp ugt i8 %292, 6
  br i1 %304, label %305, label %310

305:                                              ; preds = %303, %301
  %306 = phi ptr [ @.str.12, %301 ], [ @.str.13, %303 ]
  %307 = call i32 @usbi_parse_descriptor(ptr noundef %241, ptr noundef nonnull %306, ptr noundef nonnull %291, i32 noundef %3) #12
  %308 = load i8, ptr %5, align 1, !tbaa !38
  %309 = zext i8 %308 to i32
  br label %310

310:                                              ; preds = %305, %303
  %311 = phi i32 [ %309, %305 ], [ %293, %303 ]
  %312 = phi i8 [ %308, %305 ], [ %292, %303 ]
  %313 = zext i8 %312 to i64
  %314 = getelementptr inbounds i8, ptr %241, i64 %313
  %315 = sub nsw i32 %242, %311
  %316 = icmp sgt i32 %315, 1
  br i1 %316, label %317, label %354

317:                                              ; preds = %310, %348
  %318 = phi i32 [ %352, %348 ], [ %311, %310 ]
  %319 = phi ptr [ %350, %348 ], [ %314, %310 ]
  %320 = phi i32 [ %351, %348 ], [ %315, %310 ]
  br label %321

321:                                              ; preds = %337, %317
  %322 = phi ptr [ %338, %337 ], [ %5, %317 ]
  %323 = phi ptr [ %339, %337 ], [ %319, %317 ]
  %324 = phi ptr [ %340, %337 ], [ @.str.5, %317 ]
  %325 = load i8, ptr %324, align 1, !tbaa !6
  switch i8 %325, label %337 [
    i8 0, label %341
    i8 98, label %326
    i8 119, label %330
  ]

326:                                              ; preds = %321
  %327 = getelementptr inbounds i8, ptr %323, i64 1
  %328 = load i8, ptr %323, align 1, !tbaa !6
  %329 = getelementptr inbounds i8, ptr %322, i64 1
  store i8 %328, ptr %322, align 1, !tbaa !6
  br label %337

330:                                              ; preds = %321
  %331 = ptrtoint ptr %322 to i64
  %332 = and i64 %331, 1
  %333 = getelementptr inbounds i8, ptr %322, i64 %332
  %334 = load i16, ptr %323, align 1
  store i16 %334, ptr %333, align 2, !tbaa !9
  %335 = getelementptr inbounds i8, ptr %323, i64 2
  %336 = getelementptr inbounds i8, ptr %333, i64 2
  br label %337

337:                                              ; preds = %330, %326, %321
  %338 = phi ptr [ %336, %330 ], [ %329, %326 ], [ %322, %321 ]
  %339 = phi ptr [ %335, %330 ], [ %327, %326 ], [ %323, %321 ]
  %340 = getelementptr inbounds i8, ptr %324, i64 1
  br label %321, !llvm.loop !11

341:                                              ; preds = %321
  %342 = load i8, ptr %5, align 1, !tbaa !38
  %343 = zext i8 %342 to i32
  %344 = icmp ult i8 %342, 2
  br i1 %344, label %345, label %346

345:                                              ; preds = %341
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.14, i32 noundef %343) #10
  br label %375

346:                                              ; preds = %341
  %347 = load i8, ptr %35, align 1
  switch i8 %347, label %348 [
    i8 5, label %354
    i8 4, label %354
    i8 2, label %354
    i8 1, label %354
  ]

348:                                              ; preds = %346
  %349 = zext i8 %342 to i64
  %350 = getelementptr inbounds i8, ptr %319, i64 %349
  %351 = sub nsw i32 %320, %343
  %352 = add nuw nsw i32 %318, %343
  %353 = icmp sgt i32 %351, 1
  br i1 %353, label %317, label %354, !llvm.loop !46

354:                                              ; preds = %348, %346, %346, %346, %346, %310
  %355 = phi ptr [ %314, %310 ], [ %319, %346 ], [ %319, %346 ], [ %319, %346 ], [ %319, %346 ], [ %350, %348 ]
  %356 = phi i32 [ %311, %310 ], [ %318, %346 ], [ %318, %346 ], [ %318, %346 ], [ %318, %346 ], [ %352, %348 ]
  %357 = ptrtoint ptr %355 to i64
  %358 = ptrtoint ptr %314 to i64
  %359 = sub i64 %357, %358
  %360 = trunc i64 %359 to i32
  %361 = icmp eq i32 %360, 0
  br i1 %361, label %362, label %365

362:                                              ; preds = %354
  %363 = getelementptr inbounds i8, ptr %291, i64 16
  store ptr null, ptr %363, align 8, !tbaa !47
  %364 = getelementptr inbounds i8, ptr %291, i64 24
  store i32 0, ptr %364, align 8, !tbaa !49
  br label %377

365:                                              ; preds = %354
  %366 = shl i64 %359, 32
  %367 = ashr exact i64 %366, 32
  %368 = call ptr @malloc(i64 noundef %367) #11
  %369 = getelementptr inbounds i8, ptr %291, i64 16
  store ptr %368, ptr %369, align 8, !tbaa !47
  %370 = icmp eq ptr %368, null
  br i1 %370, label %371, label %373

371:                                              ; preds = %365
  %372 = getelementptr inbounds i8, ptr %291, i64 24
  store i32 0, ptr %372, align 8, !tbaa !49
  br label %375

373:                                              ; preds = %365
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %368, ptr noundef align 1 %314, i64 noundef %367, i1 noundef false) #10
  %374 = getelementptr inbounds i8, ptr %291, i64 24
  store i32 %360, ptr %374, align 8, !tbaa !49
  br label %377

375:                                              ; preds = %371, %345, %295
  %376 = phi i32 [ -11, %371 ], [ -1, %345 ], [ -1, %295 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %5) #9
  br label %400

377:                                              ; preds = %373, %362, %299
  %378 = phi i32 [ 0, %299 ], [ %356, %373 ], [ %356, %362 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %5) #9
  %379 = zext nneg i32 %378 to i64
  %380 = getelementptr inbounds i8, ptr %241, i64 %379
  %381 = add nsw i32 %378, %243
  %382 = sub nsw i32 %242, %378
  %383 = add nuw nsw i64 %240, 1
  %384 = load i8, ptr %226, align 4, !tbaa !43
  %385 = zext i8 %384 to i64
  %386 = icmp ult i64 %383, %385
  br i1 %386, label %239, label %387, !llvm.loop !50

387:                                              ; preds = %377, %231
  %388 = phi i32 [ %185, %231 ], [ %381, %377 ]
  %389 = phi i32 [ %186, %231 ], [ %382, %377 ]
  %390 = phi ptr [ %187, %231 ], [ %380, %377 ]
  %391 = icmp slt i32 %389, 9
  br i1 %391, label %402, label %392

392:                                              ; preds = %387
  %393 = getelementptr inbounds i8, ptr %390, i64 1
  %394 = load i8, ptr %393, align 1, !tbaa !51
  %395 = icmp eq i8 %394, 4
  br i1 %395, label %396, label %402

396:                                              ; preds = %392
  %397 = getelementptr inbounds i8, ptr %390, i64 3
  %398 = load i8, ptr %397, align 1, !tbaa !52
  %399 = icmp eq i8 %398, 0
  br i1 %399, label %402, label %98

400:                                              ; preds = %103, %194, %233, %175, %229, %268, %375
  %401 = phi i32 [ -1, %229 ], [ -1, %175 ], [ %376, %375 ], [ -1, %268 ], [ -11, %233 ], [ -11, %194 ], [ -11, %103 ]
  call fastcc void @clear_interface(ptr noundef nonnull %96) #12
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %6) #9
  br label %413

402:                                              ; preds = %98, %221, %387, %392, %396
  %403 = phi i32 [ %388, %396 ], [ %185, %221 ], [ %388, %392 ], [ %388, %387 ], [ %99, %98 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %6) #9
  %404 = icmp slt i32 %403, 0
  br i1 %404, label %413, label %405

405:                                              ; preds = %402
  %406 = zext nneg i32 %403 to i64
  %407 = getelementptr inbounds i8, ptr %80, i64 %406
  %408 = sub nsw i32 %79, %403
  %409 = add nuw nsw i64 %37, 1
  %410 = load i8, ptr %12, align 4, !tbaa !27
  %411 = zext i8 %410 to i64
  %412 = icmp ult i64 %409, %411
  br i1 %412, label %36, label %415, !llvm.loop !53

413:                                              ; preds = %89, %402, %70, %400
  %414 = phi i32 [ %401, %400 ], [ -1, %70 ], [ -11, %89 ], [ %403, %402 ]
  call fastcc void @clear_configuration(ptr noundef nonnull %1) #12
  br label %415

415:                                              ; preds = %405, %23, %17, %413, %15
  %416 = phi i32 [ -1, %15 ], [ %414, %413 ], [ -11, %17 ], [ %26, %23 ], [ %408, %405 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %7) #9
  ret i32 %416
}

; Function Attrs: optsize
declare void @usbi_log(ptr noundef, i32 noundef, ptr noundef, ptr noundef, ...) local_unnamed_addr #4

; Function Attrs: mustprogress nounwind optsize willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr nocapture noundef) local_unnamed_addr #5

; Function Attrs: nounwind optsize uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_config_descriptor(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2) local_unnamed_addr #2 {
  %4 = alloca [8 x i8], align 1
  %5 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %4) #9
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %5) #9
  store i32 0, ptr %5, align 4, !tbaa !13
  %6 = getelementptr inbounds i8, ptr %0, i64 82
  %7 = load i8, ptr %6, align 2, !tbaa !54
  %8 = icmp ugt i8 %7, %1
  br i1 %8, label %9, label %47

9:                                                ; preds = %3
  %10 = tail call dereferenceable_or_null(40) ptr @malloc(i64 noundef 40) #11
  %11 = icmp eq ptr %10, null
  br i1 %11, label %47, label %12

12:                                               ; preds = %9
  %13 = load ptr, ptr @usbi_backend, align 8, !tbaa !15
  %14 = getelementptr inbounds i8, ptr %13, i64 64
  %15 = load ptr, ptr %14, align 8, !tbaa !55
  %16 = call i32 %15(ptr noundef nonnull %0, i8 noundef zeroext %1, ptr noundef nonnull %4, i64 noundef 8, ptr noundef nonnull %5) #10
  %17 = icmp slt i32 %16, 0
  br i1 %17, label %43, label %18

18:                                               ; preds = %12
  %19 = load i32, ptr %5, align 4, !tbaa !13
  %20 = call i32 @usbi_parse_descriptor(ptr noundef nonnull %4, ptr noundef nonnull @.str, ptr noundef nonnull %10, i32 noundef %19) #12
  %21 = getelementptr inbounds i8, ptr %10, i64 2
  %22 = load i16, ptr %21, align 2, !tbaa !21
  %23 = zext i16 %22 to i64
  %24 = call ptr @malloc(i64 noundef %23) #11
  %25 = icmp eq ptr %24, null
  br i1 %25, label %43, label %26

26:                                               ; preds = %18
  store i32 0, ptr %5, align 4, !tbaa !13
  %27 = load ptr, ptr %14, align 8, !tbaa !55
  %28 = call i32 %27(ptr noundef nonnull %0, i8 noundef zeroext %1, ptr noundef nonnull %24, i64 noundef %23, ptr noundef nonnull %5) #10
  %29 = icmp slt i32 %28, 0
  br i1 %29, label %45, label %30

30:                                               ; preds = %26
  %31 = getelementptr inbounds i8, ptr %0, i64 72
  %32 = load ptr, ptr %31, align 8, !tbaa !23
  %33 = load i32, ptr %5, align 4, !tbaa !13
  %34 = call fastcc i32 @parse_configuration(ptr noundef %32, ptr noundef nonnull %10, ptr noundef nonnull %24, i32 noundef %33) #12
  %35 = icmp slt i32 %34, 0
  br i1 %35, label %36, label %38

36:                                               ; preds = %30
  %37 = load ptr, ptr %31, align 8, !tbaa !23
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %37, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.libusb_get_config_descriptor, ptr noundef nonnull @.str.1, i32 noundef %34) #10
  br label %45

38:                                               ; preds = %30
  %39 = icmp eq i32 %34, 0
  br i1 %39, label %42, label %40

40:                                               ; preds = %38
  %41 = load ptr, ptr %31, align 8, !tbaa !23
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %41, i32 noundef 2, ptr noundef nonnull @__FUNCTION__.libusb_get_config_descriptor, ptr noundef nonnull @.str.2) #10
  br label %42

42:                                               ; preds = %38, %40
  call void @free(ptr noundef nonnull %24) #12
  store ptr %10, ptr %2, align 8, !tbaa !15
  br label %47

43:                                               ; preds = %12, %18
  %44 = phi i32 [ -11, %18 ], [ %16, %12 ]
  call void @free(ptr noundef nonnull %10) #12
  br label %47

45:                                               ; preds = %36, %26
  %46 = phi i32 [ %28, %26 ], [ %34, %36 ]
  call void @free(ptr noundef nonnull %10) #12
  call void @free(ptr noundef nonnull %24) #12
  br label %47

47:                                               ; preds = %43, %45, %9, %3, %42
  %48 = phi i32 [ 0, %42 ], [ -5, %3 ], [ -11, %9 ], [ %46, %45 ], [ %44, %43 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #9
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %4) #9
  ret i32 %48
}

; Function Attrs: nounwind optsize uwtable
define hidden i32 @usbi_get_config_index_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2) local_unnamed_addr #2 {
  %4 = alloca [6 x i8], align 1
  %5 = alloca i32, align 4
  %6 = getelementptr inbounds i8, ptr %0, i64 82
  %7 = load i8, ptr %6, align 2, !tbaa !54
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
  %15 = load ptr, ptr %11, align 8, !tbaa !55
  %16 = call i32 %15(ptr noundef nonnull %0, i8 noundef zeroext %14, ptr noundef nonnull %4, i64 noundef 6, ptr noundef nonnull %5) #10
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
  %27 = load i8, ptr %6, align 2, !tbaa !54
  %28 = icmp ult i8 %26, %27
  br i1 %28, label %13, label %29, !llvm.loop !56

29:                                               ; preds = %25, %3
  store i32 -1, ptr %2, align 4, !tbaa !13
  br label %30

30:                                               ; preds = %23, %29
  %31 = phi i32 [ 0, %29 ], [ %24, %23 ]
  ret i32 %31
}

; Function Attrs: nounwind optsize uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_config_descriptor_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2) local_unnamed_addr #2 {
  %4 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %4) #9
  %5 = call i32 @usbi_get_config_index_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr noundef nonnull %4) #12
  %6 = icmp slt i32 %5, 0
  br i1 %6, label %13, label %7

7:                                                ; preds = %3
  %8 = load i32, ptr %4, align 4, !tbaa !13
  %9 = icmp eq i32 %8, -1
  br i1 %9, label %13, label %10

10:                                               ; preds = %7
  %11 = trunc i32 %8 to i8
  %12 = tail call i32 @libusb_get_config_descriptor(ptr noundef %0, i8 noundef zeroext %11, ptr noundef %2) #12
  br label %13

13:                                               ; preds = %7, %3, %10
  %14 = phi i32 [ %12, %10 ], [ %5, %3 ], [ -5, %7 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %4) #9
  ret i32 %14
}

; Function Attrs: nounwind optsize uwtable
define void @libusb_free_config_descriptor(ptr noundef %0) local_unnamed_addr #2 {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %4, label %3

3:                                                ; preds = %1
  tail call fastcc void @clear_configuration(ptr noundef nonnull %0) #12
  tail call void @free(ptr noundef nonnull %0) #12
  br label %4

4:                                                ; preds = %1, %3
  ret void
}

; Function Attrs: nounwind optsize uwtable
define internal fastcc void @clear_configuration(ptr nocapture noundef readonly %0) unnamed_addr #2 {
  %2 = getelementptr inbounds i8, ptr %0, i64 16
  %3 = load ptr, ptr %2, align 8, !tbaa !28
  %4 = icmp eq ptr %3, null
  br i1 %4, label %21, label %5

5:                                                ; preds = %1
  %6 = getelementptr inbounds i8, ptr %0, i64 4
  %7 = load i8, ptr %6, align 4, !tbaa !27
  %8 = icmp eq i8 %7, 0
  br i1 %8, label %19, label %9

9:                                                ; preds = %5, %9
  %10 = phi i64 [ %13, %9 ], [ 0, %5 ]
  %11 = load ptr, ptr %2, align 8, !tbaa !28
  %12 = getelementptr inbounds %struct.libusb_interface, ptr %11, i64 %10
  tail call fastcc void @clear_interface(ptr noundef %12) #12
  %13 = add nuw nsw i64 %10, 1
  %14 = load i8, ptr %6, align 4, !tbaa !27
  %15 = zext i8 %14 to i64
  %16 = icmp ult i64 %13, %15
  br i1 %16, label %9, label %17, !llvm.loop !57

17:                                               ; preds = %9
  %18 = load ptr, ptr %2, align 8, !tbaa !28
  br label %19

19:                                               ; preds = %17, %5
  %20 = phi ptr [ %18, %17 ], [ %3, %5 ]
  tail call void @free(ptr noundef %20) #12
  br label %21

21:                                               ; preds = %19, %1
  %22 = getelementptr inbounds i8, ptr %0, i64 24
  %23 = load ptr, ptr %22, align 8, !tbaa !30
  %24 = icmp eq ptr %23, null
  br i1 %24, label %26, label %25

25:                                               ; preds = %21
  tail call void @free(ptr noundef nonnull %23) #12
  br label %26

26:                                               ; preds = %25, %21
  ret void
}

; Function Attrs: nounwind optsize uwtable
define i32 @libusb_get_string_descriptor_ascii(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2, i32 noundef %3) local_unnamed_addr #2 {
  %5 = alloca [255 x i8], align 16
  call void @llvm.lifetime.start.p0(i64 255, ptr nonnull %5) #9
  %6 = icmp eq i8 %1, 0
  br i1 %6, label %59, label %7

7:                                                ; preds = %4
  %8 = call i32 @libusb_control_transfer(ptr noundef %0, i8 noundef zeroext -128, i8 noundef zeroext 6, i16 noundef zeroext 768, i16 noundef zeroext 0, ptr noundef nonnull %5, i16 noundef zeroext 255, i32 noundef 1000) #10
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
  %17 = call i32 @libusb_control_transfer(ptr noundef %0, i8 noundef zeroext -128, i8 noundef zeroext 6, i16 noundef zeroext %16, i16 noundef zeroext %14, ptr noundef nonnull %5, i16 noundef zeroext 255, i32 noundef 1000) #10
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
  store i8 %46, ptr %47, align 1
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

; Function Attrs: mustprogress nounwind optsize willreturn allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite)
declare noalias noundef ptr @realloc(ptr allocptr nocapture noundef, i64 noundef) local_unnamed_addr #6

; Function Attrs: nounwind optsize uwtable
define internal fastcc void @clear_interface(ptr nocapture noundef %0) unnamed_addr #2 {
  %2 = load ptr, ptr %0, align 8, !tbaa !35
  %3 = icmp eq ptr %2, null
  br i1 %3, label %51, label %4

4:                                                ; preds = %1
  %5 = getelementptr inbounds i8, ptr %0, i64 8
  %6 = load i32, ptr %5, align 8, !tbaa !33
  %7 = icmp sgt i32 %6, 0
  br i1 %7, label %8, label %49

8:                                                ; preds = %4, %42
  %9 = phi i64 [ %43, %42 ], [ 0, %4 ]
  %10 = load ptr, ptr %0, align 8, !tbaa !35
  %11 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %10, i64 %9
  %12 = getelementptr inbounds i8, ptr %11, i64 24
  %13 = load ptr, ptr %12, align 8, !tbaa !41
  %14 = icmp eq ptr %13, null
  br i1 %14, label %16, label %15

15:                                               ; preds = %8
  tail call void @free(ptr noundef nonnull %13) #12
  br label %16

16:                                               ; preds = %15, %8
  %17 = getelementptr inbounds i8, ptr %11, i64 16
  %18 = load ptr, ptr %17, align 8, !tbaa !44
  %19 = icmp eq ptr %18, null
  br i1 %19, label %42, label %20

20:                                               ; preds = %16
  %21 = getelementptr inbounds i8, ptr %11, i64 4
  %22 = load i8, ptr %21, align 4, !tbaa !43
  %23 = icmp eq i8 %22, 0
  br i1 %23, label %40, label %24

24:                                               ; preds = %20, %33
  %25 = phi i8 [ %34, %33 ], [ %22, %20 ]
  %26 = phi i64 [ %35, %33 ], [ 0, %20 ]
  %27 = load ptr, ptr %17, align 8, !tbaa !44
  %28 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %27, i64 %26, i32 8
  %29 = load ptr, ptr %28, align 8, !tbaa !47
  %30 = icmp eq ptr %29, null
  br i1 %30, label %33, label %31

31:                                               ; preds = %24
  tail call void @free(ptr noundef nonnull %29) #12
  %32 = load i8, ptr %21, align 4, !tbaa !43
  br label %33

33:                                               ; preds = %24, %31
  %34 = phi i8 [ %25, %24 ], [ %32, %31 ]
  %35 = add nuw nsw i64 %26, 1
  %36 = zext i8 %34 to i64
  %37 = icmp ult i64 %35, %36
  br i1 %37, label %24, label %38, !llvm.loop !59

38:                                               ; preds = %33
  %39 = load ptr, ptr %17, align 8, !tbaa !44
  br label %40

40:                                               ; preds = %38, %20
  %41 = phi ptr [ %39, %38 ], [ %18, %20 ]
  tail call void @free(ptr noundef %41) #12
  br label %42

42:                                               ; preds = %40, %16
  %43 = add nuw nsw i64 %9, 1
  %44 = load i32, ptr %5, align 8, !tbaa !33
  %45 = sext i32 %44 to i64
  %46 = icmp slt i64 %43, %45
  br i1 %46, label %8, label %47, !llvm.loop !60

47:                                               ; preds = %42
  %48 = load ptr, ptr %0, align 8, !tbaa !35
  br label %49

49:                                               ; preds = %47, %4
  %50 = phi ptr [ %48, %47 ], [ %2, %4 ]
  tail call void @free(ptr noundef %50) #12
  store ptr null, ptr %0, align 8, !tbaa !35
  br label %51

51:                                               ; preds = %49, %1
  ret void
}

; Function Attrs: optsize
declare i32 @libusb_control_transfer(ptr noundef, i8 noundef zeroext, i8 noundef zeroext, i16 noundef zeroext, i16 noundef zeroext, ptr noundef, i16 noundef zeroext, i32 noundef) local_unnamed_addr #4

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg) #7

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias nocapture writeonly, ptr noalias nocapture readonly, i64, i1 immarg) #8

attributes #0 = { nofree nounwind optsize memory(readwrite, inaccessiblemem: none) uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind optsize uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #3 = { mustprogress nofree nounwind optsize willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #4 = { optsize "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nounwind optsize willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #6 = { mustprogress nounwind optsize willreturn allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #7 = { nocallback nofree nounwind willreturn memory(argmem: write) }
attributes #8 = { nocallback nofree nounwind willreturn memory(argmem: readwrite) }
attributes #9 = { nounwind }
attributes #10 = { nounwind optsize }
attributes #11 = { optsize allocsize(0) }
attributes #12 = { optsize }
attributes #13 = { optsize allocsize(1) }

!llvm.module.flags = !{!0, !1, !2, !3, !4}
!llvm.ident = !{!5}

!0 = !{i32 2, !"SDK Version", [2 x i32] [i32 15, i32 5]}
!1 = !{i32 1, !"wchar_size", i32 4}
!2 = !{i32 8, !"PIC Level", i32 2}
!3 = !{i32 7, !"uwtable", i32 2}
!4 = !{i32 7, !"frame-pointer", i32 2}
!5 = !{!"Apple clang version 17.0.0 (clang-1700.0.13.5)"}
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
!32 = distinct !{!32, !12}
!33 = !{!34, !14, i64 8}
!34 = !{!"libusb_interface", !16, i64 0, !14, i64 8}
!35 = !{!34, !16, i64 0}
!36 = !{!37, !7, i64 0}
!37 = !{!"libusb_interface_descriptor", !7, i64 0, !7, i64 1, !7, i64 2, !7, i64 3, !7, i64 4, !7, i64 5, !7, i64 6, !7, i64 7, !7, i64 8, !16, i64 16, !16, i64 24, !14, i64 32}
!38 = !{!39, !7, i64 0}
!39 = !{!"usb_descriptor_header", !7, i64 0, !7, i64 1}
!40 = distinct !{!40, !12}
!41 = !{!37, !16, i64 24}
!42 = !{!37, !14, i64 32}
!43 = !{!37, !7, i64 4}
!44 = !{!37, !16, i64 16}
!45 = !{!39, !7, i64 1}
!46 = distinct !{!46, !12}
!47 = !{!48, !16, i64 16}
!48 = !{!"libusb_endpoint_descriptor", !7, i64 0, !7, i64 1, !7, i64 2, !7, i64 3, !10, i64 4, !7, i64 6, !7, i64 7, !7, i64 8, !16, i64 16, !14, i64 24}
!49 = !{!48, !14, i64 24}
!50 = distinct !{!50, !12}
!51 = !{!37, !7, i64 1}
!52 = !{!37, !7, i64 3}
!53 = distinct !{!53, !12}
!54 = !{!24, !7, i64 82}
!55 = !{!18, !16, i64 64}
!56 = distinct !{!56, !12}
!57 = distinct !{!57, !12}
!58 = distinct !{!58, !12}
!59 = distinct !{!59, !12}
!60 = distinct !{!60, !12}
