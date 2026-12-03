; rtsan prints llvm::demangle of every sanitize_realtime_blocking function name: Microsoft, Rust v0, D and
; Itanium floating-point literal manglings (lib/Demangle; MicrosoftDemangle.cpp, RustDemangle.cpp, DLangDemangle.cpp,
; ItaniumDemangle.h FloatLiteralImpl). Names LLVM cannot demangle are printed unchanged.
; @opt: -passes=rtsan

define void @"??"() #0 {
  ret void
}

define void @"??$?BH@TemplateOps@@QAEHXZ"() #0 {
  ret void
}

define void @"??$?HH@S@@QEAAAEAU0@H@Z"() #0 {
  ret void
}

define void @"??$CallMethod@UM@@$H?f@1@QAEXXZA@@@YAXAAUM@@@Z"() #0 {
  ret void
}

define void @"??$ReadField@UM@@$0A@@@YAHAAUM@@@Z"() #0 {
  ret void
}

define void @"??$WrapFnPtr@$1?VoidStaticMethod@Thing@@SAXXZ@@YAXXZ"() #0 {
  ret void
}

define void @"??0?$AutoNTTPClass@$MP8M@@EAAXXZH?f@1@QEAAXXZA@@@QEAA@XZ"() #0 {
  ret void
}

define void @"??0?$Class@$$CDVTypename@@@@QEAA@XZ"() #0 {
  ret void
}

define void @"??0?$Class@QEAH@@QEAA@XZ"() #0 {
  ret void
}

define void @"??0?$IntTemplate@$0?9@@QAE@XZ"() #0 {
  ret void
}

define void @"??7klass@@QEAA_NXZ"() #0 {
  ret void
}

define void @"??BOps@@QAEHXZ"() #0 {
  ret void
}

define void @"??Jklass@@QEAAHH@Z"() #0 {
  ret void
}

define void @"??Pklass@@QEAAHH@Z"() #0 {
  ret void
}

define void @"??Tklass@@QEAAHH@Z"() #0 {
  ret void
}

define void @"??_0klass@@QEAAHH@Z"() #0 {
  ret void
}

define void @"??_C@"() #0 {
  ret void
}

define void @"??_C@_0101234567@?$"() #0 {
  ret void
}

define void @"??_C@_01BJJEKLCA@?$CC?$AA@"() #0 {
  ret void
}

define void @"??_C@_01BKLHPGGG@?j?$AA@"() #0 {
  ret void
}

define void @"??_C@_01DJLOPBMP@?$AP?$AA@"() #0 {
  ret void
}

define void @"??_C@_01FFPGGAKB@?m?$AA@"() #0 {
  ret void
}

define void @"??_C@_01FJMABOPO@x?$AA@"() #0 {
  ret void
}

define void @"??_C@_01GEODFPGF@?8?$AA@"() #0 {
  ret void
}

define void @"??_C@_01GNFGKFKM@?$KF?$AA@"() #0 {
  ret void
}

define void @"??_C@_01HKMJBJFH@?$JN?$AA@"() #0 {
  ret void
}

define void @"??_C@_01HLOONBC@?$JI?$AA@"() #0 {
  ret void
}

define void @"??_C@_01LELAEKIP@J?$AA@"() #0 {
  ret void
}

define void @"??_C@_01LJBHJKHD@?$LL?$AA@"() #0 {
  ret void
}

define void @"??_C@_01MGNCJNND@?$BC?$AA@"() #0 {
  ret void
}

define void @"??_C@_01NFFPALBN@Y?$AA@"() #0 {
  ret void
}

define void @"??_C@_01PEOEPPFB@?$BA?$AA@"() #0 {
  ret void
}

define void @"??_C@_0A@01234567@a"() #0 {
  ret void
}

define void @"??_C@_13BJEOCIHA@?$AA5?$AA?$AA@"() #0 {
  ret void
}

define void @"??_C@_13CIFDLIMG@?$AAw?$AA?$AA@"() #0 {
  ret void
}

define void @"??_C@_13FECKAND@?$AAn?$AA?$AA@"() #0 {
  ret void
}

define void @"??_C@_13GEEGGHPK@?$AA?$DM?$AA?$AA@"() #0 {
  ret void
}

define void @"??_C@_13LNPOMHLG@?$AAo?$AA?$AA@"() #0 {
  ret void
}

define void @"??_C@_13NIHIEAGH@?$AAG?$AA?$AA@"() #0 {
  ret void
}

define void @"??_O?$SomeTemplate@H@@QAEXXZ"() #0 {
  ret void
}

define void @"??_R1A@?0A@EA@Base@@8"() #0 {
  ret void
}

define void @"??_R4Base@@6B@"() #0 {
  ret void
}

define void @"??__FFoo@@YAXXZ"() #0 {
  ret void
}

define void @"?C@?1??B@?$C@H@0101A@@QEAAHXZ@4U201013@A"() #0 {
  ret void
}

define void @"?FunctionWithLocalType@@YA?A?<auto>@@XZ"() #0 {
  ret void
}

define void @"?M@?7??L@@YAHXZ@4HA"() #0 {
  ret void
}

define void @"?a6@@YAMXZ"() #0 {
  ret void
}

define void @"?b1@@YAPAHXZ"() #0 {
  ret void
}

define void @"?delta@@YAXQEAHAEBJ@Z"() #0 {
  ret void
}

define void @"?f@Float16@@YAXU_Float16@__clang@@@Z"() #0 {
  ret void
}

define void @"?f@UnnamedType@@YAXUT5@S@1@@Z"() #0 {
  ret void
}

define void @"?foo_qay144cbh@@YAX$$QEAY144$$CBH@Z"() #0 {
  ret void
}

define void @"?foobarbaz@NB@PR13207@@YAXV?$Y@VX@NB@PR13207@@@12@V?$Y@V?$Y@VX@NB@PR13207@@@NB@PR13207@@@NA@2@V412@2@Z"() #0 {
  ret void
}

define void @"?function@@YAXV?$C@$$A6AXXZ@@@Z"() #0 {
  ret void
}

define void @"?mangle_yes_backref4@@YAXQIAH0@Z"() #0 {
  ret void
}

define void @"?priv_foo@S@@AAEXXZ"() #0 {
  ret void
}

define void @"?s@@3U?$S@PE__ptrauth1A@ENC@AH@@A"() #0 {
  ret void
}

define void @"?v@?1??f@@YAHXZ@4U<unnamed-type-v>@?1??1@YAHXZ@A"() #0 {
  ret void
}

define void @"?x@@YAXMH@Z"() #0 {
  ret void
}

define void @"?x@@YAXMHZZ"() #0 {
  ret void
}

define void @"_D88"() #0 {
  ret void
}

define void @"_D8demangle3ABCQa1ai"() #0 {
  ret void
}

define void @"_D8demangle3ABCQe1ai"() #0 {
  ret void
}

define void @"_D8demangle3foo"() #0 {
  ret void
}

define void @"_D8demangle3fooe"() #0 {
  ret void
}

define void @"_D8demangle3fooiabc"() #0 {
  ret void
}

define void @"_D8demangle3foon"() #0 {
  ret void
}

define void @"_D8demangle3fooo"() #0 {
  ret void
}

define void @"_D8demangle3foop"() #0 {
  ret void
}

define void @"_D8demangle3fooq"() #0 {
  ret void
}

define void @"_D8demangle3foor"() #0 {
  ret void
}

define void @"_D8demangle3foot"() #0 {
  ret void
}

define void @"_D8demangle3foov"() #0 {
  ret void
}

define void @"_D8demangle3foozk"() #0 {
  ret void
}

define void @"_D8demangle4__S14testZ"() #0 {
  ret void
}

define void @"_D8demangle4test6__vtblZ"() #0 {
  ret void
}

define void @"_D8demangle5recurQa"() #0 {
  ret void
}

define void @"_D8demangleQDXXXXXXXXXXXXx"() #0 {
  ret void
}

define void @"_DDD"() #0 {
  ret void
}

define void @"_Dmain"() #0 {
  ret void
}

define void @"_RNvC1a4main"() #0 {
  ret void
}

define void @"_RNvC3foo3bar"() #0 {
  ret void
}

define void @"_RRR"() #0 {
  ret void
}

define void @"_Z1fILd000fffffffffffffEEvv"() #0 {
  ret void
}

define void @"_Z1fILd400921fb54442d18EEvv"() #0 {
  ret void
}

define void @"_Z1fILdfff8000000000000EEvv"() #0 {
  ret void
}

define void @"_Z1fILe00008000000000000000EEvv"() #0 {
  ret void
}

define void @"_Z1fILe3fff8000000000000000EEvv"() #0 {
  ret void
}

define void @"_Z1fILf3fc00000EEvv"() #0 {
  ret void
}

attributes #0 = { sanitize_realtime_blocking }
