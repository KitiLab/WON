if exists("b:current_syntax")
  finish
endif

syn keyword wonKeyword fn pub struct enum trait impl type let var mut const import from as
syn keyword wonControl if elif else while for in match return break continue spawn scope and or not
syn keyword wonUnsafe unsafe
syn keyword wonBool true false None
syn keyword wonType i8 i16 i32 i64 u8 u16 u32 u64 isize usize f32 f64 bool str unit
syn keyword wonStdType String Vec ByteBuf I64Buf HashMap HashMapI64 HashSetI64 DequeI64 MinHeapI64 BitSet BufWriter SecretVault Option Result Arena BumpArena SlotPool Mutex Scope AtomicI64 SpscI64 ChanI64

syn match wonComment "//.*$"
syn match wonDirective "#import\b"
syn match wonAttribute "@[A-Za-z_][A-Za-z0-9_]*"
syn match wonNumber "\<\(0x[0-9a-fA-F_]\+\|0b[01_]\+\|0o[0-7_]\+\|[0-9][0-9_]*\(\.[0-9_]\+\)\?\)\>"
syn region wonString start=+f\?"+ skip=+\\"+ end=+"+

hi def link wonKeyword Keyword
hi def link wonControl Conditional
hi def link wonUnsafe Exception
hi def link wonBool Boolean
hi def link wonType Type
hi def link wonStdType StorageClass
hi def link wonComment Comment
hi def link wonDirective PreProc
hi def link wonAttribute PreProc
hi def link wonNumber Number
hi def link wonString String

let b:current_syntax = "won"
