; ModuleSummaryAnalysis's isNonRenamableLocal asks GV.hasSection(): for an alias, GlobalValue::getSection returns its
; aliasee object's section, so a private alias of a function with a section is notEligibleToImport. (InstrProfiling
; creates such aliases, `<fn>.local`, for the __profd_ data of a function with a section.)
; @opt: -module-summary
target triple = "x86_64-unknown-linux-gnu"

@f.local = private alias void (), ptr @f
@use = global ptr @f.local

define void @f() section "mysec" {
  ret void
}
