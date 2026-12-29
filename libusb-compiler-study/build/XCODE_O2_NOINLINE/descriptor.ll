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

; Function Attrs: nofree noinline nounwind memory(readwrite, inaccessiblemem: none) uwtable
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

; Function Attrs: noinline nounwind uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_device_descriptor(ptr noundef %0, ptr noundef %1) local_unnamed_addr #2 {
  %3 = alloca [18 x i8], align 16
  %4 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(i64 18, ptr nonnull %3) #10
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %4) #10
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
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %4) #10
  call void @llvm.lifetime.end.p0(i64 18, ptr nonnull %3) #10
  ret i32 %12
}

; Function Attrs: noinline nounwind uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_active_config_descriptor(ptr noundef %0, ptr nocapture noundef writeonly %1) local_unnamed_addr #2 {
  %3 = alloca [8 x i8], align 1
  %4 = alloca i32, align 4
  %5 = tail call dereferenceable_or_null(40) ptr @malloc(i64 noundef 40) #11
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %3) #10
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %4) #10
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
  %15 = call i32 @usbi_parse_descriptor(ptr noundef nonnull %3, ptr noundef nonnull @.str, ptr noundef nonnull %5, i32 noundef %14)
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
  %29 = call fastcc i32 @parse_configuration(ptr noundef %27, ptr noundef nonnull %5, ptr noundef nonnull %19, i32 noundef %28)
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
  call void @free(ptr noundef nonnull %19)
  store ptr %5, ptr %1, align 8, !tbaa !15
  br label %42

38:                                               ; preds = %7, %13
  %39 = phi i32 [ -11, %13 ], [ %11, %7 ]
  call void @free(ptr noundef nonnull %5)
  br label %42

40:                                               ; preds = %31, %21
  %41 = phi i32 [ %23, %21 ], [ %29, %31 ]
  call void @free(ptr noundef nonnull %5)
  call void @free(ptr noundef nonnull %19)
  br label %42

42:                                               ; preds = %38, %40, %2, %37
  %43 = phi i32 [ 0, %37 ], [ -11, %2 ], [ %41, %40 ], [ %39, %38 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %4) #10
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3) #10
  ret i32 %43
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #3

; Function Attrs: noinline nounwind uwtable
define internal fastcc i32 @parse_configuration(ptr noundef %0, ptr noundef %1, ptr noundef %2, i32 noundef %3) unnamed_addr #2 {
  %5 = alloca %struct.usb_descriptor_header, align 1
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %5) #10
  %6 = tail call i32 @usbi_parse_descriptor(ptr noundef %2, ptr noundef nonnull @.str.3, ptr noundef %1, i32 noundef %3)
  %7 = getelementptr inbounds i8, ptr %1, i64 2
  %8 = load i16, ptr %7, align 2, !tbaa !21
  %9 = zext i16 %8 to i32
  %10 = getelementptr inbounds i8, ptr %1, i64 4
  %11 = load i8, ptr %10, align 4, !tbaa !27
  %12 = icmp ugt i8 %11, 32
  br i1 %12, label %13, label %15

13:                                               ; preds = %4
  %14 = zext i8 %11 to i32
  tail call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_configuration, ptr noundef nonnull @.str.4, i32 noundef %14) #10
  br label %85

15:                                               ; preds = %4
  %16 = zext nneg i8 %11 to i64
  %17 = shl nuw nsw i64 %16, 4
  %18 = tail call ptr @malloc(i64 noundef %17) #11
  %19 = getelementptr inbounds i8, ptr %1, i64 16
  store ptr %18, ptr %19, align 8, !tbaa !28
  %20 = icmp eq ptr %18, null
  br i1 %20, label %85, label %21

21:                                               ; preds = %15
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %18, i8 noundef 0, i64 noundef %17, i1 noundef false) #10
  %22 = load i8, ptr %1, align 8, !tbaa !29
  %23 = zext i8 %22 to i32
  %24 = sub nsw i32 %9, %23
  %25 = getelementptr inbounds i8, ptr %1, i64 24
  store ptr null, ptr %25, align 8, !tbaa !30
  %26 = getelementptr inbounds i8, ptr %1, i64 32
  store i32 0, ptr %26, align 8, !tbaa !31
  %27 = icmp eq i8 %11, 0
  br i1 %27, label %85, label %28

28:                                               ; preds = %21
  %29 = zext i8 %22 to i64
  %30 = getelementptr inbounds i8, ptr %2, i64 %29
  %31 = getelementptr inbounds i8, ptr %5, i64 1
  br label %32

32:                                               ; preds = %28, %75
  %33 = phi i64 [ 0, %28 ], [ %79, %75 ]
  %34 = phi ptr [ %30, %28 ], [ %77, %75 ]
  %35 = phi i32 [ %24, %28 ], [ %78, %75 ]
  %36 = icmp sgt i32 %35, 1
  br i1 %36, label %37, label %54

37:                                               ; preds = %32, %49
  %38 = phi ptr [ %51, %49 ], [ %34, %32 ]
  %39 = phi i32 [ %52, %49 ], [ %35, %32 ]
  %40 = call i32 @usbi_parse_descriptor(ptr noundef %38, ptr noundef nonnull @.str.5, ptr noundef nonnull %5, i32 noundef 0)
  %41 = load i8, ptr %5, align 1, !tbaa !32
  %42 = zext i8 %41 to i32
  %43 = icmp ult i32 %39, %42
  %44 = icmp ult i8 %41, 2
  %45 = or i1 %44, %43
  br i1 %45, label %46, label %47

46:                                               ; preds = %37
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_configuration, ptr noundef nonnull @.str.6, i32 noundef %42) #10
  br label %83

47:                                               ; preds = %37
  %48 = load i8, ptr %31, align 1, !tbaa !34
  switch i8 %48, label %49 [
    i8 5, label %54
    i8 4, label %54
    i8 2, label %54
    i8 1, label %54
  ]

49:                                               ; preds = %47
  %50 = zext i8 %41 to i64
  %51 = getelementptr inbounds i8, ptr %38, i64 %50
  %52 = sub nsw i32 %39, %42
  %53 = icmp sgt i32 %52, 1
  br i1 %53, label %37, label %54, !llvm.loop !35

54:                                               ; preds = %49, %47, %47, %47, %47, %32
  %55 = phi i32 [ %35, %32 ], [ %39, %47 ], [ %39, %47 ], [ %39, %47 ], [ %39, %47 ], [ %52, %49 ]
  %56 = phi ptr [ %34, %32 ], [ %38, %47 ], [ %38, %47 ], [ %38, %47 ], [ %38, %47 ], [ %51, %49 ]
  %57 = ptrtoint ptr %56 to i64
  %58 = ptrtoint ptr %34 to i64
  %59 = sub i64 %57, %58
  %60 = trunc i64 %59 to i32
  %61 = icmp eq i32 %60, 0
  br i1 %61, label %71, label %62

62:                                               ; preds = %54
  %63 = load i32, ptr %26, align 8, !tbaa !31
  %64 = icmp eq i32 %63, 0
  br i1 %64, label %65, label %71

65:                                               ; preds = %62
  %66 = shl i64 %59, 32
  %67 = ashr exact i64 %66, 32
  %68 = call ptr @malloc(i64 noundef %67) #11
  store ptr %68, ptr %25, align 8, !tbaa !30
  %69 = icmp eq ptr %68, null
  br i1 %69, label %83, label %70

70:                                               ; preds = %65
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %68, ptr noundef align 1 %34, i64 noundef %67, i1 noundef false) #10
  store i32 %60, ptr %26, align 8, !tbaa !31
  br label %71

71:                                               ; preds = %62, %70, %54
  %72 = getelementptr inbounds %struct.libusb_interface, ptr %18, i64 %33
  %73 = call fastcc i32 @parse_interface(ptr noundef %0, ptr noundef nonnull %72, ptr noundef %56, i32 noundef %55, i32 noundef %3)
  %74 = icmp slt i32 %73, 0
  br i1 %74, label %83, label %75

75:                                               ; preds = %71
  %76 = zext nneg i32 %73 to i64
  %77 = getelementptr inbounds i8, ptr %56, i64 %76
  %78 = sub nsw i32 %55, %73
  %79 = add nuw nsw i64 %33, 1
  %80 = load i8, ptr %10, align 4, !tbaa !27
  %81 = zext i8 %80 to i64
  %82 = icmp ult i64 %79, %81
  br i1 %82, label %32, label %85, !llvm.loop !36

83:                                               ; preds = %65, %71, %46
  %84 = phi i32 [ -1, %46 ], [ -11, %65 ], [ %73, %71 ]
  call fastcc void @clear_configuration(ptr noundef nonnull %1)
  br label %85

85:                                               ; preds = %75, %21, %15, %83, %13
  %86 = phi i32 [ -1, %13 ], [ %84, %83 ], [ -11, %15 ], [ %24, %21 ], [ %78, %75 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %5) #10
  ret i32 %86
}

declare void @usbi_log(ptr noundef, i32 noundef, ptr noundef, ptr noundef, ...) local_unnamed_addr #4

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr nocapture noundef) local_unnamed_addr #5

; Function Attrs: noinline nounwind uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_config_descriptor(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2) local_unnamed_addr #2 {
  %4 = alloca [8 x i8], align 1
  %5 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %4) #10
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %5) #10
  store i32 0, ptr %5, align 4, !tbaa !13
  %6 = getelementptr inbounds i8, ptr %0, i64 82
  %7 = load i8, ptr %6, align 2, !tbaa !37
  %8 = icmp ugt i8 %7, %1
  br i1 %8, label %9, label %47

9:                                                ; preds = %3
  %10 = tail call dereferenceable_or_null(40) ptr @malloc(i64 noundef 40) #11
  %11 = icmp eq ptr %10, null
  br i1 %11, label %47, label %12

12:                                               ; preds = %9
  %13 = load ptr, ptr @usbi_backend, align 8, !tbaa !15
  %14 = getelementptr inbounds i8, ptr %13, i64 64
  %15 = load ptr, ptr %14, align 8, !tbaa !38
  %16 = call i32 %15(ptr noundef nonnull %0, i8 noundef zeroext %1, ptr noundef nonnull %4, i64 noundef 8, ptr noundef nonnull %5) #10
  %17 = icmp slt i32 %16, 0
  br i1 %17, label %43, label %18

18:                                               ; preds = %12
  %19 = load i32, ptr %5, align 4, !tbaa !13
  %20 = call i32 @usbi_parse_descriptor(ptr noundef nonnull %4, ptr noundef nonnull @.str, ptr noundef nonnull %10, i32 noundef %19)
  %21 = getelementptr inbounds i8, ptr %10, i64 2
  %22 = load i16, ptr %21, align 2, !tbaa !21
  %23 = zext i16 %22 to i64
  %24 = call ptr @malloc(i64 noundef %23) #11
  %25 = icmp eq ptr %24, null
  br i1 %25, label %43, label %26

26:                                               ; preds = %18
  store i32 0, ptr %5, align 4, !tbaa !13
  %27 = load ptr, ptr %14, align 8, !tbaa !38
  %28 = call i32 %27(ptr noundef nonnull %0, i8 noundef zeroext %1, ptr noundef nonnull %24, i64 noundef %23, ptr noundef nonnull %5) #10
  %29 = icmp slt i32 %28, 0
  br i1 %29, label %45, label %30

30:                                               ; preds = %26
  %31 = getelementptr inbounds i8, ptr %0, i64 72
  %32 = load ptr, ptr %31, align 8, !tbaa !23
  %33 = load i32, ptr %5, align 4, !tbaa !13
  %34 = call fastcc i32 @parse_configuration(ptr noundef %32, ptr noundef nonnull %10, ptr noundef nonnull %24, i32 noundef %33)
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
  call void @free(ptr noundef nonnull %24)
  store ptr %10, ptr %2, align 8, !tbaa !15
  br label %47

43:                                               ; preds = %12, %18
  %44 = phi i32 [ -11, %18 ], [ %16, %12 ]
  call void @free(ptr noundef nonnull %10)
  br label %47

45:                                               ; preds = %36, %26
  %46 = phi i32 [ %28, %26 ], [ %34, %36 ]
  call void @free(ptr noundef nonnull %10)
  call void @free(ptr noundef nonnull %24)
  br label %47

47:                                               ; preds = %43, %45, %9, %3, %42
  %48 = phi i32 [ 0, %42 ], [ -5, %3 ], [ -11, %9 ], [ %46, %45 ], [ %44, %43 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #10
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %4) #10
  ret i32 %48
}

; Function Attrs: noinline nounwind uwtable
define hidden i32 @usbi_get_config_index_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2) local_unnamed_addr #2 {
  %4 = alloca [6 x i8], align 1
  %5 = alloca i32, align 4
  %6 = getelementptr inbounds i8, ptr %0, i64 82
  %7 = load i8, ptr %6, align 2, !tbaa !37
  %8 = icmp eq i8 %7, 0
  br i1 %8, label %29, label %9

9:                                                ; preds = %3
  %10 = load ptr, ptr @usbi_backend, align 8, !tbaa !15
  %11 = getelementptr inbounds i8, ptr %10, i64 64
  %12 = getelementptr inbounds i8, ptr %4, i64 5
  br label %13

13:                                               ; preds = %9, %25
  %14 = phi i8 [ 0, %9 ], [ %26, %25 ]
  call void @llvm.lifetime.start.p0(i64 6, ptr nonnull %4) #10
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %5) #10
  %15 = load ptr, ptr %11, align 8, !tbaa !38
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
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #10
  call void @llvm.lifetime.end.p0(i64 6, ptr nonnull %4) #10
  br label %30

25:                                               ; preds = %18
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %5) #10
  call void @llvm.lifetime.end.p0(i64 6, ptr nonnull %4) #10
  %26 = add nuw i8 %14, 1
  %27 = load i8, ptr %6, align 2, !tbaa !37
  %28 = icmp ult i8 %26, %27
  br i1 %28, label %13, label %29, !llvm.loop !39

29:                                               ; preds = %25, %3
  store i32 -1, ptr %2, align 4, !tbaa !13
  br label %30

30:                                               ; preds = %23, %29
  %31 = phi i32 [ 0, %29 ], [ %24, %23 ]
  ret i32 %31
}

; Function Attrs: noinline nounwind uwtable
define range(i32 -2147483648, 1) i32 @libusb_get_config_descriptor_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2) local_unnamed_addr #2 {
  %4 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %4) #10
  %5 = call i32 @usbi_get_config_index_by_value(ptr noundef %0, i8 noundef zeroext %1, ptr noundef nonnull %4)
  %6 = icmp slt i32 %5, 0
  br i1 %6, label %13, label %7

7:                                                ; preds = %3
  %8 = load i32, ptr %4, align 4, !tbaa !13
  %9 = icmp eq i32 %8, -1
  br i1 %9, label %13, label %10

10:                                               ; preds = %7
  %11 = trunc i32 %8 to i8
  %12 = tail call i32 @libusb_get_config_descriptor(ptr noundef %0, i8 noundef zeroext %11, ptr noundef %2)
  br label %13

13:                                               ; preds = %7, %3, %10
  %14 = phi i32 [ %12, %10 ], [ %5, %3 ], [ -5, %7 ]
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %4) #10
  ret i32 %14
}

; Function Attrs: noinline nounwind uwtable
define void @libusb_free_config_descriptor(ptr noundef %0) local_unnamed_addr #2 {
  %2 = icmp eq ptr %0, null
  br i1 %2, label %4, label %3

3:                                                ; preds = %1
  tail call fastcc void @clear_configuration(ptr noundef nonnull %0)
  tail call void @free(ptr noundef nonnull %0)
  br label %4

4:                                                ; preds = %1, %3
  ret void
}

; Function Attrs: noinline nounwind uwtable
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
  tail call fastcc void @clear_interface(ptr noundef %12)
  %13 = add nuw nsw i64 %10, 1
  %14 = load i8, ptr %6, align 4, !tbaa !27
  %15 = zext i8 %14 to i64
  %16 = icmp ult i64 %13, %15
  br i1 %16, label %9, label %17, !llvm.loop !40

17:                                               ; preds = %9
  %18 = load ptr, ptr %2, align 8, !tbaa !28
  br label %19

19:                                               ; preds = %17, %5
  %20 = phi ptr [ %18, %17 ], [ %3, %5 ]
  tail call void @free(ptr noundef %20)
  br label %21

21:                                               ; preds = %19, %1
  %22 = getelementptr inbounds i8, ptr %0, i64 24
  %23 = load ptr, ptr %22, align 8, !tbaa !30
  %24 = icmp eq ptr %23, null
  br i1 %24, label %26, label %25

25:                                               ; preds = %21
  tail call void @free(ptr noundef nonnull %23)
  br label %26

26:                                               ; preds = %25, %21
  ret void
}

; Function Attrs: noinline nounwind uwtable
define i32 @libusb_get_string_descriptor_ascii(ptr noundef %0, i8 noundef zeroext %1, ptr nocapture noundef writeonly %2, i32 noundef %3) local_unnamed_addr #2 {
  %5 = alloca [255 x i8], align 16
  call void @llvm.lifetime.start.p0(i64 255, ptr nonnull %5) #10
  %6 = icmp eq i8 %1, 0
  br i1 %6, label %57, label %7

7:                                                ; preds = %4
  %8 = call fastcc i32 @libusb_get_string_descriptor(ptr noundef %0, i8 noundef zeroext 0, i16 noundef zeroext 0, ptr noundef nonnull %5)
  %9 = icmp slt i32 %8, 0
  br i1 %9, label %57, label %10

10:                                               ; preds = %7
  %11 = icmp ult i32 %8, 4
  br i1 %11, label %57, label %12

12:                                               ; preds = %10
  %13 = getelementptr inbounds i8, ptr %5, i64 2
  %14 = load i16, ptr %13, align 2
  %15 = call fastcc i32 @libusb_get_string_descriptor(ptr noundef %0, i8 noundef zeroext %1, i16 noundef zeroext %14, ptr noundef nonnull %5)
  %16 = icmp slt i32 %15, 0
  br i1 %16, label %57, label %17

17:                                               ; preds = %12
  %18 = getelementptr inbounds i8, ptr %5, i64 1
  %19 = load i8, ptr %18, align 1, !tbaa !6
  %20 = icmp ne i8 %19, 3
  %21 = load i8, ptr %5, align 16
  %22 = zext i8 %21 to i32
  %23 = icmp ult i32 %15, %22
  %24 = select i1 %20, i1 true, i1 %23
  br i1 %24, label %57, label %25

25:                                               ; preds = %17
  %26 = icmp ugt i8 %21, 2
  %27 = icmp sgt i32 %3, 1
  %28 = and i1 %26, %27
  br i1 %28, label %29, label %53

29:                                               ; preds = %25
  %30 = add nsw i32 %3, -1
  %31 = zext nneg i32 %30 to i64
  %32 = zext i8 %21 to i64
  br label %33

33:                                               ; preds = %29, %43
  %34 = phi i64 [ 2, %29 ], [ %47, %43 ]
  %35 = phi i64 [ 0, %29 ], [ %46, %43 ]
  %36 = or disjoint i64 %34, 1
  %37 = getelementptr inbounds [255 x i8], ptr %5, i64 0, i64 %36
  %38 = load i8, ptr %37, align 1, !tbaa !6
  %39 = icmp eq i8 %38, 0
  br i1 %39, label %40, label %43

40:                                               ; preds = %33
  %41 = getelementptr inbounds [255 x i8], ptr %5, i64 0, i64 %34
  %42 = load i8, ptr %41, align 2, !tbaa !6
  br label %43

43:                                               ; preds = %33, %40
  %44 = phi i8 [ %42, %40 ], [ 63, %33 ]
  %45 = getelementptr inbounds i8, ptr %2, i64 %35
  store i8 %44, ptr %45, align 1, !tbaa !6
  %46 = add nuw nsw i64 %35, 1
  %47 = add nuw nsw i64 %34, 2
  %48 = icmp ult i64 %47, %32
  %49 = icmp ult i64 %46, %31
  %50 = select i1 %48, i1 %49, i1 false
  br i1 %50, label %33, label %51, !llvm.loop !41

51:                                               ; preds = %43
  %52 = trunc nuw nsw i64 %46 to i32
  br label %53

53:                                               ; preds = %51, %25
  %54 = phi i32 [ 0, %25 ], [ %52, %51 ]
  %55 = zext nneg i32 %54 to i64
  %56 = getelementptr inbounds i8, ptr %2, i64 %55
  store i8 0, ptr %56, align 1, !tbaa !6
  br label %57

57:                                               ; preds = %17, %12, %10, %7, %4, %53
  %58 = phi i32 [ %54, %53 ], [ -2, %4 ], [ %8, %7 ], [ -1, %10 ], [ %15, %12 ], [ -1, %17 ]
  call void @llvm.lifetime.end.p0(i64 255, ptr nonnull %5) #10
  ret i32 %58
}

; Function Attrs: noinline nounwind uwtable
define internal fastcc i32 @libusb_get_string_descriptor(ptr noundef %0, i8 noundef zeroext %1, i16 noundef zeroext %2, ptr noundef %3) unnamed_addr #2 {
  %5 = zext i8 %1 to i16
  %6 = or disjoint i16 %5, 768
  %7 = tail call i32 @libusb_control_transfer(ptr noundef %0, i8 noundef zeroext -128, i8 noundef zeroext 6, i16 noundef zeroext %6, i16 noundef zeroext %2, ptr noundef %3, i16 noundef zeroext 255, i32 noundef 1000) #10
  ret i32 %7
}

; Function Attrs: noinline nounwind uwtable
define internal fastcc i32 @parse_interface(ptr noundef %0, ptr nocapture noundef %1, ptr noundef %2, i32 noundef %3, i32 noundef %4) unnamed_addr #2 {
  %6 = alloca %struct.usb_descriptor_header, align 1
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %6) #10
  %7 = getelementptr inbounds i8, ptr %1, i64 8
  store i32 0, ptr %7, align 8, !tbaa !42
  %8 = getelementptr inbounds i8, ptr %6, i64 1
  br label %9

9:                                                ; preds = %123, %5
  %10 = phi i32 [ 0, %5 ], [ %115, %123 ]
  %11 = phi i32 [ %3, %5 ], [ %116, %123 ]
  %12 = phi ptr [ %2, %5 ], [ %117, %123 ]
  %13 = icmp sgt i32 %11, 8
  br i1 %13, label %14, label %129

14:                                               ; preds = %9
  %15 = load ptr, ptr %1, align 8, !tbaa !44
  %16 = load i32, ptr %7, align 8, !tbaa !42
  %17 = add nsw i32 %16, 1
  %18 = sext i32 %17 to i64
  %19 = mul nsw i64 %18, 40
  %20 = call ptr @realloc(ptr noundef %15, i64 noundef %19) #12
  %21 = icmp eq ptr %20, null
  br i1 %21, label %127, label %22

22:                                               ; preds = %14
  store ptr %20, ptr %1, align 8, !tbaa !44
  %23 = load i32, ptr %7, align 8, !tbaa !42
  %24 = sext i32 %23 to i64
  %25 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %20, i64 %24
  %26 = add nsw i32 %23, 1
  store i32 %26, ptr %7, align 8, !tbaa !42
  %27 = call i32 @usbi_parse_descriptor(ptr noundef %12, ptr noundef nonnull @.str.7, ptr noundef nonnull %25, i32 noundef 0)
  %28 = getelementptr inbounds i8, ptr %25, i64 24
  %29 = getelementptr inbounds i8, ptr %25, i64 32
  %30 = getelementptr inbounds i8, ptr %25, i64 16
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(20) %30, i8 0, i64 20, i1 false)
  %31 = load i8, ptr %25, align 8, !tbaa !45
  %32 = zext i8 %31 to i32
  %33 = zext i8 %31 to i64
  %34 = getelementptr inbounds i8, ptr %12, i64 %33
  %35 = add nsw i32 %10, %32
  %36 = sub nsw i32 %11, %32
  %37 = icmp sgt i32 %36, 1
  br i1 %37, label %38, label %55

38:                                               ; preds = %22, %49
  %39 = phi ptr [ %51, %49 ], [ %34, %22 ]
  %40 = phi i32 [ %53, %49 ], [ %36, %22 ]
  %41 = phi i32 [ %52, %49 ], [ %35, %22 ]
  %42 = call i32 @usbi_parse_descriptor(ptr noundef %39, ptr noundef nonnull @.str.5, ptr noundef nonnull %6, i32 noundef 0)
  %43 = load i8, ptr %6, align 1, !tbaa !32
  %44 = zext i8 %43 to i32
  %45 = icmp ult i8 %43, 2
  br i1 %45, label %46, label %47

46:                                               ; preds = %38
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.8, i32 noundef %44) #10
  br label %127

47:                                               ; preds = %38
  %48 = load i8, ptr %8, align 1, !tbaa !34
  switch i8 %48, label %49 [
    i8 5, label %55
    i8 4, label %55
    i8 2, label %55
    i8 1, label %55
  ]

49:                                               ; preds = %47
  %50 = zext i8 %43 to i64
  %51 = getelementptr inbounds i8, ptr %39, i64 %50
  %52 = add nsw i32 %41, %44
  %53 = sub nsw i32 %40, %44
  %54 = icmp sgt i32 %53, 1
  br i1 %54, label %38, label %55, !llvm.loop !47

55:                                               ; preds = %49, %47, %47, %47, %47, %22
  %56 = phi i32 [ %35, %22 ], [ %41, %47 ], [ %41, %47 ], [ %41, %47 ], [ %41, %47 ], [ %52, %49 ]
  %57 = phi i32 [ %36, %22 ], [ %40, %47 ], [ %40, %47 ], [ %40, %47 ], [ %40, %47 ], [ %53, %49 ]
  %58 = phi ptr [ %34, %22 ], [ %39, %47 ], [ %39, %47 ], [ %39, %47 ], [ %39, %47 ], [ %51, %49 ]
  %59 = phi i1 [ false, %22 ], [ true, %47 ], [ true, %47 ], [ true, %47 ], [ true, %47 ], [ false, %49 ]
  %60 = ptrtoint ptr %58 to i64
  %61 = ptrtoint ptr %34 to i64
  %62 = sub i64 %60, %61
  %63 = trunc i64 %62 to i32
  %64 = icmp eq i32 %63, 0
  br i1 %64, label %71, label %65

65:                                               ; preds = %55
  %66 = shl i64 %62, 32
  %67 = ashr exact i64 %66, 32
  %68 = call ptr @malloc(i64 noundef %67) #11
  store ptr %68, ptr %28, align 8, !tbaa !48
  %69 = icmp eq ptr %68, null
  br i1 %69, label %127, label %70

70:                                               ; preds = %65
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %68, ptr noundef align 1 %34, i64 noundef %67, i1 noundef false) #10
  store i32 %63, ptr %29, align 8, !tbaa !49
  br label %71

71:                                               ; preds = %70, %55
  br i1 %59, label %72, label %77

72:                                               ; preds = %71
  %73 = call i32 @usbi_parse_descriptor(ptr noundef %58, ptr noundef nonnull @.str.5, ptr noundef nonnull %6, i32 noundef 0)
  %74 = load i8, ptr %8, align 1, !tbaa !34
  %75 = add i8 %74, -1
  %76 = icmp ult i8 %75, 2
  br i1 %76, label %129, label %77

77:                                               ; preds = %72, %71
  %78 = getelementptr inbounds i8, ptr %25, i64 4
  %79 = load i8, ptr %78, align 4, !tbaa !50
  %80 = icmp ugt i8 %79, 32
  br i1 %80, label %81, label %83

81:                                               ; preds = %77
  %82 = zext i8 %79 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.9, i32 noundef %82) #10
  br label %127

83:                                               ; preds = %77
  %84 = icmp eq i8 %79, 0
  br i1 %84, label %114, label %85

85:                                               ; preds = %83
  %86 = zext nneg i8 %79 to i64
  %87 = shl nuw nsw i64 %86, 5
  %88 = call ptr @malloc(i64 noundef %87) #11
  store ptr %88, ptr %30, align 8, !tbaa !51
  %89 = icmp eq ptr %88, null
  br i1 %89, label %127, label %90

90:                                               ; preds = %85
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 %88, i8 noundef 0, i64 noundef %87, i1 noundef false) #10
  br label %91

91:                                               ; preds = %90, %105
  %92 = phi i64 [ 0, %90 ], [ %110, %105 ]
  %93 = phi ptr [ %58, %90 ], [ %107, %105 ]
  %94 = phi i32 [ %57, %90 ], [ %109, %105 ]
  %95 = phi i32 [ %56, %90 ], [ %108, %105 ]
  %96 = call i32 @usbi_parse_descriptor(ptr noundef %93, ptr noundef nonnull @.str.5, ptr noundef nonnull %6, i32 noundef 0)
  %97 = load i8, ptr %6, align 1, !tbaa !32
  %98 = zext i8 %97 to i32
  %99 = icmp slt i32 %94, %98
  br i1 %99, label %100, label %101

100:                                              ; preds = %91
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_interface, ptr noundef nonnull @.str.10) #10
  br label %127

101:                                              ; preds = %91
  %102 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %88, i64 %92
  %103 = call fastcc i32 @parse_endpoint(ptr noundef %0, ptr noundef nonnull %102, ptr noundef %93, i32 noundef %94, i32 noundef %4)
  %104 = icmp slt i32 %103, 0
  br i1 %104, label %127, label %105

105:                                              ; preds = %101
  %106 = zext nneg i32 %103 to i64
  %107 = getelementptr inbounds i8, ptr %93, i64 %106
  %108 = add nsw i32 %103, %95
  %109 = sub nsw i32 %94, %103
  %110 = add nuw nsw i64 %92, 1
  %111 = load i8, ptr %78, align 4, !tbaa !50
  %112 = zext i8 %111 to i64
  %113 = icmp ult i64 %110, %112
  br i1 %113, label %91, label %114, !llvm.loop !52

114:                                              ; preds = %105, %83
  %115 = phi i32 [ %56, %83 ], [ %108, %105 ]
  %116 = phi i32 [ %57, %83 ], [ %109, %105 ]
  %117 = phi ptr [ %58, %83 ], [ %107, %105 ]
  %118 = icmp slt i32 %116, 9
  br i1 %118, label %129, label %119

119:                                              ; preds = %114
  %120 = getelementptr inbounds i8, ptr %117, i64 1
  %121 = load i8, ptr %120, align 1, !tbaa !53
  %122 = icmp eq i8 %121, 4
  br i1 %122, label %123, label %129

123:                                              ; preds = %119
  %124 = getelementptr inbounds i8, ptr %117, i64 3
  %125 = load i8, ptr %124, align 1, !tbaa !54
  %126 = icmp eq i8 %125, 0
  br i1 %126, label %129, label %9

127:                                              ; preds = %85, %14, %65, %101, %100, %46, %81
  %128 = phi i32 [ -1, %81 ], [ -1, %46 ], [ -1, %100 ], [ %103, %101 ], [ -11, %65 ], [ -11, %14 ], [ -11, %85 ]
  call fastcc void @clear_interface(ptr noundef nonnull %1)
  br label %129

129:                                              ; preds = %123, %114, %119, %72, %9, %127
  %130 = phi i32 [ %128, %127 ], [ %115, %123 ], [ %56, %72 ], [ %115, %119 ], [ %115, %114 ], [ %10, %9 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %6) #10
  ret i32 %130
}

; Function Attrs: mustprogress nounwind willreturn allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite)
declare noalias noundef ptr @realloc(ptr allocptr nocapture noundef, i64 noundef) local_unnamed_addr #6

; Function Attrs: noinline nounwind uwtable
define internal fastcc i32 @parse_endpoint(ptr noundef %0, ptr noundef %1, ptr noundef %2, i32 noundef %3, i32 noundef %4) unnamed_addr #2 {
  %6 = alloca %struct.usb_descriptor_header, align 1
  call void @llvm.lifetime.start.p0(i64 2, ptr nonnull %6) #10
  %7 = call i32 @usbi_parse_descriptor(ptr noundef %2, ptr noundef nonnull @.str.5, ptr noundef nonnull %6, i32 noundef 0)
  %8 = load i8, ptr %6, align 1, !tbaa !32
  %9 = zext i8 %8 to i32
  %10 = icmp sgt i32 %9, %3
  br i1 %10, label %11, label %12

11:                                               ; preds = %5
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.10) #10
  br label %70

12:                                               ; preds = %5
  %13 = getelementptr inbounds i8, ptr %6, i64 1
  %14 = load i8, ptr %13, align 1, !tbaa !34
  %15 = icmp eq i8 %14, 5
  br i1 %15, label %18, label %16

16:                                               ; preds = %12
  %17 = zext i8 %14 to i32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.11, i32 noundef %17, i32 noundef 5) #10
  br label %70

18:                                               ; preds = %12
  %19 = icmp ugt i8 %8, 8
  br i1 %19, label %22, label %20

20:                                               ; preds = %18
  %21 = icmp ugt i8 %8, 6
  br i1 %21, label %22, label %25

22:                                               ; preds = %20, %18
  %23 = phi ptr [ @.str.12, %18 ], [ @.str.13, %20 ]
  %24 = call i32 @usbi_parse_descriptor(ptr noundef %2, ptr noundef nonnull %23, ptr noundef %1, i32 noundef %4)
  br label %25

25:                                               ; preds = %22, %20
  %26 = load i8, ptr %6, align 1, !tbaa !32
  %27 = zext i8 %26 to i32
  %28 = zext i8 %26 to i64
  %29 = getelementptr inbounds i8, ptr %2, i64 %28
  %30 = sub nsw i32 %3, %27
  %31 = icmp sgt i32 %30, 1
  br i1 %31, label %32, label %49

32:                                               ; preds = %25, %43
  %33 = phi i32 [ %47, %43 ], [ %27, %25 ]
  %34 = phi ptr [ %45, %43 ], [ %29, %25 ]
  %35 = phi i32 [ %46, %43 ], [ %30, %25 ]
  %36 = call i32 @usbi_parse_descriptor(ptr noundef %34, ptr noundef nonnull @.str.5, ptr noundef nonnull %6, i32 noundef 0)
  %37 = load i8, ptr %6, align 1, !tbaa !32
  %38 = zext i8 %37 to i32
  %39 = icmp ult i8 %37, 2
  br i1 %39, label %40, label %41

40:                                               ; preds = %32
  call void (ptr, i32, ptr, ptr, ...) @usbi_log(ptr noundef %0, i32 noundef 3, ptr noundef nonnull @__FUNCTION__.parse_endpoint, ptr noundef nonnull @.str.14, i32 noundef %38) #10
  br label %70

41:                                               ; preds = %32
  %42 = load i8, ptr %13, align 1, !tbaa !34
  switch i8 %42, label %43 [
    i8 5, label %49
    i8 4, label %49
    i8 2, label %49
    i8 1, label %49
  ]

43:                                               ; preds = %41
  %44 = zext i8 %37 to i64
  %45 = getelementptr inbounds i8, ptr %34, i64 %44
  %46 = sub nsw i32 %35, %38
  %47 = add nuw nsw i32 %33, %38
  %48 = icmp sgt i32 %46, 1
  br i1 %48, label %32, label %49, !llvm.loop !55

49:                                               ; preds = %43, %41, %41, %41, %41, %25
  %50 = phi ptr [ %29, %25 ], [ %34, %41 ], [ %34, %41 ], [ %34, %41 ], [ %34, %41 ], [ %45, %43 ]
  %51 = phi i32 [ %27, %25 ], [ %33, %41 ], [ %33, %41 ], [ %33, %41 ], [ %33, %41 ], [ %47, %43 ]
  %52 = ptrtoint ptr %50 to i64
  %53 = ptrtoint ptr %29 to i64
  %54 = sub i64 %52, %53
  %55 = trunc i64 %54 to i32
  %56 = icmp eq i32 %55, 0
  br i1 %56, label %57, label %60

57:                                               ; preds = %49
  %58 = getelementptr inbounds i8, ptr %1, i64 16
  store ptr null, ptr %58, align 8, !tbaa !56
  %59 = getelementptr inbounds i8, ptr %1, i64 24
  store i32 0, ptr %59, align 8, !tbaa !58
  br label %70

60:                                               ; preds = %49
  %61 = shl i64 %54, 32
  %62 = ashr exact i64 %61, 32
  %63 = call ptr @malloc(i64 noundef %62) #11
  %64 = getelementptr inbounds i8, ptr %1, i64 16
  store ptr %63, ptr %64, align 8, !tbaa !56
  %65 = icmp eq ptr %63, null
  br i1 %65, label %66, label %68

66:                                               ; preds = %60
  %67 = getelementptr inbounds i8, ptr %1, i64 24
  store i32 0, ptr %67, align 8, !tbaa !58
  br label %70

68:                                               ; preds = %60
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %63, ptr noundef align 1 %29, i64 noundef %62, i1 noundef false) #10
  %69 = getelementptr inbounds i8, ptr %1, i64 24
  store i32 %55, ptr %69, align 8, !tbaa !58
  br label %70

70:                                               ; preds = %68, %66, %57, %40, %16, %11
  %71 = phi i32 [ -1, %11 ], [ 0, %16 ], [ -1, %40 ], [ %51, %68 ], [ -11, %66 ], [ %51, %57 ]
  call void @llvm.lifetime.end.p0(i64 2, ptr nonnull %6) #10
  ret i32 %71
}

; Function Attrs: noinline nounwind uwtable
define internal fastcc void @clear_interface(ptr nocapture noundef %0) unnamed_addr #2 {
  %2 = load ptr, ptr %0, align 8, !tbaa !44
  %3 = icmp eq ptr %2, null
  br i1 %3, label %45, label %4

4:                                                ; preds = %1
  %5 = getelementptr inbounds i8, ptr %0, i64 8
  %6 = load i32, ptr %5, align 8, !tbaa !42
  %7 = icmp sgt i32 %6, 0
  br i1 %7, label %8, label %43

8:                                                ; preds = %4, %36
  %9 = phi i64 [ %37, %36 ], [ 0, %4 ]
  %10 = load ptr, ptr %0, align 8, !tbaa !44
  %11 = getelementptr inbounds %struct.libusb_interface_descriptor, ptr %10, i64 %9
  %12 = getelementptr inbounds i8, ptr %11, i64 24
  %13 = load ptr, ptr %12, align 8, !tbaa !48
  %14 = icmp eq ptr %13, null
  br i1 %14, label %16, label %15

15:                                               ; preds = %8
  tail call void @free(ptr noundef nonnull %13)
  br label %16

16:                                               ; preds = %15, %8
  %17 = getelementptr inbounds i8, ptr %11, i64 16
  %18 = load ptr, ptr %17, align 8, !tbaa !51
  %19 = icmp eq ptr %18, null
  br i1 %19, label %36, label %20

20:                                               ; preds = %16
  %21 = getelementptr inbounds i8, ptr %11, i64 4
  %22 = load i8, ptr %21, align 4, !tbaa !50
  %23 = icmp eq i8 %22, 0
  br i1 %23, label %34, label %24

24:                                               ; preds = %20, %24
  %25 = phi i64 [ %28, %24 ], [ 0, %20 ]
  %26 = load ptr, ptr %17, align 8, !tbaa !51
  %27 = getelementptr inbounds %struct.libusb_endpoint_descriptor, ptr %26, i64 %25
  tail call fastcc void @clear_endpoint(ptr noundef %27)
  %28 = add nuw nsw i64 %25, 1
  %29 = load i8, ptr %21, align 4, !tbaa !50
  %30 = zext i8 %29 to i64
  %31 = icmp ult i64 %28, %30
  br i1 %31, label %24, label %32, !llvm.loop !59

32:                                               ; preds = %24
  %33 = load ptr, ptr %17, align 8, !tbaa !51
  br label %34

34:                                               ; preds = %32, %20
  %35 = phi ptr [ %33, %32 ], [ %18, %20 ]
  tail call void @free(ptr noundef %35)
  br label %36

36:                                               ; preds = %34, %16
  %37 = add nuw nsw i64 %9, 1
  %38 = load i32, ptr %5, align 8, !tbaa !42
  %39 = sext i32 %38 to i64
  %40 = icmp slt i64 %37, %39
  br i1 %40, label %8, label %41, !llvm.loop !60

41:                                               ; preds = %36
  %42 = load ptr, ptr %0, align 8, !tbaa !44
  br label %43

43:                                               ; preds = %41, %4
  %44 = phi ptr [ %42, %41 ], [ %2, %4 ]
  tail call void @free(ptr noundef %44)
  store ptr null, ptr %0, align 8, !tbaa !44
  br label %45

45:                                               ; preds = %43, %1
  ret void
}

; Function Attrs: mustprogress noinline nounwind willreturn uwtable
define internal fastcc void @clear_endpoint(ptr nocapture noundef readonly %0) unnamed_addr #7 {
  %2 = getelementptr inbounds i8, ptr %0, i64 16
  %3 = load ptr, ptr %2, align 8, !tbaa !56
  %4 = icmp eq ptr %3, null
  br i1 %4, label %6, label %5

5:                                                ; preds = %1
  tail call void @free(ptr noundef nonnull %3)
  br label %6

6:                                                ; preds = %5, %1
  ret void
}

declare i32 @libusb_control_transfer(ptr noundef, i8 noundef zeroext, i8 noundef zeroext, i16 noundef zeroext, i16 noundef zeroext, ptr noundef, i16 noundef zeroext, i32 noundef) local_unnamed_addr #4

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg) #8

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias nocapture writeonly, ptr noalias nocapture readonly, i64, i1 immarg) #9

attributes #0 = { nofree noinline nounwind memory(readwrite, inaccessiblemem: none) uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #3 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #4 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #6 = { mustprogress nounwind willreturn allockind("realloc") allocsize(1) memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #7 = { mustprogress noinline nounwind willreturn uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="penryn" "target-features"="+cmov,+cx16,+cx8,+fxsr,+mmx,+sahf,+sse,+sse2,+sse3,+sse4.1,+ssse3,+x87" "tune-cpu"="generic" }
attributes #8 = { nocallback nofree nounwind willreturn memory(argmem: write) }
attributes #9 = { nocallback nofree nounwind willreturn memory(argmem: readwrite) }
attributes #10 = { nounwind }
attributes #11 = { allocsize(0) }
attributes #12 = { allocsize(1) }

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
!36 = distinct !{!36, !12}
!37 = !{!24, !7, i64 82}
!38 = !{!18, !16, i64 64}
!39 = distinct !{!39, !12}
!40 = distinct !{!40, !12}
!41 = distinct !{!41, !12}
!42 = !{!43, !14, i64 8}
!43 = !{!"libusb_interface", !16, i64 0, !14, i64 8}
!44 = !{!43, !16, i64 0}
!45 = !{!46, !7, i64 0}
!46 = !{!"libusb_interface_descriptor", !7, i64 0, !7, i64 1, !7, i64 2, !7, i64 3, !7, i64 4, !7, i64 5, !7, i64 6, !7, i64 7, !7, i64 8, !16, i64 16, !16, i64 24, !14, i64 32}
!47 = distinct !{!47, !12}
!48 = !{!46, !16, i64 24}
!49 = !{!46, !14, i64 32}
!50 = !{!46, !7, i64 4}
!51 = !{!46, !16, i64 16}
!52 = distinct !{!52, !12}
!53 = !{!46, !7, i64 1}
!54 = !{!46, !7, i64 3}
!55 = distinct !{!55, !12}
!56 = !{!57, !16, i64 16}
!57 = !{!"libusb_endpoint_descriptor", !7, i64 0, !7, i64 1, !7, i64 2, !7, i64 3, !10, i64 4, !7, i64 6, !7, i64 7, !7, i64 8, !16, i64 16, !14, i64 24}
!58 = !{!57, !14, i64 24}
!59 = distinct !{!59, !12}
!60 = distinct !{!60, !12}
