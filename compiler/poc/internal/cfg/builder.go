package cfg

import (
	"fmt"

	"github.com/KitiLab/WON/compiler/poc/internal/ast"
	"github.com/KitiLab/WON/compiler/poc/internal/diagnostic"
	"github.com/KitiLab/WON/compiler/poc/internal/symbols"
	"github.com/KitiLab/WON/compiler/poc/internal/types"
)

// SemanticView 抽象 CFG 构建所需的前端类型化查询视图，避免与 checker 包产生循环导入。
type SemanticView interface {
	GetTypes() *types.Context
	GetSymbols() *symbols.Table
	ExprType(expr ast.Expr) types.TypeID
	CallTarget(expr ast.Expr) *symbols.Symbol
	FieldRef(node ast.Node) *symbols.FieldInfo
	VariantRef(node ast.Node) *symbols.VariantInfo
}

type scopeFrame struct {
	id     int
	locals []symbols.SymbolID
}

type loopFrame struct {
	breakBB     BlockID
	continueBB  BlockID
	scopeDepth  int
	breakEdges  bool
	continueHit bool
}

type funcBuilder struct {
	view            SemanticView
	report          *diagnostic.Report
	fn              *FuncCFG
	curBB           BlockID
	nextScope       int
	tempSymSeq      int
	scopes          []scopeFrame
	loops           []loopFrame
	pendingComputes []ComputeOp
}

// BuildProgram 基于已完成语义检查的 AST 与 SemanticView 构建全程序所有权 CFG。
// 遇到未处理节点、缺失符号绑定或无法解析的位置时触发 WON-INT-001，绝不静默跳过。
func BuildProgram(prog *ast.Program, view SemanticView, report *diagnostic.Report) *ProgramCFG {
	res := &ProgramCFG{
		Functions: make([]*FuncCFG, 0, len(prog.Functions)),
		BySymbol:  make(map[symbols.SymbolID]*FuncCFG),
	}
	if prog == nil || view == nil || view.GetSymbols() == nil {
		return res
	}
	symTab := view.GetSymbols()

	for _, decl := range prog.Decls {
		switch d := decl.(type) {
		case *ast.ImportDecl, *ast.ModuleImportDecl, *ast.StructDecl, *ast.EnumDecl, *ast.TypeAliasDecl:
			// 非可执行顶层类型或引入声明无需构建函数体 CFG

		case *ast.FunctionDecl:
			if d.Body == nil {
				continue
			}
			fnSym := symTab.GlobalScope.LookupLocal(d.Name)
			if fnSym == nil {
				if report != nil {
					report.AddDiagnostic(diagnostic.Diagnostic{
						Code:        "WON-INT-001",
						Severity:    "error",
						Message:     fmt.Sprintf("顶层函数 '%s' 在构建 CFG 时缺少全局符号表记录", d.Name),
						File:        d.Span.File,
						Span:        d.Span,
						Explanation: "Phase 2B.1 所有权 CFG 要求所有可分析函数已在符号表内解析登记。",
					})
				}
				continue
			}
			fcfg := buildFunction(d.Name, fnSym, d, view, report)
			res.Functions = append(res.Functions, fcfg)
			res.BySymbol[fnSym.ID] = fcfg

		case *ast.ImplBlock:
			if d.TraitType != nil {
				continue
			}
			for _, m := range d.Methods {
				if m.Body == nil {
					continue
				}
				mSym := symTab.NodeSymbols[m]
				if mSym == nil {
					mSym = findMethodSymbol(d, m.Name, symTab)
				}
				if mSym == nil {
					if report != nil {
						report.AddDiagnostic(diagnostic.Diagnostic{
							Code:        "WON-INT-001",
							Severity:    "error",
							Message:     fmt.Sprintf("固有方法 '%s' 在构建 CFG 时缺少方法符号记录", m.Name),
							File:        m.Span.File,
							Span:        m.Span,
							Explanation: "Phase 2B.1 所有权 CFG 要求所有 impl 方法已在类型符号表中关联。",
						})
					}
					continue
				}
				qName := mSym.Name
				if mSym.OwnerSymID != 0 {
					if owner := symTab.ByID[mSym.OwnerSymID]; owner != nil {
						qName = owner.Name + "::" + mSym.Name
					}
				}
				fcfg := buildFunction(qName, mSym, m, view, report)
				res.Functions = append(res.Functions, fcfg)
				res.BySymbol[mSym.ID] = fcfg
			}

		case *ast.TraitDecl, *ast.ModuleDecl:
			// 已在声明检查阶段发出 WON-SEM-010

		default:
			if report != nil {
				report.AddDiagnostic(diagnostic.Diagnostic{
					Code:        "WON-INT-001",
					Severity:    "error",
					Message:     fmt.Sprintf("顶层声明类型 %T 在所有权 CFG 构建中未处理", decl),
					File:        decl.GetSpan().File,
					Span:        decl.GetSpan(),
					Explanation: "编译器 Fail-Closed 守卫拦截了未知顶层声明节点。",
				})
			}
		}
	}

	return res
}

func findMethodSymbol(ib *ast.ImplBlock, methodName string, symTab *symbols.Table) *symbols.Symbol {
	nt, ok := ib.TargetType.(*ast.NamedType)
	if !ok || len(nt.Path) == 0 {
		return nil
	}
	owner := symTab.GlobalScope.Lookup(nt.Path[len(nt.Path)-1])
	if owner == nil || owner.Methods == nil {
		return nil
	}
	return owner.Methods[methodName]
}

func buildFunction(name string, fnSym *symbols.Symbol, decl *ast.FunctionDecl, view SemanticView, report *diagnostic.Report) *FuncCFG {
	var retType types.TypeID
	if fnSym != nil {
		retType = fnSym.ReturnType
	}
	f := &FuncCFG{
		Name:       name,
		FuncSym:    fnSym,
		Decl:       decl,
		ReturnType: retType,
		Locals:     make(map[symbols.SymbolID]*LocalMeta),
	}
	b := &funcBuilder{
		view:   view,
		report: report,
		fn:     f,
	}

	entry := b.newBlock("entry")
	f.Entry = entry
	exit := b.newBlock("exit")
	f.Exit = exit
	f.Blocks[exit].Terminator = Terminator{Kind: TermReturn, Span: decl.Span}

	b.curBB = entry
	rootScope := b.pushScope(decl.Span)

	if decl.Body != nil {
		b.registerFunctionParams(decl)
		tailBV := b.lowerBlockStatements(decl.Body, true)
		if tailBV != InvalidBridgeVal {
			f.TailRetVal = tailBV
		}
	}

	if !b.isTerminated(b.curBB) {
		b.popScope(rootScope, decl.Span)
		var exitBridge *TerminatorBridge
		if f.TailRetVal != InvalidBridgeVal {
			exitBridge = &TerminatorBridge{RetVal: f.TailRetVal}
		}
		b.terminateGotoBridge(b.curBB, exit, exitBridge, decl.Span)
	} else {
		b.discardTopScope()
	}

	b.finalizeEdges()
	return f
}

func (b *funcBuilder) nextTemp() ValueID {
	b.fn.NextTemp++
	return b.fn.NextTemp
}

func (b *funcBuilder) nextLoan() LoanID {
	b.fn.NextLoan++
	return b.fn.NextLoan
}

func (b *funcBuilder) allocBridgeVal(typ types.TypeID, isJoin bool, span diagnostic.Span) BridgeValID {
	if typ == types.Invalid && b.view != nil && b.view.GetTypes() != nil {
		typ = b.view.GetTypes().Unit
	}
	b.fn.NextBridgeVal++
	id := b.fn.NextBridgeVal
	b.fn.BridgeVals = append(b.fn.BridgeVals, BridgeValDecl{
		ID:         id,
		Type:       typ,
		IsJoinTemp: isJoin,
		Span:       span,
	})
	return id
}

func (b *funcBuilder) pushCompute(op ComputeOp) BridgeValID {
	dest := b.allocBridgeVal(op.Type, false, op.Span)
	op.Dest = dest
	b.pendingComputes = append(b.pendingComputes, op)
	return dest
}

func (b *funcBuilder) flushComputes() []ComputeOp {
	if len(b.pendingComputes) == 0 {
		return nil
	}
	ops := b.pendingComputes
	b.pendingComputes = nil
	return ops
}

func (b *funcBuilder) lookupActiveLocalByName(name string) *symbols.Symbol {
	symTab := b.view.GetSymbols()
	for i := len(b.scopes) - 1; i >= 0; i-- {
		for j := len(b.scopes[i].locals) - 1; j >= 0; j-- {
			sid := b.scopes[i].locals[j]
			if sym := symTab.ByID[sid]; sym != nil && sym.Name == name {
				return sym
			}
		}
	}
	for _, sid := range b.fn.LocalOrder {
		if m := b.fn.Locals[sid]; m != nil && m.Sym != nil && m.Sym.Name == name {
			return m.Sym
		}
	}
	return nil
}

// isRefCarryingType 判断类型自身是否属于引用，或递归结构体/元组/数组/枚举中包含借用引用载体。
func (b *funcBuilder) isRefCarryingType(tid types.TypeID) bool {
	if tid == types.Invalid || b.view == nil || b.view.GetTypes() == nil {
		return false
	}
	visited := make(map[types.TypeID]bool, 8)
	return b.hasRefRec(tid, visited)
}

func (b *funcBuilder) hasRefRec(tid types.TypeID, visited map[types.TypeID]bool) bool {
	if tid == types.Invalid || visited[tid] {
		return false
	}
	visited[tid] = true
	tctx := b.view.GetTypes()
	symTab := b.view.GetSymbols()
	info := tctx.Info(tid)
	switch info.Kind {
	case types.KindRef:
		return true
	case types.KindTuple, types.KindSlice:
		if info.Elem != types.Invalid && b.hasRefRec(info.Elem, visited) {
			return true
		}
		for _, el := range info.Elems {
			if b.hasRefRec(el, visited) {
				return true
			}
		}
		return false
	case types.KindArray:
		return b.hasRefRec(info.Elem, visited)
	case types.KindStruct:
		if symTab == nil {
			return false
		}
		if sym := symTab.ByID[symbols.SymbolID(info.SymbolID)]; sym != nil {
			for _, f := range sym.Fields {
				ft := f.Type
				if len(sym.GenericParamIDs) > 0 && len(sym.GenericParamIDs) == len(info.GenericArgs) {
					subst := make(map[uint64]types.TypeID, len(info.GenericArgs))
					for i, gid := range sym.GenericParamIDs {
						subst[uint64(gid)] = info.GenericArgs[i]
					}
					ft = tctx.Substitute(ft, subst)
				}
				if b.hasRefRec(ft, visited) {
					return true
				}
			}
		}
		return false
	case types.KindEnum:
		for _, ga := range info.GenericArgs {
			if b.hasRefRec(ga, visited) {
				return true
			}
		}
		if symTab != nil {
			if sym := symTab.ByID[symbols.SymbolID(info.SymbolID)]; sym != nil {
				for _, v := range sym.Variants {
					for _, tp := range v.TupleTypes {
						if b.hasRefRec(tp, visited) {
							return true
						}
					}
					for _, sf := range v.StructFields {
						if b.hasRefRec(sf.Type, visited) {
							return true
						}
					}
				}
			}
		}
		return false
	default:
		return false
	}
}

// isDropWorthyType 判断类型自身是否属于需要 Drop 清理的拥有型资源（String、外部受管资源句柄或递归包含它们的复合聚合）。
func (b *funcBuilder) isDropWorthyType(tid types.TypeID) bool {
	if tid == types.Invalid || b.view == nil || b.view.GetTypes() == nil {
		return false
	}
	visited := make(map[types.TypeID]bool, 8)
	return b.hasDropResourceRec(tid, visited)
}

func (b *funcBuilder) hasDropResourceRec(tid types.TypeID, visited map[types.TypeID]bool) bool {
	if tid == types.Invalid || visited[tid] {
		return false
	}
	visited[tid] = true
	tctx := b.view.GetTypes()
	symTab := b.view.GetSymbols()
	if tid == tctx.StringT {
		return true
	}
	info := tctx.Info(tid)
	if info.Kind == types.KindString {
		return true
	}
	if info.Kind == types.KindRef || info.Kind == types.KindRawPtr || info.Kind == types.KindFn ||
		info.Kind == types.KindBool || info.Kind == types.KindChar || info.Kind == types.KindUnit || info.Kind == types.KindNever ||
		info.Kind == types.KindStr || info.Kind == types.KindSlice || tctx.IsInteger(tid) || tctx.IsFloat(tid) {
		return false
	}
	if tctx.IsCopy(tid) {
		return false
	}
	switch info.Kind {
	case types.KindArray:
		return b.hasDropResourceRec(info.Elem, visited)
	case types.KindTuple:
		for _, el := range info.Elems {
			if b.hasDropResourceRec(el, visited) {
				return true
			}
		}
		return false
	case types.KindStruct:
		if symTab != nil {
			if sym := symTab.ByID[symbols.SymbolID(info.SymbolID)]; sym != nil {
				if len(sym.Fields) == 0 {
					return !tctx.IsCopy(tid)
				}
				for _, f := range sym.Fields {
					ft := f.Type
					if len(sym.GenericParamIDs) > 0 && len(sym.GenericParamIDs) == len(info.GenericArgs) {
						subst := make(map[uint64]types.TypeID, len(info.GenericArgs))
						for i, gid := range sym.GenericParamIDs {
							subst[uint64(gid)] = info.GenericArgs[i]
						}
						ft = tctx.Substitute(ft, subst)
					}
					if b.hasDropResourceRec(ft, visited) {
						return true
					}
				}
			}
		}
		return false
	case types.KindEnum:
		for _, ga := range info.GenericArgs {
			if b.hasDropResourceRec(ga, visited) {
				return true
			}
		}
		if symTab != nil {
			if sym := symTab.ByID[symbols.SymbolID(info.SymbolID)]; sym != nil {
				for _, v := range sym.Variants {
					for _, tp := range v.TupleTypes {
						if b.hasDropResourceRec(tp, visited) {
							return true
						}
					}
					for _, sf := range v.StructFields {
						if b.hasDropResourceRec(sf.Type, visited) {
							return true
						}
					}
				}
			}
		}
		return false
	default:
		return false
	}
}

func (b *funcBuilder) emitInternalError(span diagnostic.Span, msg string) {
	if b.report == nil {
		return
	}
	b.report.AddDiagnostic(diagnostic.Diagnostic{
		Code:        "WON-INT-001",
		Severity:    "error",
		Message:     fmt.Sprintf("所有权 CFG 构建失败 (函数 '%s'): %s", b.fn.Name, msg),
		File:        span.File,
		Span:        span,
		Explanation: "编译器拒绝在存在未处理语法节点或缺失符号绑定的情况下认证所有权状态。",
	})
}

// emitUnsupportedError 对 Phase 2B.1 尚未提供等价安全 CFG 表示的受限语言结构发出 WON-SEM-010，避免误报为用户所有权违例。
func (b *funcBuilder) emitUnsupportedError(span diagnostic.Span, msg, explanation string) {
	if b.report == nil {
		return
	}
	b.report.AddDiagnostic(diagnostic.Diagnostic{
		Code:        "WON-SEM-010",
		Severity:    "error",
		Message:     msg,
		File:        span.File,
		Span:        span,
		Explanation: explanation,
	})
}

func (b *funcBuilder) registerFunctionParams(decl *ast.FunctionDecl) {
	symTab := b.view.GetSymbols()
	for idx, p := range decl.Params {
		matched := symTab.NodeSymbols[p]
		if matched == nil {
			pName := p.Name
			if p.IsSelf {
				pName = "self"
			}
			for _, sym := range symTab.All {
				if sym.Kind == symbols.SymParam && sym.Name == pName && sym.Span == p.Span {
					matched = sym
					break
				}
			}
		}
		if matched == nil {
			b.emitInternalError(p.Span, fmt.Sprintf("函数参数 '%s' 缺少已解析符号记录", p.Name))
			continue
		}
		b.registerLocal(matched, true, idx, true, 0)
		b.emit(Statement{
			Kind:  OpInitAssign,
			Place: b.placeForSym(matched, p.Span),
			Type:  matched.Type,
			Span:  p.Span,
		})
	}
}

func (b *funcBuilder) registerLocal(sym *symbols.Symbol, isParam bool, paramIdx int, hasInit bool, scopeID int) {
	if sym == nil {
		return
	}
	if _, exists := b.fn.Locals[sym.ID]; exists {
		return
	}
	b.fn.LocalOrder = append(b.fn.LocalOrder, sym.ID)
	b.fn.Locals[sym.ID] = &LocalMeta{
		Sym:      sym,
		Type:     sym.Type,
		IsParam:  isParam,
		ParamIdx: paramIdx,
		IsMut:    sym.IsMut,
		HasInit:  hasInit,
		ScopeID:  scopeID,
		Span:     sym.Span,
	}
}

func (b *funcBuilder) newBlock(label string) BlockID {
	id := BlockID(len(b.fn.Blocks))
	b.fn.Blocks = append(b.fn.Blocks, &BasicBlock{
		ID:    id,
		Label: label,
	})
	return id
}

func (b *funcBuilder) emit(stmt Statement) {
	if b.curBB == InvalidBlock || b.isTerminated(b.curBB) {
		b.pendingComputes = nil
		return
	}
	if comps := b.flushComputes(); len(comps) > 0 {
		if stmt.Bridge == nil {
			stmt.Bridge = &StatementBridge{}
		}
		stmt.Bridge.PreComputes = append(comps, stmt.Bridge.PreComputes...)
	}
	b.fn.Blocks[b.curBB].Statements = append(b.fn.Blocks[b.curBB].Statements, stmt)
}

func (b *funcBuilder) isTerminated(bb BlockID) bool {
	if bb == InvalidBlock || int(bb) >= len(b.fn.Blocks) {
		return true
	}
	return b.fn.Blocks[bb].Terminator.Kind != TermNone
}

func (b *funcBuilder) attachTermBridge(tb *TerminatorBridge) *TerminatorBridge {
	comps := b.flushComputes()
	if len(comps) == 0 {
		return tb
	}
	if tb == nil {
		tb = &TerminatorBridge{}
	}
	tb.PreComputes = append(comps, tb.PreComputes...)
	return tb
}

func (b *funcBuilder) terminateGoto(from, to BlockID, span diagnostic.Span) {
	b.terminateGotoBridge(from, to, nil, span)
}

func (b *funcBuilder) terminateGotoBridge(from, to BlockID, tb *TerminatorBridge, span diagnostic.Span) {
	if from == InvalidBlock || b.isTerminated(from) {
		b.pendingComputes = nil
		return
	}
	b.fn.Blocks[from].Terminator = Terminator{
		Kind:    TermGoto,
		Targets: []BlockID{to},
		Span:    span,
		Bridge:  b.attachTermBridge(tb),
	}
}

func (b *funcBuilder) terminateSwitch(from BlockID, targets []BlockID, span diagnostic.Span) {
	b.terminateSwitchBridge(from, targets, nil, span)
}

func (b *funcBuilder) terminateSwitchBridge(from BlockID, targets []BlockID, tb *TerminatorBridge, span diagnostic.Span) {
	if from == InvalidBlock || b.isTerminated(from) {
		b.pendingComputes = nil
		return
	}
	cp := make([]BlockID, len(targets))
	copy(cp, targets)
	b.fn.Blocks[from].Terminator = Terminator{
		Kind:    TermSwitchInt,
		Targets: cp,
		Span:    span,
		Bridge:  b.attachTermBridge(tb),
	}
}

func (b *funcBuilder) terminateReturn(from BlockID, span diagnostic.Span) {
	b.terminateReturnBridge(from, nil, span)
}

func (b *funcBuilder) terminateReturnBridge(from BlockID, tb *TerminatorBridge, span diagnostic.Span) {
	if from == InvalidBlock || b.isTerminated(from) {
		b.pendingComputes = nil
		return
	}
	b.fn.Blocks[from].Terminator = Terminator{
		Kind:    TermReturn,
		Targets: []BlockID{b.fn.Exit},
		Span:    span,
		Bridge:  b.attachTermBridge(tb),
	}
}

func (b *funcBuilder) pushScope(span diagnostic.Span) int {
	b.nextScope++
	sid := b.nextScope
	b.scopes = append(b.scopes, scopeFrame{id: sid})
	b.emit(Statement{Kind: OpScopeEnter, ScopeID: sid, Span: span})
	return sid
}

func (b *funcBuilder) popScope(expectedID int, span diagnostic.Span) {
	if len(b.scopes) == 0 {
		return
	}
	top := b.scopes[len(b.scopes)-1]
	b.scopes = b.scopes[:len(b.scopes)-1]
	localsCopy := make([]symbols.SymbolID, len(top.locals))
	copy(localsCopy, top.locals)
	b.emit(Statement{
		Kind:    OpScopeExit,
		ScopeID: top.id,
		Locals:  localsCopy,
		Span:    span,
	})
	if len(localsCopy) > 0 {
		deadCopy := make([]symbols.SymbolID, len(localsCopy))
		copy(deadCopy, localsCopy)
		b.emit(Statement{
			Kind:    OpStorageDead,
			ScopeID: top.id,
			Locals:  deadCopy,
			Span:    span,
		})
	}
	_ = expectedID
}

func (b *funcBuilder) discardTopScope() {
	if len(b.scopes) > 0 {
		b.scopes = b.scopes[:len(b.scopes)-1]
	}
}

func (b *funcBuilder) emitScopeExitsDownTo(depth int, span diagnostic.Span) {
	for i := len(b.scopes) - 1; i >= depth; i-- {
		frame := b.scopes[i]
		localsCopy := make([]symbols.SymbolID, len(frame.locals))
		copy(localsCopy, frame.locals)
		b.emit(Statement{
			Kind:    OpScopeExit,
			ScopeID: frame.id,
			Locals:  localsCopy,
			Span:    span,
		})
		if len(localsCopy) > 0 {
			deadCopy := make([]symbols.SymbolID, len(localsCopy))
			copy(deadCopy, localsCopy)
			b.emit(Statement{
				Kind:    OpStorageDead,
				ScopeID: frame.id,
				Locals:  deadCopy,
				Span:    span,
			})
		}
	}
}

func (b *funcBuilder) addLocalToTopScope(symID symbols.SymbolID) {
	if len(b.scopes) > 0 {
		idx := len(b.scopes) - 1
		b.scopes[idx].locals = append(b.scopes[idx].locals, symID)
	}
}

func (b *funcBuilder) placeForSym(sym *symbols.Symbol, span diagnostic.Span) Place {
	return Place{
		RootSymID: sym.ID,
		RootName:  sym.Name,
		RootType:  sym.Type,
		ElemType:  sym.Type,
		RootMut:   sym.IsMut,
		IsParam:   sym.Kind == symbols.SymParam,
		Span:      span,
	}
}

func (b *funcBuilder) lowerBlock(blk *ast.BlockStmt) {
	if blk == nil {
		return
	}
	sid := b.pushScope(blk.Span)
	_ = b.lowerBlockStatements(blk, false)
	if !b.isTerminated(b.curBB) {
		b.popScope(sid, blk.Span)
	} else {
		b.discardTopScope()
	}
}

func (b *funcBuilder) lowerBlockStatements(blk *ast.BlockStmt, trackTail bool) BridgeValID {
	if blk == nil {
		return InvalidBridgeVal
	}
	var tailBV BridgeValID
	for i, stmt := range blk.Statements {
		if b.isTerminated(b.curBB) {
			// 后续语句位于不可达死块，保留基本块节点但不连接任何可达前驱
			b.pendingComputes = nil
			deadBB := b.newBlock("unreachable")
			b.curBB = deadBB
		}
		if trackTail && i == len(blk.Statements)-1 {
			if es, isExpr := stmt.(*ast.ExprStmt); isExpr {
				_, tailBV = b.lowerExpr(es.Expr)
				continue
			}
		}
		b.lowerStmt(stmt)
	}
	return tailBV
}

func (b *funcBuilder) lowerStmt(stmt ast.Stmt) {
	if stmt == nil {
		return
	}
	switch s := stmt.(type) {
	case *ast.BlockStmt:
		b.lowerBlock(s)

	case *ast.LetStmt:
		b.lowerLetStmt(s)

	case *ast.AssignStmt:
		b.lowerAssignStmt(s)

	case *ast.IfStmt:
		b.lowerIfStmt(s)

	case *ast.WhileStmt:
		b.lowerWhileStmt(s)

	case *ast.ForStmt:
		b.lowerForStmt(s)

	case *ast.MatchExpr:
		b.lowerMatchExpr(s)

	case *ast.ReturnStmt:
		var retBV BridgeValID
		if s.Value != nil {
			var retTemp ValueID
			retTemp, retBV = b.lowerExpr(s.Value)
			retPlace, _ := b.extractPlace(s.Value)
			retType := b.view.ExprType(s.Value)
			retBV = b.maybeCoerceBridgeToSlice(retBV, retType, b.fn.ReturnType, s.Span)
			var stBridge *StatementBridge
			if retBV != InvalidBridgeVal {
				stBridge = &StatementBridge{SrcVal: retBV}
			}
			b.emit(Statement{
				Kind:    OpReturn,
				Place:   retPlace,
				SrcTemp: retTemp,
				Type:    retType,
				Span:    s.Span,
				Bridge:  stBridge,
			})
		}
		b.emitScopeExitsDownTo(0, s.Span)
		var tb *TerminatorBridge
		if retBV != InvalidBridgeVal {
			tb = &TerminatorBridge{RetVal: retBV}
		}
		b.terminateReturnBridge(b.curBB, tb, s.Span)

	case *ast.BreakStmt:
		if s.Value != nil {
			b.lowerExprValue(s.Value)
		}
		if len(b.loops) == 0 {
			b.emitInternalError(s.Span, "break 语句缺少外层循环上下文")
			return
		}
		lf := &b.loops[len(b.loops)-1]
		lf.breakEdges = true
		b.emitScopeExitsDownTo(lf.scopeDepth, s.Span)
		b.terminateGoto(b.curBB, lf.breakBB, s.Span)

	case *ast.ContinueStmt:
		if len(b.loops) == 0 {
			b.emitInternalError(s.Span, "continue 语句缺少外层循环上下文")
			return
		}
		lf := &b.loops[len(b.loops)-1]
		lf.continueHit = true
		b.emitScopeExitsDownTo(lf.scopeDepth, s.Span)
		b.terminateGoto(b.curBB, lf.continueBB, s.Span)

	case *ast.ExprStmt:
		b.lowerExprValue(s.Expr)

	case *ast.ScopeExpr, *ast.SpawnExpr:
		b.emitUnsupportedError(
			s.GetSpan(),
			"并发控制流原语 (scope/spawn) 尚未在当前所有权阶段启用",
			"结构化并发所有权校验属于后续独立里程碑。",
		)

	default:
		b.emitInternalError(stmt.GetSpan(), fmt.Sprintf("Encountered unhandled statement node %T in ownership CFG", stmt))
	}
}

func (b *funcBuilder) lowerLetStmt(s *ast.LetStmt) {
	curScopeID := 0
	if len(b.scopes) > 0 {
		curScopeID = b.scopes[len(b.scopes)-1].id
	}

	if s.Init == nil {
		sym := b.lookupDeclSym(s)
		if sym == nil {
			b.emitInternalError(s.Span, fmt.Sprintf("未初始化变量绑定 '%s' 缺少符号解析记录", s.Name))
			return
		}
		b.registerLocal(sym, false, -1, false, curScopeID)
		b.addLocalToTopScope(sym.ID)
		b.emit(Statement{
			Kind:  OpUninitDecl,
			Place: b.placeForSym(sym, s.Span),
			Type:  sym.Type,
			Span:  s.Span,
		})
		return
	}

	initTemp, initBV := b.lowerExpr(s.Init)
	copySrc, _ := b.extractCopySourcePlace(s.Init)

	if s.Pattern != nil {
		if ip, ok := s.Pattern.(*ast.IdentPattern); ok && b.view.VariantRef(ip) == nil {
			sym := b.view.GetSymbols().NodeSymbols[ip]
			if sym == nil {
				b.emitInternalError(ip.Span, fmt.Sprintf("模式绑定标识符 '%s' 缺少 SymbolID 映射", ip.Name))
				return
			}
			b.registerLocal(sym, false, -1, true, curScopeID)
			b.addLocalToTopScope(sym.ID)
			coercedBV := b.maybeCoerceBridgeToSlice(initBV, b.view.ExprType(s.Init), sym.Type, ip.Span)
			b.emit(Statement{
				Kind:      OpInitAssign,
				Place:     b.placeForSym(sym, ip.Span),
				SrcTemp:   initTemp,
				CopyPlace: copySrc,
				Type:      sym.Type,
				Span:      ip.Span,
				Bridge:    &StatementBridge{SrcVal: coercedBV},
			})
			return
		}
		b.registerPatternLocals(s.Pattern, true, curScopeID, initTemp, initBV, s.Span)
	} else if s.Name != "" && s.Name != "_" {
		sym := b.lookupDeclSym(s)
		if sym == nil {
			b.emitInternalError(s.Span, fmt.Sprintf("变量绑定 '%s' 缺少符号解析记录", s.Name))
			return
		}
		b.registerLocal(sym, false, -1, true, curScopeID)
		b.addLocalToTopScope(sym.ID)
		coercedBV := b.maybeCoerceBridgeToSlice(initBV, b.view.ExprType(s.Init), sym.Type, s.Span)
		b.emit(Statement{
			Kind:      OpInitAssign,
			Place:     b.placeForSym(sym, s.Span),
			SrcTemp:   initTemp,
			CopyPlace: copySrc,
			Type:      sym.Type,
			Span:      s.Span,
			Bridge:    &StatementBridge{SrcVal: coercedBV},
		})
	}
}

func (b *funcBuilder) lookupDeclSym(s *ast.LetStmt) *symbols.Symbol {
	symTab := b.view.GetSymbols()
	if sym := symTab.NodeSymbols[s]; sym != nil {
		return sym
	}
	if s.Pattern != nil {
		if sym := symTab.NodeSymbols[s.Pattern]; sym != nil {
			return sym
		}
	}
	return nil
}

func (b *funcBuilder) registerPatternLocalsWithSubProj(pat ast.Pattern, initNow bool, curScopeID int, srcTemp ValueID, srcBV BridgeValID, proj Projection, span diagnostic.Span) {
	b.registerPatternLocalsWithPath(pat, initNow, curScopeID, srcTemp, srcBV, []BridgeProjStep{projToBridgeStep(proj)}, types.Invalid, span)
}

func projToBridgeStep(proj Projection) BridgeProjStep {
	switch proj.Kind {
	case ProjDeref:
		return BridgeProjStep{Kind: BridgeProjDeref, ElemType: proj.ElemType}
	case ProjField:
		return BridgeProjStep{Kind: BridgeProjField, FieldName: proj.FieldName, FieldIndex: proj.FieldIndex, ElemType: proj.ElemType}
	case ProjTupleField:
		return BridgeProjStep{Kind: BridgeProjTupleField, FieldIndex: proj.FieldIndex, ElemType: proj.ElemType}
	case ProjDowncast:
		return BridgeProjStep{Kind: BridgeProjDowncast, VariantIdx: proj.VariantIdx, ElemType: proj.ElemType}
	default:
		return BridgeProjStep{Kind: BridgeProjField, FieldName: proj.FieldName, FieldIndex: proj.FieldIndex, ElemType: proj.ElemType}
	}
}

func (b *funcBuilder) bridgeValType(id BridgeValID) types.TypeID {
	if id == InvalidBridgeVal || b.fn == nil {
		return types.Invalid
	}
	idx := int(id) - 1
	if idx >= 0 && idx < len(b.fn.BridgeVals) && b.fn.BridgeVals[idx].ID == id {
		return b.fn.BridgeVals[idx].Type
	}
	for _, decl := range b.fn.BridgeVals {
		if decl.ID == id {
			return decl.Type
		}
	}
	return types.Invalid
}

func (b *funcBuilder) registerPatternLocalsWithPath(pat ast.Pattern, initNow bool, curScopeID int, srcTemp ValueID, srcBV BridgeValID, path []BridgeProjStep, curType types.TypeID, span diagnostic.Span) {
	symTab := b.view.GetSymbols()
	if ip, ok := pat.(*ast.IdentPattern); ok && b.view.VariantRef(ip) == nil {
		sym := symTab.NodeSymbols[ip]
		if sym == nil {
			b.emitInternalError(ip.Span, fmt.Sprintf("模式绑定标识符 '%s' 缺少 SymbolID 映射", ip.Name))
			return
		}
		b.registerLocal(sym, false, -1, initNow, curScopeID)
		b.addLocalToTopScope(sym.ID)
		op := OpInitAssign
		if !initNow {
			op = OpUninitDecl
		}
		var pPlace Place
		if srcTemp != InvalidValue && len(path) > 0 {
			last := path[len(path)-1]
			switch last.Kind {
			case BridgeProjField:
				pPlace = Place{Projections: []Projection{{Kind: ProjField, FieldName: last.FieldName, FieldIndex: last.FieldIndex, ElemType: last.ElemType}}}
			case BridgeProjTupleField:
				pPlace = Place{Projections: []Projection{{Kind: ProjTupleField, FieldIndex: last.FieldIndex, ElemType: last.ElemType}}}
			}
		}
		var pb *BridgePatternBind
		if srcBV != InvalidBridgeVal && len(path) > 0 {
			last := path[len(path)-1]
			pb = &BridgePatternBind{
				SourceVal:  srcBV,
				FieldName:  last.FieldName,
				TupleIndex: last.FieldIndex,
				HasSubProj: true,
				ProjPath:   append([]BridgeProjStep(nil), path...),
			}
		}
		b.emit(Statement{
			Kind:        op,
			Place:       b.placeForSym(sym, ip.Span),
			SrcTemp:     srcTemp,
			ParentPlace: pPlace,
			Type:        sym.Type,
			Span:        ip.Span,
			Bridge:      &StatementBridge{SrcVal: srcBV, PatternBind: pb},
		})
		return
	}
	b.registerPatternLocalsImpl(pat, initNow, curScopeID, srcTemp, srcBV, path, curType, span)
}

func (b *funcBuilder) registerPatternLocals(pat ast.Pattern, initNow bool, curScopeID int, srcTemp ValueID, srcBV BridgeValID, span diagnostic.Span) {
	initType := b.bridgeValType(srcBV)
	b.registerPatternLocalsImpl(pat, initNow, curScopeID, srcTemp, srcBV, nil, initType, span)
}

func (b *funcBuilder) registerPatternLocalsImpl(pat ast.Pattern, initNow bool, curScopeID int, srcTemp ValueID, srcBV BridgeValID, prefix []BridgeProjStep, curType types.TypeID, span diagnostic.Span) {
	if pat == nil {
		return
	}
	symTab := b.view.GetSymbols()
	tctx := b.view.GetTypes()
	switch p := pat.(type) {
	case *ast.WildcardPattern, *ast.LiteralPattern:
		return

	case *ast.IdentPattern:
		if b.view.VariantRef(p) != nil {
			return
		}
		sym := symTab.NodeSymbols[p]
		if sym == nil {
			b.emitInternalError(p.Span, fmt.Sprintf("模式绑定标识符 '%s' 缺少 SymbolID 映射", p.Name))
			return
		}
		b.registerLocal(sym, false, -1, initNow, curScopeID)
		b.addLocalToTopScope(sym.ID)
		op := OpInitAssign
		if !initNow {
			op = OpUninitDecl
		}
		var pb *BridgePatternBind
		if srcBV != InvalidBridgeVal && len(prefix) > 0 {
			last := prefix[len(prefix)-1]
			pb = &BridgePatternBind{
				SourceVal:  srcBV,
				FieldName:  last.FieldName,
				TupleIndex: last.FieldIndex,
				HasSubProj: true,
				ProjPath:   append([]BridgeProjStep(nil), prefix...),
			}
		}
		b.emit(Statement{
			Kind:    op,
			Place:   b.placeForSym(sym, p.Span),
			SrcTemp: srcTemp,
			Type:    sym.Type,
			Span:    p.Span,
			Bridge:  &StatementBridge{SrcVal: srcBV, PatternBind: pb},
		})

	case *ast.TuplePattern:
		var elems []types.TypeID
		if curType != types.Invalid && tctx != nil {
			elems = tctx.Info(curType).Elems
		}
		for idx, sub := range p.Elems {
			elemT := types.Invalid
			if idx < len(elems) {
				elemT = elems[idx]
			}
			nextPath := append(append([]BridgeProjStep(nil), prefix...), BridgeProjStep{
				Kind:       BridgeProjTupleField,
				FieldIndex: idx,
				ElemType:   elemT,
			})
			b.registerPatternLocalsWithPath(sub, initNow, curScopeID, srcTemp, srcBV, nextPath, elemT, span)
		}

	case *ast.StructPattern:
		for _, fp := range p.Fields {
			fType := findStructFieldType(curType, fp.Name, symTab, tctx)
			fIdx := findStructFieldIndex(curType, fp.Name, symTab, tctx)
			step := BridgeProjStep{Kind: BridgeProjField, FieldName: fp.Name, FieldIndex: fIdx, ElemType: fType}
			nextPath := append(append([]BridgeProjStep(nil), prefix...), step)
			if fp.Pattern != nil {
				b.registerPatternLocalsWithPath(fp.Pattern, initNow, curScopeID, srcTemp, srcBV, nextPath, fType, fp.Span)
			} else {
				sym := symTab.NodeSymbols[fp]
				if sym == nil {
					b.emitInternalError(fp.Span, fmt.Sprintf("结构体简写模式字段 '%s' 缺少 SymbolID 映射", fp.Name))
					return
				}
				b.registerLocal(sym, false, -1, initNow, curScopeID)
				b.addLocalToTopScope(sym.ID)
				op := OpInitAssign
				if !initNow {
					op = OpUninitDecl
				}
				var pPlace Place
				if srcTemp != InvalidValue {
					pPlace = Place{Projections: []Projection{{Kind: ProjField, FieldName: fp.Name, FieldIndex: fIdx, ElemType: fType}}}
				}
				var pb *BridgePatternBind
				if srcBV != InvalidBridgeVal {
					pb = &BridgePatternBind{
						SourceVal:  srcBV,
						FieldName:  fp.Name,
						HasSubProj: true,
						ProjPath:   nextPath,
					}
				}
				b.emit(Statement{
					Kind:        op,
					Place:       b.placeForSym(sym, fp.Span),
					SrcTemp:     srcTemp,
					ParentPlace: pPlace,
					Type:        sym.Type,
					Span:        fp.Span,
					Bridge:      &StatementBridge{SrcVal: srcBV, PatternBind: pb},
				})
			}
		}

	case *ast.EnumPattern:
		for _, arg := range p.Args {
			b.registerPatternLocalsImpl(arg, initNow, curScopeID, srcTemp, srcBV, prefix, types.Invalid, span)
		}

	case *ast.SlicePattern:
		for _, elem := range p.Elems {
			b.registerPatternLocalsImpl(elem, initNow, curScopeID, srcTemp, srcBV, prefix, types.Invalid, span)
		}

	default:
		b.emitInternalError(pat.GetSpan(), fmt.Sprintf("模式声明注册遇到未受支持的模式类型 %T", pat))
	}
}

func (b *funcBuilder) lowerAssignStmt(s *ast.AssignStmt) {
	lhsExpr := s.TargetExpr
	if lhsExpr == nil && s.Target != "" {
		lhsExpr = &ast.Identifier{Name: s.Target, Span: s.Span}
	}

	lhsPlace, hasPlace := b.extractPlace(lhsExpr)
	if !hasPlace {
		b.emitInternalError(s.Span, fmt.Sprintf("赋值目标表达式 (%T) 无法解析为所有权存储位置", lhsExpr))
		return
	}
	isCompound := s.Op != "" && s.Op != "="

	lhsIdxVals := b.lowerAssignTargetSubExprs(lhsExpr, isCompound, lhsPlace, s.Span)

	if isCompound {
		b.emit(Statement{
			Kind:  OpRead,
			Place: lhsPlace,
			Type:  lhsPlace.ElemType,
			Span:  lhsExpr.GetSpan(),
			Bridge: &StatementBridge{
				IndexVals: lhsIdxVals,
			},
		})
	}

	valTemp, valBV := b.lowerExpr(s.Value)

	var copySrc Place
	if !isCompound {
		copySrc, _ = b.extractCopySourcePlace(s.Value)
	}
	b.emit(Statement{
		Kind:      OpAssign,
		Place:     lhsPlace,
		SrcTemp:   valTemp,
		CopyPlace: copySrc,
		Type:      lhsPlace.ElemType,
		Span:      s.Span,
		Bridge: &StatementBridge{
			SrcVal:    valBV,
			IndexVals: lhsIdxVals,
			AssignOp:  s.Op,
		},
	})
}

func (b *funcBuilder) extractCopySourcePlace(expr ast.Expr) (Place, bool) {
	if expr == nil || b.view == nil || b.view.GetTypes() == nil {
		return Place{}, false
	}
	tctx := b.view.GetTypes()
	cur := expr
	for {
		if ce, ok := cur.(*ast.CastExpr); ok {
			et := b.view.ExprType(ce.Expr)
			if et != types.Invalid && tctx.Info(et).Kind == types.KindRawPtr {
				cur = ce.Expr
				continue
			}
		}
		break
	}
	p, ok := b.extractPlace(cur)
	if !ok {
		return Place{}, false
	}
	et := b.view.ExprType(cur)
	if et == types.Invalid {
		et = p.ElemType
	}
	if et != types.Invalid && tctx.IsCopy(et) {
		return p, true
	}
	return Place{}, false
}

func (b *funcBuilder) lowerAssignTargetSubExprs(lhs ast.Expr, isCompound bool, lhsPlace Place, span diagnostic.Span) []BridgeValID {
	switch e := lhs.(type) {
	case *ast.Identifier:
		// 根变量本身将由右侧求值后的 OpAssign 写入
		return nil

	case *ast.IndexExpr:
		if objPlace, ok := b.extractPlace(e.Object); ok {
			b.emit(Statement{
				Kind:  OpRead,
				Place: objPlace,
				Type:  objPlace.ElemType,
				Span:  e.Object.GetSpan(),
			})
		} else {
			b.lowerExprValue(e.Object)
		}
		_, idxBV := b.lowerExpr(e.Index)
		if idxBV != InvalidBridgeVal {
			return []BridgeValID{idxBV}
		}
		return nil

	case *ast.FieldAccessExpr:
		return b.lowerAssignTargetSubExprs(e.Object, isCompound, lhsPlace, span)

	case *ast.UnaryExpr:
		if e.Op != "*" {
			b.emitInternalError(e.Span, fmt.Sprintf("赋值左值遇到非解引用一元操作符 %q", e.Op))
			return nil
		}
		if ptrPlace, ok := b.extractPlace(e.Expr); ok {
			b.emit(Statement{
				Kind:  OpRead,
				Place: ptrPlace,
				Type:  ptrPlace.ElemType,
				Span:  e.Expr.GetSpan(),
			})
		} else {
			b.lowerExprValue(e.Expr)
		}
		return nil

	default:
		b.emitInternalError(lhs.GetSpan(), fmt.Sprintf("赋值左值包含未处理节点 %T", lhs))
		return nil
	}
}

func (b *funcBuilder) lowerIfStmt(s *ast.IfStmt) {
	b.lowerIfExpr(s, InvalidValue, InvalidBridgeVal, types.Invalid)
}

func (b *funcBuilder) lowerIfExpr(s *ast.IfStmt, destTemp ValueID, destBV BridgeValID, destType types.TypeID) {
	_, condBV := b.lowerExpr(s.Cond)
	condBB := b.curBB
	thenBB := b.newBlock("if.then")
	elseBB := b.newBlock("if.else")
	mergeBB := b.newBlock("if.merge")

	b.terminateSwitchBridge(condBB, []BlockID{thenBB, elseBB}, &TerminatorBridge{
		SwitchKind: BridgeSwitchIf,
		CondVal:    condBV,
	}, s.Span)

	b.curBB = thenBB
	if destTemp != InvalidValue || destBV != InvalidBridgeVal {
		yieldBV := b.lowerBlockWithResult(s.Then, destTemp, destBV, destType)
		thenEnd := b.curBB
		if !b.isTerminated(thenEnd) {
			var tb *TerminatorBridge
			if destBV != InvalidBridgeVal && yieldBV != InvalidBridgeVal {
				tb = &TerminatorBridge{YieldDest: destBV, YieldVal: yieldBV}
			}
			b.terminateGotoBridge(thenEnd, mergeBB, tb, s.Span)
		}
	} else {
		b.lowerBlock(s.Then)
		thenEnd := b.curBB
		if !b.isTerminated(thenEnd) {
			b.terminateGoto(thenEnd, mergeBB, s.Span)
		}
	}
	thenClosed := b.isTerminated(b.curBB) && len(b.fn.Blocks[b.curBB].Terminator.Targets) == 0 ||
		(b.fn.Blocks[b.curBB].Terminator.Kind == TermReturn)

	b.curBB = elseBB
	var elseEnd BlockID
	if s.Else != nil {
		if blk, isBlk := s.Else.(*ast.BlockStmt); isBlk && (destTemp != InvalidValue || destBV != InvalidBridgeVal) {
			yieldBV := b.lowerBlockWithResult(blk, destTemp, destBV, destType)
			elseEnd = b.curBB
			if !b.isTerminated(elseEnd) {
				var tb *TerminatorBridge
				if destBV != InvalidBridgeVal && yieldBV != InvalidBridgeVal {
					tb = &TerminatorBridge{YieldDest: destBV, YieldVal: yieldBV}
				}
				b.terminateGotoBridge(elseEnd, mergeBB, tb, s.Span)
			}
		} else if innerIf, isIf := s.Else.(*ast.IfStmt); isIf && (destTemp != InvalidValue || destBV != InvalidBridgeVal) {
			b.lowerIfExpr(innerIf, destTemp, destBV, destType)
			elseEnd = b.curBB
			if !b.isTerminated(elseEnd) {
				b.terminateGoto(elseEnd, mergeBB, s.Span)
			}
		} else {
			b.lowerStmt(s.Else)
			elseEnd = b.curBB
			if !b.isTerminated(elseEnd) {
				b.terminateGoto(elseEnd, mergeBB, s.Span)
			}
		}
	} else {
		elseEnd = b.curBB
		b.terminateGoto(elseEnd, mergeBB, s.Span)
	}
	elseClosed := s.Else != nil && b.fn.Blocks[elseEnd].Terminator.Kind == TermReturn ||
		b.fn.Blocks[elseEnd].Terminator.Kind == TermUnreachable
	// 同时按原逻辑检查 then/else 在追加 Goto mergeBB 前是否已闭合
	_ = thenClosed
	_ = elseClosed
	// Re-check whether mergeBB has zero incoming goto edges:
	hasIncomingToMerge := false
	for _, blk := range b.fn.Blocks {
		if blk.Terminator.Kind == TermGoto && len(blk.Terminator.Targets) == 1 && blk.Terminator.Targets[0] == mergeBB {
			hasIncomingToMerge = true
			break
		}
	}
	if !hasIncomingToMerge {
		b.fn.Blocks[mergeBB].Terminator = Terminator{Kind: TermUnreachable, Span: s.Span}
	}
	b.curBB = mergeBB
}

func (b *funcBuilder) lowerBlockWithResult(blk *ast.BlockStmt, destTemp ValueID, destBV BridgeValID, destType types.TypeID) BridgeValID {
	if blk == nil {
		return InvalidBridgeVal
	}
	sid := b.pushScope(blk.Span)
	resBV := b.lowerBlockStmtsWithResult(blk, destTemp, destBV, destType)
	if !b.isTerminated(b.curBB) {
		b.popScope(sid, blk.Span)
	} else {
		b.discardTopScope()
	}
	return resBV
}

func (b *funcBuilder) lowerBlockStmtsWithResult(blk *ast.BlockStmt, destTemp ValueID, destBV BridgeValID, destType types.TypeID) BridgeValID {
	if blk == nil {
		return InvalidBridgeVal
	}
	var yieldBV BridgeValID
	for i, stmt := range blk.Statements {
		if b.isTerminated(b.curBB) {
			b.pendingComputes = nil
			deadBB := b.newBlock("unreachable")
			b.curBB = deadBB
		}
		if (destTemp != InvalidValue || destBV != InvalidBridgeVal) && i == len(blk.Statements)-1 {
			if es, isExpr := stmt.(*ast.ExprStmt); isExpr {
				val, valBV := b.lowerExpr(es.Expr)
				yieldBV = valBV
				if val != InvalidValue && destTemp != InvalidValue {
					b.emit(Statement{
						Kind:    OpTempAssign,
						ValTemp: destTemp,
						SrcTemp: val,
						Type:    destType,
						Span:    es.Span,
						Bridge:  &StatementBridge{ResultVal: destBV, SrcVal: valBV},
					})
				}
				continue
			}
		}
		b.lowerStmt(stmt)
	}
	return yieldBV
}

func (b *funcBuilder) lowerWhileStmt(s *ast.WhileStmt) {
	headerBB := b.newBlock("while.cond")
	bodyBB := b.newBlock("while.body")
	exitBB := b.newBlock("while.exit")

	b.terminateGoto(b.curBB, headerBB, s.Span)

	b.curBB = headerBB
	_, condBV := b.lowerExpr(s.Cond)
	b.terminateSwitchBridge(headerBB, []BlockID{bodyBB, exitBB}, &TerminatorBridge{
		SwitchKind: BridgeSwitchWhile,
		CondVal:    condBV,
	}, s.Cond.GetSpan())

	b.loops = append(b.loops, loopFrame{
		breakBB:    exitBB,
		continueBB: headerBB,
		scopeDepth: len(b.scopes),
	})

	b.curBB = bodyBB
	b.lowerBlock(s.Body)
	if !b.isTerminated(b.curBB) {
		b.terminateGoto(b.curBB, headerBB, s.Span)
	}

	b.loops = b.loops[:len(b.loops)-1]
	b.curBB = exitBB
}

// lowerForStmt 降低 for 循环。
// 范围表达式迭代沿用既有路径（后端仍按 WON-GEN-002 关闭）；定长数组与只读动态切片迭代
// 采用显式归纳变量循环结构，保证每次迭代观察真实长度、空切片零次迭代、且不获取底层存储所有权。
func (b *funcBuilder) lowerForStmt(s *ast.ForStmt) {
	tctx := b.view.GetTypes()
	iterType := b.view.ExprType(s.Iter)
	elemType := types.Invalid
	iterIsBuffer := false
	if _, isRange := s.Iter.(*ast.RangeExpr); !isRange && iterType != types.Invalid && tctx != nil {
		info := tctx.Info(iterType)
		if info.Kind == types.KindRef {
			info = tctx.Info(info.Elem)
		}
		if info.Kind == types.KindArray || info.Kind == types.KindSlice {
			elemType = info.Elem
			iterIsBuffer = true
		}
	}
	if !iterIsBuffer {
		b.lowerRangeForStmt(s)
		return
	}
	b.lowerBufferForStmt(s, elemType)
}

// lowerRangeForStmt 保留范围表达式迭代的既有降低结构（后端仍按 WON-GEN-002 关闭）。
func (b *funcBuilder) lowerRangeForStmt(s *ast.ForStmt) {
	_, iterBV := b.lowerExpr(s.Iter)
	headerBB := b.newBlock("for.header")
	bodyBB := b.newBlock("for.body")
	exitBB := b.newBlock("for.exit")

	b.terminateGoto(b.curBB, headerBB, s.Span)
	b.terminateSwitchBridge(headerBB, []BlockID{bodyBB, exitBB}, &TerminatorBridge{
		SwitchKind: BridgeSwitchFor,
		CondVal:    iterBV,
	}, s.Span)

	b.loops = append(b.loops, loopFrame{
		breakBB:    exitBB,
		continueBB: headerBB,
		scopeDepth: len(b.scopes),
	})

	b.curBB = bodyBB
	sid := b.pushScope(s.Span)
	if s.Pattern != nil {
		b.registerPatternLocals(s.Pattern, true, sid, InvalidValue, iterBV, s.Span)
	}
	_ = b.lowerBlockStatements(s.Body, false)
	if !b.isTerminated(b.curBB) {
		b.popScope(sid, s.Span)
		b.terminateGoto(b.curBB, headerBB, s.Span)
	} else {
		b.discardTopScope()
	}

	b.loops = b.loops[:len(b.loops)-1]
	b.curBB = exitBB
}

// lowerBufferForStmt 以显式归纳变量实现定长数组 / 只读动态切片迭代。
// 归纳变量是编译器生成的隐藏 usize 局部变量，仅承载循环计数，不参与任何资源清理。
func (b *funcBuilder) lowerBufferForStmt(s *ast.ForStmt, elemType types.TypeID) {
	tctx := b.view.GetTypes()
	symTab := b.view.GetSymbols()

	// 1) 将可迭代对象求值为只读切片视图（零拷贝、无分配、不转移底层存储所有权）。
	viewTemp, viewBV, ok := b.lowerIterableAsSliceView(s.Iter)
	if !ok {
		return
	}
	_ = viewTemp

	// 2) 一次性计算切片长度（usize），后续迭代直接复用，避免重复取长度。
	//    复用既有 .len() 内建调用路径（BuiltinLen），与 &str / 定长数组保持同一形态，
	//    从而保证切片长度始终取自运行期切片描述符而非任何静态长度。
	_, lenBV := b.emitCallExpr(nil, "len", nil, tctx.USize, s.Span, nil, viewBV, CallMethodBuiltin, "")

	headerBB := b.newBlock("for.header")
	bodyBB := b.newBlock("for.body")
	incBB := b.newBlock("for.inc")
	exitBB := b.newBlock("for.exit")

	// 3) 归纳变量：隐藏的 usize 局部变量，循环入口初始化为 0。
	idxSym := symTab.AllocSymbol(symbols.SymVar, fmt.Sprintf("__won_for_idx_%d", len(b.fn.Blocks)), s.Span)
	idxSym.Type = tctx.USize
	idxSym.IsMut = true
	idxSym.Defined = true
	b.registerLocal(idxSym, false, -1, true, b.nextScope)
	idxPlace := b.placeForSym(idxSym, s.Span)

	zeroBV := b.pushCompute(ComputeOp{
		Kind:      CompConst,
		ConstKind: "int",
		IntText:   "0",
		Type:      tctx.USize,
		Span:      s.Span,
	})
	b.emit(Statement{
		Kind:   OpInitAssign,
		Place:  idxPlace,
		Type:   tctx.USize,
		Span:   s.Span,
		Bridge: &StatementBridge{SrcVal: zeroBV},
	})

	b.terminateGoto(b.curBB, headerBB, s.Span)

	// 4) 循环头：读取归纳变量并与切片长度比较，得到布尔条件。
	b.curBB = headerBB
	_, idxBV := b.lowerPlaceValueAccess(nil, idxPlace)
	condBV := b.pushCompute(ComputeOp{
		Kind:  CompBinary,
		Op:    "<",
		Left:  idxBV,
		Right: lenBV,
		Type:  tctx.Bool,
		Span:  s.Span,
	})
	b.terminateSwitchBridge(headerBB, []BlockID{bodyBB, exitBB}, &TerminatorBridge{
		SwitchKind: BridgeSwitchForIter,
		CondVal:    condBV,
	}, s.Span)

	b.loops = append(b.loops, loopFrame{
		breakBB:    exitBB,
		continueBB: incBB,
		scopeDepth: len(b.scopes),
	})

	// 5) 循环体：按当前下标读取元素（带运行时边界检查），随后落入归纳变量自增块。
	//    continue 跳转目标为自增块，保证 continue 同样推进归纳变量而不会造成死循环。
	b.curBB = bodyBB
	sid := b.pushScope(s.Span)
	_, bodyIdxBV := b.lowerPlaceValueAccess(nil, idxPlace)
	elemBV := b.pushCompute(ComputeOp{
		Kind: CompExtractIndex,
		Src:  viewBV,
		Left: bodyIdxBV,
		Type: elemType,
		Span: s.Span,
	})
	if s.Pattern != nil {
		b.registerPatternLocals(s.Pattern, true, sid, InvalidValue, elemBV, s.Span)
	}
	_ = b.lowerBlockStatements(s.Body, false)
	if !b.isTerminated(b.curBB) {
		b.popScope(sid, s.Span)
		b.terminateGoto(b.curBB, incBB, s.Span)
	} else {
		b.discardTopScope()
	}

	// 6) 归纳变量自增块：idx = idx + 1，随后回到循环头重新求值条件。
	b.curBB = incBB
	_, incIdxBV := b.lowerPlaceValueAccess(nil, idxPlace)
	oneBV := b.pushCompute(ComputeOp{
		Kind:      CompConst,
		ConstKind: "int",
		IntText:   "1",
		Type:      tctx.USize,
		Span:      s.Span,
	})
	nextBV := b.pushCompute(ComputeOp{
		Kind:  CompBinary,
		Op:    "+",
		Left:  incIdxBV,
		Right: oneBV,
		Type:  tctx.USize,
		Span:  s.Span,
	})
	b.emit(Statement{
		Kind:   OpAssign,
		Place:  idxPlace,
		Type:   tctx.USize,
		Span:   s.Span,
		Bridge: &StatementBridge{SrcVal: nextBV},
	})
	b.terminateGoto(b.curBB, headerBB, s.Span)

	b.loops = b.loops[:len(b.loops)-1]
	b.curBB = exitBB
}

// lowerIterableAsSliceView 将可迭代对象求值为只读动态切片视图的桥接值。
// 定长数组通过共享借用构造零拷贝视图；已是切片的表达式直接复用其视图值。
func (b *funcBuilder) lowerIterableAsSliceView(expr ast.Expr) (ValueID, BridgeValID, bool) {
	tctx := b.view.GetTypes()
	if tctx == nil {
		return InvalidValue, InvalidBridgeVal, false
	}
	// 以表达式的语义类型判定基底形态：定长数组需要共享借用后构造视图，已是切片则直接复用视图值。
	exprType := b.view.ExprType(expr)
	if exprType == types.Invalid {
		return InvalidValue, InvalidBridgeVal, false
	}
	info := tctx.Info(exprType)
	if info.Kind == types.KindRef {
		info = tctx.Info(info.Elem)
	}
	switch info.Kind {
	case types.KindSlice:
		// 已是只读切片视图：按值读取胖指针句柄（Copy 语义），不得再次借用底层存储
		t, bv := b.lowerExpr(expr)
		return t, bv, bv != InvalidBridgeVal
	case types.KindArray:
		// 定长数组：共享借用后构造零拷贝切片视图
		baseVal, baseBV, ok := b.lowerSliceViewBase(expr)
		if !ok {
			return InvalidValue, InvalidBridgeVal, false
		}
		viewBV := b.pushCompute(ComputeOp{
			Kind: CompSliceView,
			Src:  baseBV,
			Type: tctx.Ref(false, tctx.Slice(info.Elem)),
			Span: expr.GetSpan(),
		})
		return baseVal, viewBV, true
	}
	return InvalidValue, InvalidBridgeVal, false
}

// lowerSliceViewBase 降低只读切片视图的基底操作数。
// 定长数组 [T; N] 通过共享借用得到 &[T; N]（零拷贝借用，视图构造的输入）；
// 只读切片 &[T] 直接复用既有视图值本身，绝不再次借用底层存储。
func (b *funcBuilder) lowerSliceViewBase(expr ast.Expr) (ValueID, BridgeValID, bool) {
	tctx := b.view.GetTypes()
	if tctx == nil {
		return InvalidValue, InvalidBridgeVal, false
	}
	exprType := b.view.ExprType(expr)
	if exprType == types.Invalid {
		return InvalidValue, InvalidBridgeVal, false
	}
	info := tctx.Info(exprType)
	if info.Kind == types.KindRef {
		info = tctx.Info(info.Elem)
	}
	switch info.Kind {
	case types.KindSlice:
		t, bv := b.lowerExpr(expr)
		return t, bv, bv != InvalidBridgeVal
	case types.KindArray:
		place, ok := b.extractPlace(expr)
		if !ok {
			return InvalidValue, InvalidBridgeVal, false
		}
		pointee := place.ElemType
		if pointee == types.Invalid {
			pointee = exprType
		}
		if tctx.Info(pointee).Kind != types.KindArray {
			return InvalidValue, InvalidBridgeVal, false
		}
		idxVals := b.lowerPlaceAddressSubExprsVals(expr)
		refType := tctx.Ref(false, pointee)
		b.emit(Statement{
			Kind:   OpRead,
			Place:  place,
			Type:   pointee,
			Span:   expr.GetSpan(),
			Bridge: &StatementBridge{IndexVals: idxVals},
		})
		v := b.nextTemp()
		bv := b.allocBridgeVal(refType, false, expr.GetSpan())
		b.emit(Statement{
			Kind:       OpBorrowShared,
			Place:      place,
			Type:       refType,
			LoanID:     b.nextLoan(),
			BorrowKind: BorrowShared,
			ValTemp:    v,
			Span:       expr.GetSpan(),
			Bridge:     &StatementBridge{ResultVal: bv},
		})
		return v, bv, true
	}
	return InvalidValue, InvalidBridgeVal, false
}

// lowerMatchExpr 为 match 表达式的每个分支单独降低所有权语义，精确区分引用模式分支与按值移动分支，并忠实表达守卫落空流转。
func (b *funcBuilder) lowerMatchExpr(m *ast.MatchExpr) {
	b.lowerMatchExprVal(m, InvalidValue, InvalidBridgeVal, types.Invalid)
}

func (b *funcBuilder) lowerMatchExprVal(m *ast.MatchExpr, destTemp ValueID, destBV BridgeValID, destType types.TypeID) {
	subjPlace, hasSubjPlace := b.extractPlace(m.Subject)
	var subjBV BridgeValID
	if hasSubjPlace {
		// 在分发点仅检查标签判别式可读性，绝不在进入具体分支前提前吞并整个主体
		idxVals := b.lowerPlacePrereqsVals(m.Subject, subjPlace)
		subjType := b.view.ExprType(m.Subject)
		if subjType == types.Invalid {
			subjType = subjPlace.ElemType
		}
		subjBV = b.allocBridgeVal(subjType, false, m.Subject.GetSpan())
		b.emit(Statement{
			Kind:   OpRead,
			Place:  subjPlace,
			Type:   b.view.ExprType(m.Subject),
			Span:   m.Subject.GetSpan(),
			Bridge: &StatementBridge{ResultVal: subjBV, IndexVals: idxVals},
		})
	} else {
		_, subjBV = b.lowerExpr(m.Subject)
	}

	switchBB := b.curBB
	mergeBB := b.newBlock("match.merge")

	if len(m.Arms) == 0 {
		b.terminateGoto(switchBB, mergeBB, m.Span)
		b.curBB = mergeBB
		return
	}

	subjType := b.view.ExprType(m.Subject)
	if subjType == types.Invalid && hasSubjPlace {
		subjType = subjPlace.ElemType
	}
	baseSubjType := subjType
	if baseSubjType != types.Invalid && b.view.GetTypes() != nil && b.view.GetTypes().Info(baseSubjType).Kind == types.KindRef {
		baseSubjType = b.view.GetTypes().Info(baseSubjType).Elem
	}

	armTests := make([]BlockID, len(m.Arms))
	matchCases := make([]BridgeMatchCase, len(m.Arms))
	for i, arm := range m.Arms {
		armTests[i] = b.newBlock(fmt.Sprintf("match.arm%d.pat", i))
		mc := BridgeMatchCase{
			Label:        describePatternLabel(arm.Pattern, b.view),
			VariantIndex: -1,
			Guarded:      arm.Guard != nil,
			Target:       armTests[i],
		}
		if vi, vIdx := b.resolvePatternVariant(arm.Pattern, baseSubjType); vi != nil && vIdx >= 0 {
			mc.HasVariant = true
			mc.VariantName = vi.Name
			mc.VariantIndex = vIdx
		} else if lp, ok := arm.Pattern.(*ast.LiteralPattern); ok {
			if il, isInt := lp.Literal.(*ast.IntegerLiteral); isInt && il.Valid && il.Value != nil && il.Value.IsInt64() {
				mc.IsIntLiteral = true
				mc.IntValue = il.Value.Int64()
			} else if bl, isBool := lp.Literal.(*ast.BoolLiteral); isBool {
				mc.IsBoolLiteral = true
				mc.BoolValue = bl.Value
			}
		}
		matchCases[i] = mc
	}
	b.terminateSwitchBridge(switchBB, armTests, &TerminatorBridge{
		SwitchKind: BridgeSwitchMatch,
		CondVal:    subjBV,
		MatchCases: matchCases,
	}, m.Span)

	allDiverged := true
	for i, arm := range m.Arms {
		b.curBB = armTests[i]
		sid := b.pushScope(arm.Span)

		// 保守拒绝带守卫 'if' 的非 Copy 按值消费模式，防止守卫失败前提前提交不可逆的 OpMove 污染后续分支状态。
		if arm.Guard != nil && b.patternConsumesNonCopy(arm.Pattern) {
			b.emitUnsupportedError(
				arm.Pattern.GetSpan(),
				"Phase 2B.1.2 暂不支持在带守卫 'if' 条件的 match 分支中按值移出非 Copy 绑定",
				"当前尚未建立独立的守卫期临时借用语义；若提前提交 OpMove，守卫失败落空至后续分支时将产生错误的移动状态。请改用 'ref' 借用绑定或将条件判断移入分支体内部。",
			)
			b.popScope(sid, arm.Span)
			b.terminateGoto(b.curBB, mergeBB, arm.Span)
			allDiverged = false
			continue
		}

		if arm.Pattern != nil {
			b.applyArmPatternOwnership(arm.Pattern, subjPlace, hasSubjPlace, subjType, subjBV, sid)
		}

		if arm.Guard != nil {
			_, guardBV := b.lowerExpr(arm.Guard)
			guardBB := b.curBB
			armBodyBB := b.newBlock(fmt.Sprintf("match.arm%d.body", i))
			guardFailBB := b.newBlock(fmt.Sprintf("match.arm%d.gfail", i))
			b.terminateSwitchBridge(guardBB, []BlockID{armBodyBB, guardFailBB}, &TerminatorBridge{
				SwitchKind: BridgeSwitchMatchGuard,
				CondVal:    guardBV,
			}, arm.Guard.GetSpan())

			// 守卫失败路径先退出当前分支绑定作用域，再汇入后续候选分支或退出合并点
			b.curBB = guardFailBB
			b.popScopeKeepFrame(arm.Guard.GetSpan())
			if i+1 < len(m.Arms) {
				b.terminateGoto(guardFailBB, armTests[i+1], arm.Guard.GetSpan())
			} else {
				b.terminateGoto(guardFailBB, mergeBB, arm.Guard.GetSpan())
				allDiverged = false
			}

			b.curBB = armBodyBB
		}

		yieldBV := b.lowerBlockStmtsWithResult(arm.Body, destTemp, destBV, destType)
		if !b.isTerminated(b.curBB) {
			allDiverged = false
			b.popScope(sid, arm.Span)
			var tb *TerminatorBridge
			if destBV != InvalidBridgeVal && yieldBV != InvalidBridgeVal {
				tb = &TerminatorBridge{YieldDest: destBV, YieldVal: yieldBV}
			}
			b.terminateGotoBridge(b.curBB, mergeBB, tb, arm.Span)
		} else {
			b.discardTopScope()
		}
	}

	if allDiverged {
		b.fn.Blocks[mergeBB].Terminator = Terminator{Kind: TermUnreachable, Span: m.Span}
	}
	b.curBB = mergeBB
}

func describePatternLabel(pat ast.Pattern, view SemanticView) string {
	switch p := pat.(type) {
	case nil:
		return "_"
	case *ast.WildcardPattern:
		return "_"
	case *ast.IdentPattern:
		return p.Name
	case *ast.LiteralPattern:
		switch l := p.Literal.(type) {
		case *ast.IntegerLiteral:
			return l.Raw
		case *ast.BoolLiteral:
			return fmt.Sprintf("%v", l.Value)
		default:
			return "lit"
		}
	case *ast.EnumPattern:
		if len(p.Path) > 0 {
			return p.Path[len(p.Path)-1]
		}
		if vi := view.VariantRef(p); vi != nil {
			return vi.Name
		}
		return "enum"
	case *ast.StructPattern:
		if len(p.Path) > 0 {
			return p.Path[len(p.Path)-1]
		}
		return "struct"
	case *ast.TuplePattern:
		return "tuple"
	case *ast.SlicePattern:
		return "slice"
	default:
		return "pat"
	}
}

func (b *funcBuilder) popScopeKeepFrame(span diagnostic.Span) {
	if len(b.scopes) == 0 {
		return
	}
	top := b.scopes[len(b.scopes)-1]
	localsCopy := make([]symbols.SymbolID, len(top.locals))
	copy(localsCopy, top.locals)
	b.emit(Statement{
		Kind:    OpScopeExit,
		ScopeID: top.id,
		Locals:  localsCopy,
		Span:    span,
	})
	if len(localsCopy) > 0 {
		deadCopy := make([]symbols.SymbolID, len(localsCopy))
		copy(deadCopy, localsCopy)
		b.emit(Statement{
			Kind:    OpStorageDead,
			ScopeID: top.id,
			Locals:  deadCopy,
			Span:    span,
		})
	}
}

// applyArmPatternOwnership 按单个 match 分支的实际模式种类生成独立的所有权/移动/借用事件与绑定初始化。
func (b *funcBuilder) applyArmPatternOwnership(pat ast.Pattern, place Place, hasPlace bool, patType types.TypeID, subjBV BridgeValID, scopeID int) {
	if pat == nil {
		return
	}
	symTab := b.view.GetSymbols()
	tctx := b.view.GetTypes()
	baseType := patType
	isThroughRef := false
	if baseType != types.Invalid && tctx.Info(baseType).Kind == types.KindRef {
		isThroughRef = true
		baseType = tctx.Info(baseType).Elem
	}

	switch p := pat.(type) {
	case *ast.WildcardPattern, *ast.LiteralPattern:
		return

	case *ast.IdentPattern:
		if b.view.VariantRef(p) != nil {
			// 单元枚举变体仅检查判别式，不移出主体
			return
		}
		sym := symTab.NodeSymbols[p]
		if sym == nil {
			b.emitInternalError(p.Span, fmt.Sprintf("match 分支绑定 '%s' 缺少 SymbolID", p.Name))
			return
		}
		var initSrcTemp ValueID
		initSrcBV := subjBV
		if hasPlace {
			if p.IsRef {
				op := OpBorrowShared
				bk := BorrowShared
				if p.IsMut {
					op = OpBorrowMut
					bk = BorrowMut
				}
				borrowPlace := place
				var parentPlace Place
				reborrow := false
				if isThroughRef && !place.HasDeref() {
					borrowPlace = place.AppendProj(Projection{Kind: ProjDeref, ElemType: sym.Type}, sym.Type, p.Span)
				}
				if pPlace, isRB := b.extractReborrowParent(borrowPlace); isRB {
					reborrow = true
					parentPlace = pPlace
					op = OpReborrow
					if p.IsMut {
						bk = BorrowReborrowMut
					} else {
						bk = BorrowReborrowShared
					}
				}
				initSrcTemp = b.nextTemp()
				borrowType := sym.Type
				if tctx != nil && tctx.Info(borrowType).Kind != types.KindRef {
					elemT := borrowPlace.ElemType
					if elemT == types.Invalid {
						elemT = borrowType
					}
					borrowType = tctx.Ref(p.IsMut, elemT)
				}
				bBV := b.allocBridgeVal(borrowType, false, p.Span)
				initSrcBV = bBV
				b.emit(Statement{Kind: OpRead, Place: place, Type: place.ElemType, Span: p.Span})
				b.emit(Statement{
					Kind:        op,
					Place:       borrowPlace,
					Type:        borrowType,
					LoanID:      b.nextLoan(),
					BorrowKind:  bk,
					IsReborrow:  reborrow,
					ParentPlace: parentPlace,
					ValTemp:     initSrcTemp,
					Span:        p.Span,
					Bridge:      &StatementBridge{ResultVal: bBV},
				})
			} else if sym.Type != types.Invalid && !tctx.IsCopy(sym.Type) {
				if isThroughRef || place.HasDeref() || place.HasIndex() {
					// 通过引用/解引用匹配出的非 Copy 值按值绑定与直接解引用移出一致，触发 WON-MEM-008 防线
					pEmit := place
					if isThroughRef && !place.HasDeref() {
						pEmit = place.AppendProj(Projection{Kind: ProjDeref, ElemType: sym.Type}, sym.Type, p.Span)
					}
					if b.isRefCarryingType(sym.Type) {
						initSrcTemp = b.nextTemp()
					}
					mvBV := b.allocBridgeVal(sym.Type, false, p.Span)
					initSrcBV = mvBV
					b.emit(Statement{Kind: OpMove, Place: pEmit, Type: sym.Type, ValTemp: initSrcTemp, Span: p.Span, Bridge: &StatementBridge{ResultVal: mvBV}})
				} else {
					if b.isRefCarryingType(sym.Type) {
						initSrcTemp = b.nextTemp()
					}
					mvBV := b.allocBridgeVal(sym.Type, false, p.Span)
					initSrcBV = mvBV
					b.emit(Statement{Kind: OpMove, Place: place, Type: sym.Type, ValTemp: initSrcTemp, Span: p.Span, Bridge: &StatementBridge{ResultVal: mvBV}})
				}
			} else {
				// Copy 类型按值绑定同样记录显式 OpCopy 源读取，确保每个局部变量均有对应的源所有权操作且不产生伪 Move
				if b.isRefCarryingType(sym.Type) {
					initSrcTemp = b.nextTemp()
				}
				cpBV := b.allocBridgeVal(sym.Type, false, p.Span)
				initSrcBV = cpBV
				b.emit(Statement{Kind: OpCopy, Place: place, Type: sym.Type, ValTemp: initSrcTemp, Span: p.Span, Bridge: &StatementBridge{ResultVal: cpBV}})
			}
		}
		b.registerLocal(sym, false, -1, true, scopeID)
		b.addLocalToTopScope(sym.ID)
		b.emit(Statement{
			Kind:    OpInitAssign,
			Place:   b.placeForSym(sym, p.Span),
			SrcTemp: initSrcTemp,
			Type:    sym.Type,
			Span:    p.Span,
			Bridge:  &StatementBridge{SrcVal: initSrcBV},
		})

	case *ast.StructPattern:
		// 区分 1) 枚举结构体变体 vs 2) 直接结构体字段部分匹配
		if b.view.VariantRef(p) != nil {
			b.lowerOpaqueAggregatePattern(p, place, hasPlace, isThroughRef, patType, subjBV, scopeID)
			return
		}

		// 直接结构体解构拥有精确的 ProjField 投影标识：逐字段处理借用、Copy 读取与按字段部分移动
		for _, fp := range p.Fields {
			fieldPlace := place
			fType := findStructFieldType(baseType, fp.Name, symTab, tctx)
			if hasPlace {
				if isThroughRef && !place.HasDeref() {
					fieldPlace = place.AppendProj(Projection{Kind: ProjDeref, ElemType: baseType}, baseType, fp.Span)
				}
				fieldPlace = fieldPlace.AppendField(fp.Name, -1, fType, fp.Span)
			}

			if fp.Pattern == nil {
				sym := symTab.NodeSymbols[fp]
				if sym == nil {
					b.emitInternalError(fp.Span, fmt.Sprintf("结构体解构简写字段 '%s' 缺少 SymbolID", fp.Name))
					continue
				}
				var fieldValTemp ValueID
				var fieldBV BridgeValID
				if hasPlace {
					if b.isRefCarryingType(sym.Type) {
						fieldValTemp = b.nextTemp()
					}
					fieldBV = b.allocBridgeVal(sym.Type, false, fp.Span)
					if sym.Type != types.Invalid && !tctx.IsCopy(sym.Type) {
						b.emit(Statement{Kind: OpMove, Place: fieldPlace, Type: sym.Type, ValTemp: fieldValTemp, Span: fp.Span, Bridge: &StatementBridge{ResultVal: fieldBV}})
					} else {
						b.emit(Statement{Kind: OpCopy, Place: fieldPlace, Type: sym.Type, ValTemp: fieldValTemp, Span: fp.Span, Bridge: &StatementBridge{ResultVal: fieldBV}})
					}
				} else if subjBV != InvalidBridgeVal {
					fieldBV = b.pushCompute(ComputeOp{
						Kind:      CompExtractField,
						Src:       subjBV,
						FieldName: fp.Name,
						Type:      sym.Type,
						Span:      fp.Span,
					})
				}
				b.registerLocal(sym, false, -1, true, scopeID)
				b.addLocalToTopScope(sym.ID)
				b.emit(Statement{
					Kind:    OpInitAssign,
					Place:   b.placeForSym(sym, fp.Span),
					SrcTemp: fieldValTemp,
					Type:    sym.Type,
					Span:    fp.Span,
					Bridge:  &StatementBridge{SrcVal: fieldBV, PatternBind: &BridgePatternBind{SourceVal: subjBV, FieldName: fp.Name, HasSubProj: true}},
				})
				continue
			}

			if !hasPlace && subjBV != InvalidBridgeVal {
				fieldBV := b.pushCompute(ComputeOp{
					Kind:      CompExtractField,
					Src:       subjBV,
					FieldName: fp.Name,
					FieldIdx:  findStructFieldIndex(baseType, fp.Name, symTab, tctx),
					Type:      fType,
					Span:      fp.Span,
				})
				b.applyArmPatternOwnership(fp.Pattern, fieldPlace, hasPlace, fType, fieldBV, scopeID)
			} else {
				b.applyArmPatternOwnership(fp.Pattern, fieldPlace, hasPlace, fType, subjBV, scopeID)
			}
		}

	case *ast.EnumPattern, *ast.TuplePattern, *ast.SlicePattern:
		// 聚合解构模式通过 StatementBridge.PatternBind / BorrowProj 精确保留 ProjDowncast / ProjField / ProjTupleField 链
		b.lowerOpaqueAggregatePattern(p, place, hasPlace, isThroughRef, patType, subjBV, scopeID)

	default:
		b.emitInternalError(pat.GetSpan(), fmt.Sprintf("match 模式匹配遇到未处理的模式节点 %T", pat))
	}
}

func (b *funcBuilder) patternConsumesNonCopy(pat ast.Pattern) bool {
	if pat == nil {
		return false
	}
	symTab := b.view.GetSymbols()
	tctx := b.view.GetTypes()
	switch p := pat.(type) {
	case *ast.WildcardPattern, *ast.LiteralPattern:
		return false
	case *ast.IdentPattern:
		if p.IsRef || b.view.VariantRef(p) != nil {
			return false
		}
		sym := symTab.NodeSymbols[p]
		return sym != nil && sym.Type != types.Invalid && !tctx.IsCopy(sym.Type)
	case *ast.TuplePattern:
		for _, el := range p.Elems {
			if b.patternConsumesNonCopy(el) {
				return true
			}
		}
		return false
	case *ast.EnumPattern:
		for _, arg := range p.Args {
			if b.patternConsumesNonCopy(arg) {
				return true
			}
		}
		return false
	case *ast.StructPattern:
		for _, fp := range p.Fields {
			if fp.Pattern != nil {
				if b.patternConsumesNonCopy(fp.Pattern) {
					return true
				}
			} else if sym := symTab.NodeSymbols[fp]; sym != nil && sym.Type != types.Invalid && !tctx.IsCopy(sym.Type) {
				return true
			}
		}
		return false
	case *ast.SlicePattern:
		for _, el := range p.Elems {
			if b.patternConsumesNonCopy(el) {
				return true
			}
		}
		return false
	default:
		return false
	}
}

func (b *funcBuilder) lowerOpaqueAggregatePattern(pat ast.Pattern, place Place, hasPlace bool, isThroughRef bool, patType types.TypeID, subjBV BridgeValID, scopeID int) {
	tctx := b.view.GetTypes()
	symTab := b.view.GetSymbols()

	baseType := patType
	if baseType == types.Invalid && hasPlace {
		baseType = place.ElemType
	}
	if baseType != types.Invalid && tctx != nil && tctx.Info(baseType).Kind == types.KindRef {
		isThroughRef = true
		baseType = tctx.Info(baseType).Elem
	}

	type patBind struct {
		sym       *symbols.Symbol
		srcTemp   ValueID
		srcBV     BridgeValID
		fieldName string
		tupleIdx  int
		takeRef   bool
		takeMut   bool
		projPath  []BridgeProjStep
	}
	var bindings []patBind
	var borrowOps []Statement
	hasRef := false
	hasCopyBind := false
	hasNonCopyMove := false

	borrowPlace := place
	var parentPlace Place
	isReborrow := false
	var borrowInitialPath []BridgeProjStep
	if hasPlace {
		if isThroughRef && !place.HasDeref() {
			borrowPlace = place.AppendProj(Projection{Kind: ProjDeref, ElemType: baseType}, baseType, pat.GetSpan())
			borrowInitialPath = []BridgeProjStep{{Kind: BridgeProjDeref, ElemType: baseType}}
		}
		if pPlace, isRB := b.extractReborrowParent(borrowPlace); isRB {
			isReborrow = true
			parentPlace = pPlace
		}
	}

	var aggReadTemp ValueID
	ensureAggTemp := func() ValueID {
		if aggReadTemp == InvalidValue {
			aggReadTemp = b.nextTemp()
		}
		return aggReadTemp
	}
	var aggReadBV BridgeValID
	ensureAggBV := func(derefForMove bool) BridgeValID {
		if aggReadBV == InvalidBridgeVal {
			if hasPlace {
				bvType := place.ElemType
				if derefForMove && baseType != types.Invalid {
					bvType = baseType
				}
				aggReadBV = b.allocBridgeVal(bvType, false, pat.GetSpan())
			} else {
				aggReadBV = subjBV
			}
		}
		return aggReadBV
	}

	var valueInitialPath []BridgeProjStep
	if isThroughRef && !hasPlace {
		valueInitialPath = []BridgeProjStep{{Kind: BridgeProjDeref, ElemType: baseType}}
	}

	var walk func(node ast.Pattern, elemPlace Place, curType types.TypeID, valPath []BridgeProjStep, brwPath []BridgeProjStep)
	walk = func(node ast.Pattern, elemPlace Place, curType types.TypeID, valPath []BridgeProjStep, brwPath []BridgeProjStep) {
		if node == nil {
			return
		}
		switch p := node.(type) {
		case *ast.WildcardPattern, *ast.LiteralPattern:
			return
		case *ast.IdentPattern:
			if vi, _ := b.resolvePatternVariant(p, curType); vi != nil {
				return
			}
			sym := symTab.NodeSymbols[p]
			if sym == nil {
				b.emitInternalError(p.Span, fmt.Sprintf("嵌套模式绑定 '%s' 缺少 SymbolID", p.Name))
				return
			}
			if p.IsRef {
				hasRef = true
				op := OpBorrowShared
				bk := BorrowShared
				if p.IsMut {
					op = OpBorrowMut
					bk = BorrowMut
				}
				if isReborrow {
					op = OpReborrow
					if p.IsMut {
						bk = BorrowReborrowMut
					} else {
						bk = BorrowReborrowShared
					}
				}
				var bt ValueID
				var bBV BridgeValID
				if hasPlace {
					bt = b.nextTemp()
					borrowType := sym.Type
					if tctx != nil && tctx.Info(borrowType).Kind != types.KindRef {
						elemT := curType
						if elemT == types.Invalid {
							elemT = elemPlace.ElemType
						}
						if elemT == types.Invalid {
							elemT = borrowType
						}
						borrowType = tctx.Ref(p.IsMut, elemT)
					}
					bBV = b.allocBridgeVal(borrowType, false, p.Span)
					var bp []BridgeProjStep
					if len(brwPath) > 0 {
						bp = append([]BridgeProjStep(nil), brwPath...)
					}
					borrowOps = append(borrowOps, Statement{
						Kind:        op,
						Place:       elemPlace,
						Type:        borrowType,
						LoanID:      b.nextLoan(),
						BorrowKind:  bk,
						IsReborrow:  isReborrow,
						ParentPlace: parentPlace,
						ValTemp:     bt,
						Span:        p.Span,
						Bridge:      &StatementBridge{ResultVal: bBV, BorrowProj: bp, HasBorrowProj: len(bp) > 0},
					})
					bindings = append(bindings, patBind{sym: sym, srcTemp: bt, srcBV: bBV})
				} else if subjBV != InvalidBridgeVal {
					bp := append([]BridgeProjStep(nil), brwPath...)
					if isThroughRef && (len(bp) == 0 || bp[0].Kind != BridgeProjDeref) {
						bp = append([]BridgeProjStep{{Kind: BridgeProjDeref, ElemType: baseType}}, bp...)
					}
					bindings = append(bindings, patBind{
						sym:      sym,
						srcBV:    subjBV,
						takeRef:  true,
						takeMut:  p.IsMut,
						projPath: bp,
					})
				} else {
					bindings = append(bindings, patBind{sym: sym})
				}
			} else {
				isNonCopy := sym.Type != types.Invalid && !tctx.IsCopy(sym.Type)
				if isNonCopy {
					hasNonCopyMove = true
				} else {
					hasCopyBind = true
				}
				var st ValueID
				if hasPlace && b.isRefCarryingType(sym.Type) {
					st = ensureAggTemp()
				}
				vp := append([]BridgeProjStep(nil), valPath...)
				if hasPlace && isThroughRef && !isNonCopy && (len(vp) == 0 || vp[0].Kind != BridgeProjDeref) {
					vp = append([]BridgeProjStep{{Kind: BridgeProjDeref, ElemType: baseType}}, vp...)
				}
				bindings = append(bindings, patBind{
					sym:      sym,
					srcTemp:  st,
					srcBV:    ensureAggBV(isNonCopy),
					projPath: vp,
				})
			}
		case *ast.TuplePattern:
			var elems []types.TypeID
			if curType != types.Invalid && tctx != nil {
				elems = tctx.Info(curType).Elems
			}
			for idx, el := range p.Elems {
				nextPlace := elemPlace
				if hasPlace {
					nextPlace = elemPlace.AppendProj(Projection{Kind: ProjTupleField, FieldIndex: idx}, types.Invalid, el.GetSpan())
				}
				elType := types.Invalid
				if idx < len(elems) {
					elType = elems[idx]
				}
				step := BridgeProjStep{Kind: BridgeProjTupleField, FieldIndex: idx, ElemType: elType}
				nextValPath := append(append([]BridgeProjStep(nil), valPath...), step)
				nextBrwPath := append(append([]BridgeProjStep(nil), brwPath...), step)
				walk(el, nextPlace, elType, nextValPath, nextBrwPath)
			}
		case *ast.EnumPattern:
			vi, vIdx := b.resolvePatternVariant(p, curType)
			var subst map[uint64]types.TypeID
			if curType != types.Invalid && tctx != nil && symTab != nil {
				subst = buildEnumSubstMap(curType, tctx, symTab)
			}
			nextValBase := append([]BridgeProjStep(nil), valPath...)
			nextBrwBase := append([]BridgeProjStep(nil), brwPath...)
			if vi != nil && vIdx >= 0 {
				dc := BridgeProjStep{Kind: BridgeProjDowncast, VariantName: vi.Name, VariantIdx: vIdx, ElemType: curType}
				nextValBase = append(nextValBase, dc)
				nextBrwBase = append(nextBrwBase, dc)
			}
			for argIdx, arg := range p.Args {
				argType := types.Invalid
				if vi != nil && argIdx < len(vi.TupleTypes) {
					argType = vi.TupleTypes[argIdx]
					if len(subst) > 0 && tctx != nil {
						argType = tctx.Substitute(argType, subst)
					}
				}
				step := BridgeProjStep{Kind: BridgeProjTupleField, FieldIndex: argIdx, ElemType: argType}
				nextValPath := append(append([]BridgeProjStep(nil), nextValBase...), step)
				nextBrwPath := append(append([]BridgeProjStep(nil), nextBrwBase...), step)
				walk(arg, elemPlace, argType, nextValPath, nextBrwPath)
			}
		case *ast.StructPattern:
			vi, vIdx := b.resolvePatternVariant(p, curType)
			nextValBase := append([]BridgeProjStep(nil), valPath...)
			nextBrwBase := append([]BridgeProjStep(nil), brwPath...)
			var subst map[uint64]types.TypeID
			if vi != nil && vIdx >= 0 {
				dc := BridgeProjStep{Kind: BridgeProjDowncast, VariantName: vi.Name, VariantIdx: vIdx, ElemType: curType}
				nextValBase = append(nextValBase, dc)
				nextBrwBase = append(nextBrwBase, dc)
				if curType != types.Invalid && tctx != nil && symTab != nil {
					subst = buildEnumSubstMap(curType, tctx, symTab)
				}
			}
			for _, fp := range p.Fields {
				var fType types.TypeID
				fIdx := -1
				if vi != nil {
					for fi, sf := range vi.StructFields {
						if sf.Name == fp.Name {
							fIdx = fi
							fType = sf.Type
							if len(subst) > 0 && tctx != nil {
								fType = tctx.Substitute(fType, subst)
							}
							break
						}
					}
				} else {
					fType = findStructFieldType(curType, fp.Name, symTab, tctx)
					fIdx = findStructFieldIndex(curType, fp.Name, symTab, tctx)
				}
				step := BridgeProjStep{Kind: BridgeProjField, FieldName: fp.Name, FieldIndex: fIdx, ElemType: fType}
				nextValPath := append(append([]BridgeProjStep(nil), nextValBase...), step)
				nextBrwPath := append(append([]BridgeProjStep(nil), nextBrwBase...), step)
				if fp.Pattern != nil {
					walk(fp.Pattern, elemPlace, fType, nextValPath, nextBrwPath)
				} else if sym := symTab.NodeSymbols[fp]; sym != nil {
					isNonCopy := sym.Type != types.Invalid && !tctx.IsCopy(sym.Type)
					if isNonCopy {
						hasNonCopyMove = true
					} else {
						hasCopyBind = true
					}
					var st ValueID
					if hasPlace && b.isRefCarryingType(sym.Type) {
						st = ensureAggTemp()
					}
					vp := nextValPath
					if hasPlace && isThroughRef && !isNonCopy && (len(vp) == 0 || vp[0].Kind != BridgeProjDeref) {
						vp = append([]BridgeProjStep{{Kind: BridgeProjDeref, ElemType: baseType}}, vp...)
					}
					bindings = append(bindings, patBind{
						sym:       sym,
						srcTemp:   st,
						srcBV:     ensureAggBV(isNonCopy),
						fieldName: fp.Name,
						projPath:  vp,
					})
				} else {
					b.emitInternalError(fp.Span, fmt.Sprintf("嵌套结构体简写字段 '%s' 缺少 SymbolID", fp.Name))
				}
			}
		case *ast.SlicePattern:
			for _, el := range p.Elems {
				walk(el, elemPlace, types.Invalid, valPath, brwPath)
			}
		default:
			b.emitInternalError(node.GetSpan(), fmt.Sprintf("聚合模式内部包含未处理的节点 %T", node))
		}
	}

	walk(pat, borrowPlace, baseType, valueInitialPath, borrowInitialPath)

	// 无子元素投影的非直接聚合模式若同时混合 ref 借用与非 Copy 移动，
	// 会在同一根位置上既 Borrow 又 Move 导致语义矛盾，故保守发出 WON-SEM-010 拒绝认证，绝不静默丢弃借用事件。
	if hasRef && hasNonCopyMove {
		b.emitUnsupportedError(
			pat.GetSpan(),
			"Phase 2B.1.2 暂不支持在枚举/元组/切片聚合模式中同时混合 'ref' 借用与非 Copy 按值移动绑定",
			"当前 CFG 仅对直接结构体模式提供字段级 ProjField 拆分；请统一改用 'ref' 借用所有字段，或拆分为直接结构体字段匹配。",
		)
		return
	}

	if hasPlace {
		if hasNonCopyMove {
			movePlace := place
			if isThroughRef && !place.HasDeref() {
				movePlace = place.AppendProj(Projection{Kind: ProjDeref, ElemType: baseType}, baseType, pat.GetSpan())
			}
			b.emit(Statement{Kind: OpMove, Place: movePlace, Type: baseType, ValTemp: aggReadTemp, Span: pat.GetSpan(), Bridge: &StatementBridge{ResultVal: ensureAggBV(true)}})
		} else {
			if hasRef {
				b.emit(Statement{Kind: OpRead, Place: place, Type: place.ElemType, Span: pat.GetSpan()})
				for _, bop := range borrowOps {
					b.emit(bop)
				}
			}
			if hasCopyBind {
				b.emit(Statement{Kind: OpCopy, Place: place, Type: place.ElemType, ValTemp: aggReadTemp, Span: pat.GetSpan(), Bridge: &StatementBridge{ResultVal: ensureAggBV(false)}})
			}
		}
	}

	for _, bd := range bindings {
		b.registerLocal(bd.sym, false, -1, true, scopeID)
		b.addLocalToTopScope(bd.sym.ID)
		var stBridge *StatementBridge
		if bd.srcBV != InvalidBridgeVal || subjBV != InvalidBridgeVal {
			var pb *BridgePatternBind
			if len(bd.projPath) > 0 || bd.fieldName != "" || bd.takeRef {
				pb = &BridgePatternBind{
					SourceVal:  bd.srcBV,
					FieldName:  bd.fieldName,
					TupleIndex: bd.tupleIdx,
					HasSubProj: len(bd.projPath) > 0,
					TakeRef:    bd.takeRef,
					TakeRefMut: bd.takeMut,
					ProjPath:   bd.projPath,
				}
			}
			stBridge = &StatementBridge{
				SrcVal:      bd.srcBV,
				PatternBind: pb,
			}
		}
		b.emit(Statement{
			Kind:    OpInitAssign,
			Place:   b.placeForSym(bd.sym, bd.sym.Span),
			SrcTemp: bd.srcTemp,
			Type:    bd.sym.Type,
			Span:    bd.sym.Span,
			Bridge:  stBridge,
		})
	}
}

func (b *funcBuilder) resolvePatternVariant(pat ast.Pattern, subjType types.TypeID) (*symbols.VariantInfo, int) {
	if pat == nil {
		return nil, -1
	}
	tctx := b.view.GetTypes()
	symTab := b.view.GetSymbols()
	vi := b.view.VariantRef(pat)
	var enumSym *symbols.Symbol
	if tctx != nil && symTab != nil && subjType != types.Invalid {
		info := tctx.Info(subjType)
		if info.Kind == types.KindEnum {
			enumSym = symTab.ByID[symbols.SymbolID(info.SymbolID)]
		}
	}
	if vi == nil && enumSym != nil && enumSym.VariantMap != nil {
		switch p := pat.(type) {
		case *ast.IdentPattern:
			if !p.IsRef && !p.IsMut {
				vi = enumSym.VariantMap[p.Name]
			}
		case *ast.EnumPattern:
			if len(p.Path) > 0 {
				vi = enumSym.VariantMap[p.Path[len(p.Path)-1]]
			}
		case *ast.StructPattern:
			if len(p.Path) > 0 {
				vi = enumSym.VariantMap[p.Path[len(p.Path)-1]]
			}
		}
	}
	if vi == nil {
		return nil, -1
	}
	if enumSym != nil {
		for idx := range enumSym.Variants {
			if enumSym.Variants[idx].Name == vi.Name {
				return vi, idx
			}
		}
	}
	return vi, 0
}

func buildEnumSubstMap(enumType types.TypeID, tctx *types.Context, symTab *symbols.Table) map[uint64]types.TypeID {
	info := tctx.Info(enumType)
	enumSym := symTab.ByID[symbols.SymbolID(info.SymbolID)]
	if enumSym == nil || len(enumSym.GenericParamIDs) == 0 || len(enumSym.GenericParamIDs) != len(info.GenericArgs) {
		return nil
	}
	subst := make(map[uint64]types.TypeID, len(info.GenericArgs))
	for i, gid := range enumSym.GenericParamIDs {
		subst[uint64(gid)] = info.GenericArgs[i]
	}
	return subst
}

func findStructFieldIndex(structType types.TypeID, fieldName string, symTab *symbols.Table, tctx *types.Context) int {
	if structType == types.Invalid || tctx == nil || symTab == nil {
		return -1
	}
	info := tctx.Info(structType)
	if info.Kind != types.KindStruct {
		return -1
	}
	sym := symTab.ByID[symbols.SymbolID(info.SymbolID)]
	if sym == nil {
		return -1
	}
	for i, f := range sym.Fields {
		if f.Name == fieldName {
			return i
		}
	}
	return -1
}

func findStructFieldType(structType types.TypeID, fieldName string, symTab *symbols.Table, tctx *types.Context) types.TypeID {
	if structType == types.Invalid || tctx == nil || symTab == nil {
		return types.Invalid
	}
	info := tctx.Info(structType)
	if info.Kind != types.KindStruct {
		return types.Invalid
	}
	sym := symTab.ByID[symbols.SymbolID(info.SymbolID)]
	if sym == nil || sym.FieldMap == nil {
		return types.Invalid
	}
	fi := sym.FieldMap[fieldName]
	if fi == nil {
		return types.Invalid
	}
	if len(sym.GenericParamIDs) > 0 && len(sym.GenericParamIDs) == len(info.GenericArgs) {
		subst := make(map[uint64]types.TypeID, len(info.GenericArgs))
		for i, gid := range sym.GenericParamIDs {
			subst[uint64(gid)] = info.GenericArgs[i]
		}
		return tctx.Substitute(fi.Type, subst)
	}
	return fi.Type
}

// maybeCoerceBridgeToSlice 在上下文期望类型为只读切片 &[T] 而实值类型为 &[T; N] 时，
// 补充发出 CompSliceView，使调用实参、返回表达式与变量绑定无需依赖具体 AST 语法节点形态。
func (b *funcBuilder) maybeCoerceBridgeToSlice(bv BridgeValID, srcType, targetType types.TypeID, span diagnostic.Span) BridgeValID {
	if bv == InvalidBridgeVal || b.view == nil || b.view.GetTypes() == nil {
		return bv
	}
	tctx := b.view.GetTypes()
	if srcType == types.Invalid {
		srcType = b.bridgeValType(bv)
	}
	if srcType == types.Invalid || targetType == types.Invalid {
		return bv
	}
	srcInfo := tctx.Info(srcType)
	if srcInfo.Kind != types.KindRef || srcInfo.IsMut {
		return bv
	}
	if _, needsSlice := b.sliceCoercionElem(targetType, srcInfo.Elem); !needsSlice {
		return bv
	}
	return b.pushCompute(ComputeOp{
		Kind: CompSliceView,
		Src:  bv,
		Type: targetType,
		Span: span,
	})
}

// sliceCoercionElem 判定一次只读借用是否需要非定尺寸强制转换为只读动态切片 &[T]。
// 仅当目标类型为只读切片引用、而源被借类型为同元素类型的定长数组时成立；此时返回切片元素类型。
func (b *funcBuilder) sliceCoercionElem(targetType, borrowedType types.TypeID) (types.TypeID, bool) {
	if b.view == nil || b.view.GetTypes() == nil {
		return types.Invalid, false
	}
	tctx := b.view.GetTypes()
	if targetType == types.Invalid || borrowedType == types.Invalid {
		return types.Invalid, false
	}
	targetInfo := tctx.Info(targetType)
	if targetInfo.Kind != types.KindRef || targetInfo.IsMut {
		return types.Invalid, false
	}
	targetElem := tctx.Info(targetInfo.Elem)
	if targetElem.Kind != types.KindSlice {
		return types.Invalid, false
	}
	srcInfo := tctx.Info(borrowedType)
	if srcInfo.Kind != types.KindArray || srcInfo.Elem != targetElem.Elem {
		return types.Invalid, false
	}
	return targetElem.Elem, true
}

// lowerExprValue 按所有权与求值顺序降低任意右值表达式，并在末尾对任何未知 AST 表达式触发 WON-INT-001。
func (b *funcBuilder) lowerExprValue(expr ast.Expr) {
	_, _ = b.lowerExpr(expr)
}

func (b *funcBuilder) lowerExprVal(expr ast.Expr) ValueID {
	vt, _ := b.lowerExpr(expr)
	return vt
}

func (b *funcBuilder) lowerExpr(expr ast.Expr) (ValueID, BridgeValID) {
	if expr == nil {
		return InvalidValue, InvalidBridgeVal
	}

	if place, ok := b.extractPlace(expr); ok {
		return b.lowerPlaceValueAccess(expr, place)
	}

	exprType := b.view.ExprType(expr)
	tctx := b.view.GetTypes()
	switch e := expr.(type) {
	case *ast.IntegerLiteral:
		intStr := e.Raw
		if e.Value != nil {
			intStr = e.Value.String()
		}
		bv := b.pushCompute(ComputeOp{
			Kind:      CompConst,
			ConstKind: "int",
			IntText:   intStr,
			Type:      exprType,
			Span:      e.Span,
		})
		return InvalidValue, bv

	case *ast.FloatLiteral:
		bv := b.pushCompute(ComputeOp{
			Kind:      CompConst,
			ConstKind: "float",
			FloatVal:  e.Value,
			FloatRaw:  e.Raw,
			Type:      exprType,
			Span:      e.Span,
		})
		return InvalidValue, bv

	case *ast.BoolLiteral:
		bv := b.pushCompute(ComputeOp{
			Kind:      CompConst,
			ConstKind: "bool",
			BoolVal:   e.Value,
			Type:      exprType,
			Span:      e.Span,
		})
		return InvalidValue, bv

	case *ast.CharLiteral:
		bv := b.pushCompute(ComputeOp{
			Kind:      CompConst,
			ConstKind: "char",
			RuneVal:   e.Value,
			Type:      exprType,
			Span:      e.Span,
		})
		return InvalidValue, bv

	case *ast.ByteLiteral:
		bv := b.pushCompute(ComputeOp{
			Kind:      CompConst,
			ConstKind: "byte",
			ByteVal:   e.Value,
			Type:      exprType,
			Span:      e.Span,
		})
		return InvalidValue, bv

	case *ast.PathExpr:
		vi := b.view.VariantRef(e)
		vIdx := -1
		vName := ""
		if len(e.Segments) == 2 {
			vName = e.Segments[1]
			if vi != nil {
				vName = vi.Name
			}
			if e.Segments[0] == "Option" && e.Segments[1] == "None" {
				vIdx = 1
			}
		}
		if vi != nil && exprType != types.Invalid && tctx != nil {
			if enumSym := b.view.GetSymbols().ByID[symbols.SymbolID(tctx.Info(exprType).SymbolID)]; enumSym != nil {
				for idx, cand := range enumSym.Variants {
					if cand.Name == vi.Name {
						vIdx = idx
						break
					}
				}
			}
		}
		bv := b.pushCompute(ComputeOp{
			Kind:        CompEnumUnit,
			VariantInfo: vi,
			VariantIdx:  vIdx,
			VariantName: vName,
			Type:        exprType,
			Span:        e.Span,
		})
		return InvalidValue, bv

	case *ast.StringLiteral:
		if b.isRefCarryingType(exprType) {
			v := b.nextTemp()
			bv := b.allocBridgeVal(exprType, false, e.Span)
			b.emit(Statement{
				Kind:    OpStaticRef,
				ValTemp: v,
				Type:    exprType,
				Span:    e.Span,
				Bridge: &StatementBridge{
					ResultVal: bv,
					PreComputes: []ComputeOp{{
						Kind:      CompConst,
						Dest:      bv,
						ConstKind: "string",
						StrVal:    e.Value,
						Type:      exprType,
						Span:      e.Span,
					}},
				},
			})
			return v, bv
		}
		bv := b.pushCompute(ComputeOp{
			Kind:      CompConst,
			ConstKind: "string",
			StrVal:    e.Value,
			Type:      exprType,
			Span:      e.Span,
		})
		return InvalidValue, bv

	case *ast.InterpolatedStringExpr:
		parts := make([]BridgeInterpPart, 0, len(e.Parts))
		for _, part := range e.Parts {
			if part.IsExpr && part.Expr != nil {
				_, pv := b.lowerExpr(part.Expr)
				parts = append(parts, BridgeInterpPart{IsExpr: true, Value: pv})
			} else {
				parts = append(parts, BridgeInterpPart{IsExpr: false, Literal: part.Literal})
			}
		}
		bv := b.pushCompute(ComputeOp{
			Kind:        CompInterpString,
			InterpParts: parts,
			Type:        exprType,
			Span:        e.Span,
		})
		return InvalidValue, bv

	case *ast.ArrayLiteral:
		if v, bv, ok := b.lowerAggregateExprsWithCleanup(e.Elems, func(i int, tv ValueID) AggTemp {
			return AggTemp{Index: i, Temp: tv}
		}, "array", nil, nil, exprType, e.Span); ok {
			return v, bv
		}
		var aggTemps []AggTemp
		aggItems := make([]BridgeAggItem, 0, len(e.Elems))
		for idx, el := range e.Elems {
			tv, ebv := b.lowerExpr(el)
			if tv != InvalidValue {
				aggTemps = append(aggTemps, AggTemp{Index: idx, Temp: tv})
			}
			aggItems = append(aggItems, BridgeAggItem{FieldIndex: idx, Value: ebv})
		}
		if len(aggTemps) > 0 || b.isRefCarryingType(exprType) {
			v := b.nextTemp()
			bv := b.allocBridgeVal(exprType, false, e.Span)
			b.emit(Statement{
				Kind:     OpAggregate,
				AggTemps: aggTemps,
				ValTemp:  v,
				Type:     exprType,
				Span:     e.Span,
				Bridge: &StatementBridge{
					ResultVal: bv,
					PreComputes: []ComputeOp{{
						Kind:     CompAggregate,
						Dest:     bv,
						AggKind:  "array",
						AggItems: aggItems,
						Type:     exprType,
						Span:     e.Span,
					}},
				},
			})
			return v, bv
		}
		bv := b.pushCompute(ComputeOp{
			Kind:     CompAggregate,
			AggKind:  "array",
			AggItems: aggItems,
			Type:     exprType,
			Span:     e.Span,
		})
		return InvalidValue, bv

	case *ast.ArrayRepeatLiteral:
		var aggTemps []AggTemp
		tv, ebv := b.lowerExpr(e.Elem)
		if tv != InvalidValue {
			aggTemps = append(aggTemps, AggTemp{Index: -1, Temp: tv})
		}
		aggItems := []BridgeAggItem{{FieldIndex: 0, Value: ebv}}
		if len(aggTemps) > 0 || b.isRefCarryingType(exprType) {
			v := b.nextTemp()
			bv := b.allocBridgeVal(exprType, false, e.Span)
			b.emit(Statement{
				Kind:     OpAggregate,
				AggTemps: aggTemps,
				ValTemp:  v,
				Type:     exprType,
				Span:     e.Span,
				Bridge: &StatementBridge{
					ResultVal: bv,
					PreComputes: []ComputeOp{{
						Kind:      CompAggregate,
						Dest:      bv,
						AggKind:   "array_repeat",
						AggItems:  aggItems,
						RepeatLen: e.Count,
						Type:      exprType,
						Span:      e.Span,
					}},
				},
			})
			return v, bv
		}
		bv := b.pushCompute(ComputeOp{
			Kind:      CompAggregate,
			AggKind:   "array_repeat",
			AggItems:  aggItems,
			RepeatLen: e.Count,
			Type:      exprType,
			Span:      e.Span,
		})
		return InvalidValue, bv

	case *ast.TupleLiteral:
		if len(e.Elems) == 0 {
			bv := b.pushCompute(ComputeOp{Kind: CompConst, ConstKind: "unit", Type: exprType, Span: e.Span})
			return InvalidValue, bv
		}
		if v, bv, ok := b.lowerAggregateExprsWithCleanup(e.Elems, func(i int, tv ValueID) AggTemp {
			return AggTemp{Index: i, Temp: tv}
		}, "tuple", nil, nil, exprType, e.Span); ok {
			return v, bv
		}
		var aggTemps []AggTemp
		aggItems := make([]BridgeAggItem, 0, len(e.Elems))
		for idx, el := range e.Elems {
			tv, ebv := b.lowerExpr(el)
			if tv != InvalidValue {
				aggTemps = append(aggTemps, AggTemp{Index: idx, Temp: tv})
			}
			aggItems = append(aggItems, BridgeAggItem{FieldIndex: idx, Value: ebv})
		}
		if len(aggTemps) > 0 || b.isRefCarryingType(exprType) {
			v := b.nextTemp()
			bv := b.allocBridgeVal(exprType, false, e.Span)
			b.emit(Statement{
				Kind:     OpAggregate,
				AggTemps: aggTemps,
				ValTemp:  v,
				Type:     exprType,
				Span:     e.Span,
				Bridge: &StatementBridge{
					ResultVal: bv,
					PreComputes: []ComputeOp{{
						Kind:     CompAggregate,
						Dest:     bv,
						AggKind:  "tuple",
						AggItems: aggItems,
						Type:     exprType,
						Span:     e.Span,
					}},
				},
			})
			return v, bv
		}
		bv := b.pushCompute(ComputeOp{
			Kind:     CompAggregate,
			AggKind:  "tuple",
			AggItems: aggItems,
			Type:     exprType,
			Span:     e.Span,
		})
		return InvalidValue, bv

	case *ast.StructLiteral:
		aggKind := "struct"
		vi := b.view.VariantRef(e)
		if vi != nil {
			aggKind = "enum_variant"
		}
		fieldExprs := make([]ast.Expr, 0, len(e.Fields))
		fieldNames := make([]string, 0, len(e.Fields))
		for _, f := range e.Fields {
			fVal := f.Value
			if fVal == nil {
				fVal = &ast.Identifier{Name: f.Name, Span: f.Span}
			}
			fieldExprs = append(fieldExprs, fVal)
			fieldNames = append(fieldNames, f.Name)
		}
		if v, bv, ok := b.lowerAggregateExprsWithCleanup(fieldExprs, func(i int, tv ValueID) AggTemp {
			return AggTemp{FieldName: fieldNames[i], Index: i, Temp: tv}
		}, aggKind, fieldNames, vi, exprType, e.Span); ok {
			return v, bv
		}
		var aggTemps []AggTemp
		aggItems := make([]BridgeAggItem, 0, len(e.Fields))
		for idx, f := range e.Fields {
			var fbv BridgeValID
			var shPlace Place
			if f.Value != nil {
				var tv ValueID
				tv, fbv = b.lowerExpr(f.Value)
				if tv != InvalidValue {
					aggTemps = append(aggTemps, AggTemp{FieldName: f.Name, Index: idx, Temp: tv})
				}
			} else if sym := b.lookupActiveLocalByName(f.Name); sym != nil {
				shPlace = b.placeForSym(sym, f.Span)
			}
			aggItems = append(aggItems, BridgeAggItem{
				FieldName:  f.Name,
				FieldIndex: idx,
				Value:      fbv,
				Shorthand:  shPlace,
			})
		}
		if len(aggTemps) > 0 || b.isRefCarryingType(exprType) {
			v := b.nextTemp()
			bv := b.allocBridgeVal(exprType, false, e.Span)
			b.emit(Statement{
				Kind:     OpAggregate,
				AggTemps: aggTemps,
				ValTemp:  v,
				Type:     exprType,
				Span:     e.Span,
				Bridge: &StatementBridge{
					ResultVal: bv,
					PreComputes: []ComputeOp{{
						Kind:        CompAggregate,
						Dest:        bv,
						AggKind:     aggKind,
						AggItems:    aggItems,
						VariantInfo: vi,
						Type:        exprType,
						Span:        e.Span,
					}},
				},
			})
			return v, bv
		}
		bv := b.pushCompute(ComputeOp{
			Kind:        CompAggregate,
			AggKind:     aggKind,
			AggItems:    aggItems,
			VariantInfo: vi,
			Type:        exprType,
			Span:        e.Span,
		})
		return InvalidValue, bv

	case *ast.Identifier:
		// 非局部/参数标识符（如枚举单元构造器 / 函数名），检查符号确实已解析
		sym := b.view.GetSymbols().NodeSymbols[e]
		if sym == nil {
			b.emitInternalError(e.Span, fmt.Sprintf("标识符表达式 '%s' 缺少已解析符号记录", e.Name))
			return InvalidValue, InvalidBridgeVal
		}
		if sym.Kind == symbols.SymEnumVariant {
			vIdx := -1
			if sym.Name == "None" {
				vIdx = 1
			} else if owner := b.view.GetSymbols().ByID[sym.OwnerSymID]; owner != nil {
				for idx, cand := range owner.Variants {
					if cand.Name == sym.Name {
						vIdx = idx
						break
					}
				}
			}
			bv := b.pushCompute(ComputeOp{
				Kind:        CompEnumUnit,
				VariantIdx:  vIdx,
				VariantName: sym.Name,
				Type:        exprType,
				Span:        e.Span,
			})
			return InvalidValue, bv
		}
		bv := b.pushCompute(ComputeOp{
			Kind:    CompFuncRef,
			FuncSym: sym,
			Type:    exprType,
			Span:    e.Span,
		})
		return InvalidValue, bv

	case *ast.FieldAccessExpr:
		objTV, objBV := b.lowerExpr(e.Object)
		fieldIdx := -1
		if objType := b.view.ExprType(e.Object); objType != types.Invalid && tctx != nil {
			oi := tctx.Info(objType)
			if oi.Kind == types.KindStruct {
				if stSym := b.view.GetSymbols().ByID[symbols.SymbolID(oi.SymbolID)]; stSym != nil {
					for idx, sf := range stSym.Fields {
						if sf.Name == e.Field {
							fieldIdx = idx
							break
						}
					}
				}
			}
		}
		bv := b.pushCompute(ComputeOp{
			Kind:      CompExtractField,
			Src:       objBV,
			FieldName: e.Field,
			FieldIdx:  fieldIdx,
			Type:      exprType,
			Span:      e.Span,
		})
		return objTV, bv

	case *ast.IndexExpr:
		var objVal ValueID = InvalidValue
		var objBV BridgeValID = InvalidBridgeVal
		var idxBV, rStartBV, rEndBV BridgeValID
		var isRange, inclusive, hasConstIdx, baseOK bool
		var constIdx int64
		if rng, isRng := e.Index.(*ast.RangeExpr); isRng {
			isRange = true
			inclusive = rng.Inclusive
			// 切片子范围截取是借用操作：定长数组基底先共享借用以建立生命周期与无损借用约束，
			// 只读切片基底直接复用既有视图值；随后基于该基底构造带范围的只读动态切片视图。
			objVal, objBV, baseOK = b.lowerSliceViewBase(e.Object)
			if !baseOK {
				b.emitInternalError(e.Object.GetSpan(), "切片子范围截取的基底既非定长数组亦非只读动态切片")
				return InvalidValue, InvalidBridgeVal
			}
			if rng.Start != nil {
				_, rStartBV = b.lowerExpr(rng.Start)
			}
			if rng.End != nil {
				_, rEndBV = b.lowerExpr(rng.End)
			}
		} else {
			objVal, objBV = b.lowerExpr(e.Object)
			_, idxBV = b.lowerExpr(e.Index)
			if lit, isLit := e.Index.(*ast.IntegerLiteral); isLit && lit.Valid && lit.Value != nil && lit.Value.IsInt64() {
				hasConstIdx = true
				constIdx = lit.Value.Int64()
			}
		}
		if isRange {
			// 范围索引语义为只读动态切片视图构造 &[T]，而非元素抽取。
			bv := b.pushCompute(ComputeOp{
				Kind:        CompSliceView,
				Src:         objBV,
				RangeStart:  rStartBV,
				RangeEnd:    rEndBV,
				IsInclusive: inclusive,
				Type:        exprType,
				Span:        e.Span,
			})
			return objVal, bv
		}
		bv := b.pushCompute(ComputeOp{
			Kind:        CompExtractIndex,
			Src:         objBV,
			Left:        idxBV,
			HasConstIdx: hasConstIdx,
			ConstIdx:    constIdx,
			Type:        exprType,
			Span:        e.Span,
		})
		return objVal, bv

	case *ast.RangeExpr:
		_, startBV := b.lowerExpr(e.Start)
		_, endBV := b.lowerExpr(e.End)
		bv := b.pushCompute(ComputeOp{
			Kind:        CompRange,
			RangeStart:  startBV,
			RangeEnd:    endBV,
			IsInclusive: e.Inclusive,
			Type:        exprType,
			Span:        e.Span,
		})
		return InvalidValue, bv

	case *ast.CastExpr:
		_, subBV := b.lowerExpr(e.Expr)
		bv := b.pushCompute(ComputeOp{
			Kind:       CompCast,
			Src:        subBV,
			TargetType: exprType,
			Type:       exprType,
			Span:       e.Span,
		})
		return InvalidValue, bv

	case *ast.UnaryExpr:
		tv, subBV := b.lowerExpr(e.Expr)
		bv := b.pushCompute(ComputeOp{
			Kind: CompUnary,
			Op:   e.Op,
			Src:  subBV,
			Type: exprType,
			Span: e.Span,
		})
		return tv, bv

	case *ast.BorrowExpr:
		targetPlace, ok := b.extractPlace(e.Expr)
		if ok {
			idxVals := b.lowerPlaceAddressSubExprsVals(e.Expr)
			opKind := OpBorrowShared
			bk := BorrowShared
			if e.IsMut {
				opKind = OpBorrowMut
				bk = BorrowMut
			}
			var parentPlace Place
			isReborrow := false
			if pPlace, isRB := b.extractReborrowParent(targetPlace); isRB {
				isReborrow = true
				parentPlace = pPlace
				opKind = OpReborrow
				if e.IsMut {
					bk = BorrowReborrowMut
				} else {
					bk = BorrowReborrowShared
				}
			}
			v := b.nextTemp()
			// 借用的真实类型由被借位置的元素类型决定（&[T; N] / &[T] / &mut ...）；
			// 非定尺寸强制转换 (&[T; N] -> &[T]) 在借用之后额外构造切片视图。
			pointeeType := targetPlace.ElemType
			if pointeeType == types.Invalid {
				pointeeType = exprType
			}
			refType := tctx.Ref(e.IsMut, pointeeType)
			bv := b.allocBridgeVal(refType, false, e.Span)
			b.emit(Statement{
				Kind:  OpRead,
				Place: targetPlace,
				Type:  targetPlace.ElemType,
				Span:  e.Span,
				Bridge: &StatementBridge{
					IndexVals: idxVals,
				},
			})
			b.emit(Statement{
				Kind:        opKind,
				Place:       targetPlace,
				Type:        refType,
				LoanID:      b.nextLoan(),
				BorrowKind:  bk,
				IsReborrow:  isReborrow,
				ParentPlace: parentPlace,
				ValTemp:     v,
				Span:        e.Span,
				Bridge: &StatementBridge{
					ResultVal: bv,
					IndexVals: idxVals,
				},
			})
			// 非定尺寸强制转换：定长数组的共享借用可无损提升为只读动态切片视图 &[T]。
			if !e.IsMut {
				if _, needsSlice := b.sliceCoercionElem(exprType, pointeeType); needsSlice {
					viewBV := b.pushCompute(ComputeOp{
						Kind: CompSliceView,
						Src:  bv,
						Type: exprType,
						Span: e.Span,
					})
					return v, viewBV
				}
			}
			return v, bv
		}
		return b.lowerExpr(e.Expr)

	case *ast.BinaryExpr:
		if e.Op == "and" || e.Op == "or" {
			_, leftBV := b.lowerExpr(e.Left)
			condBB := b.curBB
			rhsBB := b.newBlock("logic.rhs")
			mergeBB := b.newBlock("logic.merge")
			joinBV := b.allocBridgeVal(exprType, true, e.Span)
			sk := BridgeSwitchLogicAnd
			shortVal := false
			if e.Op == "or" {
				sk = BridgeSwitchLogicOr
				shortVal = true
			}
			b.terminateSwitchBridge(condBB, []BlockID{rhsBB, mergeBB}, &TerminatorBridge{
				SwitchKind:         sk,
				CondVal:            leftBV,
				YieldDest:          joinBV,
				ShortCircuitEnable: true,
				ShortCircuitVal:    shortVal,
			}, e.Span)
			b.curBB = rhsBB
			_, rightBV := b.lowerExpr(e.Right)
			if !b.isTerminated(b.curBB) {
				b.terminateGotoBridge(b.curBB, mergeBB, &TerminatorBridge{
					YieldDest: joinBV,
					YieldVal:  rightBV,
				}, e.Span)
			}
			b.curBB = mergeBB
			return InvalidValue, joinBV
		}
		_, lBV := b.lowerExpr(e.Left)
		_, rBV := b.lowerExpr(e.Right)
		bv := b.pushCompute(ComputeOp{
			Kind:  CompBinary,
			Op:    e.Op,
			Left:  lBV,
			Right: rBV,
			Type:  exprType,
			Span:  e.Span,
		})
		return InvalidValue, bv

	case *ast.TryExpr:
		inner, innerBV := b.lowerExpr(e.Expr)
		tryBB := b.curBB
		okBB := b.newBlock("try.ok")
		errBB := b.newBlock("try.err")
		b.terminateSwitchBridge(tryBB, []BlockID{okBB, errBB}, &TerminatorBridge{
			SwitchKind: BridgeSwitchTry,
			CondVal:    innerBV,
			MatchCases: []BridgeMatchCase{
				{Label: "Ok", VariantIndex: 0, Target: okBB},
				{Label: "Err", VariantIndex: 1, Target: errBB},
			},
		}, e.Span)
		b.curBB = errBB
		b.emitScopeExitsDownTo(0, e.Span)
		b.terminateReturnBridge(errBB, &TerminatorBridge{TryErrSourceVal: innerBV}, e.Span)
		b.curBB = okBB
		unwrapBV := b.pushCompute(ComputeOp{
			Kind: CompTryUnwrap,
			Src:  innerBV,
			Type: exprType,
			Span: e.Span,
		})
		return inner, unwrapBV

	case *ast.CallExpr:
		if e.Callee == "" && e.CalleeExpr != nil {
			b.lowerExprValue(e.CalleeExpr)
		}
		calSym := b.view.CallTarget(e)
		callCat := CallNormal
		if e.Callee == "println" || e.Callee == "print" || e.Callee == "panic" || e.Callee == "assert" || e.Callee == "bytes_equal" {
			callCat = CallBuiltin
		} else if e.Callee == "Some" || e.Callee == "Ok" || e.Callee == "Err" || (calSym != nil && calSym.Kind == symbols.SymEnumVariant) {
			callCat = CallEnumVariant
			if calSym != nil && calSym.Kind == symbols.SymEnumVariant {
				if vi := b.view.VariantRef(e); vi != nil && vi.Kind == symbols.VariantTuple && len(e.Args) >= 2 {
					if v, bv, ok := b.lowerAggregateExprsWithCleanup(e.Args, func(i int, tv ValueID) AggTemp {
						return AggTemp{Index: i, Temp: tv}
					}, "enum_variant", nil, vi, exprType, e.Span); ok {
						return v, bv
					}
				}
			}
		}
		var genericArgs []types.TypeID
		if gaProvider, ok := b.view.(interface{ CallGenericArgList(ast.Expr) []types.TypeID }); ok {
			genericArgs = gaProvider.CallGenericArgList(e)
		}
		return b.emitCallExpr(calSym, e.Callee, e.Args, exprType, e.Span, nil, InvalidBridgeVal, callCat, "", genericArgs...)

	case *ast.NamespacedCallExpr:
		calSym := b.view.CallTarget(e)
		name := e.Namespace + "::" + e.Function
		callCat := CallForeignFFI
		foreignNS := e.Namespace
		if vi := b.view.VariantRef(e); vi != nil || e.Namespace == "Option" || e.Namespace == "Result" {
			callCat = CallEnumVariant
			foreignNS = ""
			if vi != nil && vi.Kind == symbols.VariantTuple && len(e.Args) >= 2 {
				if v, bv, ok := b.lowerAggregateExprsWithCleanup(e.Args, func(i int, tv ValueID) AggTemp {
					return AggTemp{Index: i, Temp: tv}
				}, "enum_variant", nil, vi, exprType, e.Span); ok {
					return v, bv
				}
			}
		} else if calSym != nil {
			callCat = CallNormal
			foreignNS = ""
		}
		return b.emitCallExpr(calSym, name, e.Args, exprType, e.Span, nil, InvalidBridgeVal, callCat, foreignNS)

	case *ast.MethodCallExpr:
		calSym := b.view.CallTarget(e)
		var recvPtr *ValueID
		var recvBV BridgeValID
		if calSym != nil && calSym.HasSelf && !calSym.SelfIsRef {
			rv, rbv := b.lowerExpr(e.Receiver)
			if rv != InvalidValue {
				recvPtr = &rv
			}
			recvBV = rbv
		} else if p, ok := b.extractPlace(e.Receiver); ok {
			idxVals := b.lowerPlaceAddressSubExprsVals(e.Receiver)
			b.emit(Statement{
				Kind:   OpRead,
				Place:  p,
				Type:   p.ElemType,
				Span:   e.Receiver.GetSpan(),
				Bridge: &StatementBridge{IndexVals: idxVals},
			})
			isMut := (calSym != nil && calSym.SelfIsMut) || e.Method == "push_str" || e.Method == "as_mut_ptr"
			borrowTarget := p
			var parentPlace Place
			isReborrow := false
			recvType := b.view.ExprType(e.Receiver)
			if recvType == types.Invalid {
				recvType = p.ElemType
			}
			recvInfo := b.view.GetTypes().Info(recvType)
			if recvInfo.Kind == types.KindRef {
				// 当方法调用在 &T / &mut T 引用绑定上时，隐式自动解引用形成对其所借存储的重借用
				isReborrow = true
				parentPlace = p
				borrowTarget = p.AppendProj(Projection{Kind: ProjDeref, ElemType: recvInfo.Elem}, recvInfo.Elem, e.Span)
			} else if pPlace, isRB := b.extractReborrowParent(p); isRB {
				isReborrow = true
				parentPlace = pPlace
			}
			opKind := OpBorrowShared
			bk := BorrowShared
			if isMut {
				opKind = OpBorrowMut
				bk = BorrowMut
			}
			if isReborrow {
				opKind = OpReborrow
				if isMut {
					bk = BorrowReborrowMut
				} else {
					bk = BorrowReborrowShared
				}
			}
			rv := b.nextTemp()
			borrowType := borrowTarget.ElemType
			if tctx != nil && borrowTarget.ElemType != types.Invalid {
				borrowType = tctx.Ref(isMut, borrowTarget.ElemType)
			}
			rbv := b.allocBridgeVal(borrowType, false, e.Span)
			b.emit(Statement{
				Kind:        opKind,
				Place:       borrowTarget,
				Type:        borrowType,
				LoanID:      b.nextLoan(),
				BorrowKind:  bk,
				IsReborrow:  isReborrow,
				ParentPlace: parentPlace,
				ValTemp:     rv,
				Span:        e.Span,
				Bridge:      &StatementBridge{ResultVal: rbv, IndexVals: idxVals},
			})
			recvPtr = &rv
			recvBV = rbv
		} else {
			rv, rbv := b.lowerExpr(e.Receiver)
			if rv != InvalidValue {
				recvPtr = &rv
			}
			recvBV = rbv
		}
		// .as_slice() 语义为在接收者之上构造只读动态切片视图 &[T]（零拷贝、无分配）。
		// 基底必须是定长数组的共享借用 &[T; N]，视图构造直接复用该借用，不复制任何元素。
		if e.Method == "as_slice" && calSym == nil && recvBV != InvalidBridgeVal {
			recvBorrowType := b.bridgeValType(recvBV)
			recvBorrowInfo := tctx.Info(recvBorrowType)
			if recvBorrowInfo.Kind != types.KindRef || recvBorrowInfo.IsMut ||
				tctx.Info(recvBorrowInfo.Elem).Kind != types.KindArray {
				b.emitInternalError(e.Span, "as_slice() 仅支持定长数组的共享借用基底")
				return InvalidValue, InvalidBridgeVal
			}
			viewBV := b.pushCompute(ComputeOp{
				Kind: CompSliceView,
				Src:  recvBV,
				Type: exprType,
				Span: e.Span,
			})
			if recvPtr != nil {
				return *recvPtr, viewBV
			}
			return InvalidValue, viewBV
		}
		callCat := CallNormal
		if calSym == nil {
			callCat = CallMethodBuiltin
		}
		return b.emitCallExpr(calSym, e.Method, e.Args, exprType, e.Span, recvPtr, recvBV, callCat, "")

	case *ast.UnsafeExpr:
		var joinBV BridgeValID
		if exprType != types.Invalid && exprType != tctx.Unit && tctx.Info(exprType).Kind != types.KindNever {
			joinBV = b.allocBridgeVal(exprType, true, e.Span)
		}
		if b.isRefCarryingType(exprType) {
			v := b.nextTemp()
			resBV := b.lowerBlockWithResult(e.Block, v, joinBV, exprType)
			if joinBV != InvalidBridgeVal && resBV != InvalidBridgeVal && !b.isTerminated(b.curBB) {
				alreadyAssigned := false
				stmts := b.fn.Blocks[b.curBB].Statements
				if len(stmts) > 0 {
					last := stmts[len(stmts)-1]
					if last.Kind == OpTempAssign && last.Bridge != nil && last.Bridge.ResultVal == joinBV {
						alreadyAssigned = true
					}
				}
				if !alreadyAssigned {
					b.emit(Statement{
						Kind:    OpTempAssign,
						ValTemp: v,
						Type:    exprType,
						Span:    e.Span,
						Bridge:  &StatementBridge{ResultVal: joinBV, SrcVal: resBV},
					})
				}
			}
			return v, joinBV
		}
		if joinBV != InvalidBridgeVal {
			resBV := b.lowerBlockWithResult(e.Block, InvalidValue, joinBV, exprType)
			if resBV != InvalidBridgeVal && !b.isTerminated(b.curBB) {
				b.emit(Statement{
					Kind:   OpTempAssign,
					Type:   exprType,
					Span:   e.Span,
					Bridge: &StatementBridge{ResultVal: joinBV, SrcVal: resBV},
				})
			}
			return InvalidValue, joinBV
		}
		b.lowerBlock(e.Block)
		return InvalidValue, InvalidBridgeVal

	case *ast.IfStmt:
		var joinBV BridgeValID
		if exprType != types.Invalid && exprType != tctx.Unit && tctx.Info(exprType).Kind != types.KindNever {
			joinBV = b.allocBridgeVal(exprType, true, e.Span)
		}
		if b.isRefCarryingType(exprType) {
			v := b.nextTemp()
			b.lowerIfExpr(e, v, joinBV, exprType)
			return v, joinBV
		}
		if joinBV != InvalidBridgeVal {
			b.lowerIfExpr(e, InvalidValue, joinBV, exprType)
			return InvalidValue, joinBV
		}
		b.lowerIfStmt(e)
		return InvalidValue, InvalidBridgeVal

	case *ast.WhileStmt:
		b.lowerWhileStmt(e)
		return InvalidValue, InvalidBridgeVal

	case *ast.ForStmt:
		b.lowerForStmt(e)
		return InvalidValue, InvalidBridgeVal

	case *ast.MatchExpr:
		var joinBV BridgeValID
		if exprType != types.Invalid && exprType != tctx.Unit && tctx.Info(exprType).Kind != types.KindNever {
			joinBV = b.allocBridgeVal(exprType, true, e.Span)
		}
		if b.isRefCarryingType(exprType) {
			v := b.nextTemp()
			b.lowerMatchExprVal(e, v, joinBV, exprType)
			return v, joinBV
		}
		if joinBV != InvalidBridgeVal {
			b.lowerMatchExprVal(e, InvalidValue, joinBV, exprType)
			return InvalidValue, joinBV
		}
		b.lowerMatchExpr(e)
		return InvalidValue, InvalidBridgeVal

	case *ast.ScopeExpr, *ast.SpawnExpr:
		b.emitUnsupportedError(
			expr.GetSpan(),
			"结构化并发原语 (scope/spawn) 尚未在当前所有权阶段启用",
			"结构化并发所有权校验属于后续独立里程碑。",
		)
		return InvalidValue, InvalidBridgeVal

	default:
		b.emitInternalError(expr.GetSpan(), fmt.Sprintf("Encountered unhandled expression node %T in ownership CFG", expr))
		return InvalidValue, InvalidBridgeVal
	}
}

// lowerAggregateExprsWithCleanup 处理包含前置资源成员且后续存在 '?' 早退的聚合字面量。
// 将早先完成求值的非 Copy 成员暂存至受作用域托管的合成局部槽位：一旦后续字段触发 '?' 早退，
// OpScopeExit 仅清理已完成初始化的前置成员；若全部成员顺利就绪，则统一 OpMove 移入完整聚合。
func (b *funcBuilder) lowerAggregateExprsWithCleanup(exprs []ast.Expr, buildItem func(int, ValueID) AggTemp, aggKind string, fieldNames []string, vi *symbols.VariantInfo, exprType types.TypeID, span diagnostic.Span) (ValueID, BridgeValID, bool) {
	if len(exprs) < 2 || b.view == nil || b.view.GetTypes() == nil || b.view.GetSymbols() == nil {
		return InvalidValue, InvalidBridgeVal, false
	}
	symTab := b.view.GetSymbols()

	lastTryIdx := -1
	for i, ex := range exprs {
		if containsTryExpr(ex) {
			lastTryIdx = i
		}
	}
	if lastTryIdx <= 0 {
		return InvalidValue, InvalidBridgeVal, false
	}

	hasPriorOwned := false
	for i := 0; i < lastTryIdx; i++ {
		et := b.view.ExprType(exprs[i])
		if et != types.Invalid && b.isDropWorthyType(et) {
			hasPriorOwned = true
			break
		}
	}
	if !hasPriorOwned {
		return InvalidValue, InvalidBridgeVal, false
	}

	tmpScope := b.pushScope(span)
	type heldTemp struct {
		place Place
		typ   types.TypeID
		span  diagnostic.Span
	}
	var held []heldTemp
	var aggTemps []AggTemp
	aggItems := make([]BridgeAggItem, 0, len(exprs))

	for i, ex := range exprs {
		tv, ebv := b.lowerExpr(ex)
		if tv != InvalidValue {
			aggTemps = append(aggTemps, buildItem(i, tv))
		}
		fn := ""
		if i < len(fieldNames) {
			fn = fieldNames[i]
		}
		aggItems = append(aggItems, BridgeAggItem{FieldName: fn, FieldIndex: i, Value: ebv})
		if b.isTerminated(b.curBB) {
			break
		}
		et := b.view.ExprType(ex)
		if i < lastTryIdx && et != types.Invalid && b.isDropWorthyType(et) {
			b.tempSymSeq++
			tmpSym := symTab.AllocSymbol(symbols.SymVar, fmt.Sprintf("__agg_tmp_%d", b.tempSymSeq), ex.GetSpan())
			tmpSym.Type = et
			tmpSym.IsMut = true
			b.registerLocal(tmpSym, false, -1, true, tmpScope)
			b.addLocalToTopScope(tmpSym.ID)
			tmpPlace := b.placeForSym(tmpSym, ex.GetSpan())
			b.emit(Statement{
				Kind:    OpInitAssign,
				Place:   tmpPlace,
				SrcTemp: tv,
				Type:    et,
				Span:    ex.GetSpan(),
				Bridge:  &StatementBridge{SrcVal: ebv},
			})
			held = append(held, heldTemp{place: tmpPlace, typ: et, span: ex.GetSpan()})
		}
	}

	if !b.isTerminated(b.curBB) {
		for _, h := range held {
			b.emit(Statement{
				Kind:  OpMove,
				Place: h.place,
				Type:  h.typ,
				Span:  h.span,
			})
		}
		b.popScope(tmpScope, span)
	} else {
		b.discardTopScope()
	}

	var out ValueID
	if len(aggTemps) > 0 || b.isRefCarryingType(exprType) {
		out = b.nextTemp()
		bv := b.allocBridgeVal(exprType, false, span)
		b.emit(Statement{
			Kind:     OpAggregate,
			AggTemps: aggTemps,
			ValTemp:  out,
			Type:     exprType,
			Span:     span,
			Bridge: &StatementBridge{
				ResultVal: bv,
				PreComputes: []ComputeOp{{
					Kind:        CompAggregate,
					Dest:        bv,
					AggKind:     aggKind,
					AggItems:    aggItems,
					VariantInfo: vi,
					Type:        exprType,
					Span:        span,
				}},
			},
		})
		return out, bv, true
	}
	bv := b.pushCompute(ComputeOp{
		Kind:        CompAggregate,
		AggKind:     aggKind,
		AggItems:    aggItems,
		VariantInfo: vi,
		Type:        exprType,
		Span:        span,
	})
	return InvalidValue, bv, true
}

func containsTryExpr(expr ast.Expr) bool {
	if expr == nil {
		return false
	}
	switch e := expr.(type) {
	case *ast.TryExpr:
		return true
	case *ast.UnaryExpr:
		return containsTryExpr(e.Expr)
	case *ast.BorrowExpr:
		return containsTryExpr(e.Expr)
	case *ast.CastExpr:
		return containsTryExpr(e.Expr)
	case *ast.FieldAccessExpr:
		return containsTryExpr(e.Object)
	case *ast.IndexExpr:
		return containsTryExpr(e.Object) || containsTryExpr(e.Index)
	case *ast.BinaryExpr:
		return containsTryExpr(e.Left) || containsTryExpr(e.Right)
	case *ast.RangeExpr:
		return containsTryExpr(e.Start) || containsTryExpr(e.End)
	case *ast.CallExpr:
		if containsTryExpr(e.CalleeExpr) {
			return true
		}
		for _, a := range e.Args {
			if containsTryExpr(a) {
				return true
			}
		}
	case *ast.NamespacedCallExpr:
		for _, a := range e.Args {
			if containsTryExpr(a) {
				return true
			}
		}
	case *ast.MethodCallExpr:
		if containsTryExpr(e.Receiver) {
			return true
		}
		for _, a := range e.Args {
			if containsTryExpr(a) {
				return true
			}
		}
	case *ast.ArrayLiteral:
		for _, el := range e.Elems {
			if containsTryExpr(el) {
				return true
			}
		}
	case *ast.ArrayRepeatLiteral:
		return containsTryExpr(e.Elem)
	case *ast.TupleLiteral:
		for _, el := range e.Elems {
			if containsTryExpr(el) {
				return true
			}
		}
	case *ast.StructLiteral:
		for _, f := range e.Fields {
			if containsTryExpr(f.Value) {
				return true
			}
		}
	}
	return false
}

func (b *funcBuilder) emitCallExpr(calSym *symbols.Symbol, fallbackName string, args []ast.Expr, exprType types.TypeID, span diagnostic.Span, selfTemp *ValueID, selfBV BridgeValID, callCat CallCategory, foreignNS string, genericArgs ...types.TypeID) (ValueID, BridgeValID) {
	argTemps := make([]ValueID, 0, len(args)+1)
	argPlaces := make([]Place, 0, len(args)+1)
	argVals := make([]BridgeValID, 0, len(args)+1)
	if selfTemp != nil || selfBV != InvalidBridgeVal {
		var st ValueID
		if selfTemp != nil {
			st = *selfTemp
		}
		argTemps = append(argTemps, st)
		argPlaces = append(argPlaces, Place{})
		argVals = append(argVals, selfBV)
	}
	paramBase := 0
	if selfTemp != nil || selfBV != InvalidBridgeVal {
		paramBase = 1
	}
	tctx := b.view.GetTypes()
	for i, arg := range args {
		at, abv := b.lowerExpr(arg)
		if calSym != nil && tctx != nil {
			pIdx := paramBase + i
			if pIdx < calSym.EffectiveParamCount() {
				expParamType := calSym.EffectiveParamType(pIdx, tctx)
				abv = b.maybeCoerceBridgeToSlice(abv, b.view.ExprType(arg), expParamType, arg.GetSpan())
			}
		}
		argTemps = append(argTemps, at)
		argVals = append(argVals, abv)
		if p, ok := b.extractPlace(arg); ok {
			argPlaces = append(argPlaces, p)
		} else {
			argPlaces = append(argPlaces, Place{})
		}
	}
	name := fallbackName
	if calSym != nil && calSym.Name != "" {
		name = calSym.Name
	}
	var retTemp ValueID
	if b.isRefCarryingType(exprType) {
		retTemp = b.nextTemp()
	}
	var retBV BridgeValID
	if exprType != types.Invalid {
		retBV = b.allocBridgeVal(exprType, false, span)
	}
	b.emit(Statement{
		Kind:        OpCall,
		Callee:      calSym,
		CalleeName:  name,
		GenericArgs: append([]types.TypeID(nil), genericArgs...),
		ArgTemps:    argTemps,
		ArgPlaces:   argPlaces,
		ValTemp:     retTemp,
		Type:        exprType,
		Span:        span,
		Bridge: &StatementBridge{
			ResultVal: retBV,
			ArgVals:   argVals,
			CallCat:   callCat,
			ForeignNS: foreignNS,
		},
	})
	return retTemp, retBV
}

// extractReborrowParent 判断基于 Place 的取址或方法调用是否穿过安全引用 (&T / &mut T) 形成重借用关系。
// 穿过裸指针 (*const T / *mut T) 解引用在 unsafe 中创建独立借用而非父借用衍生重借用。
func (b *funcBuilder) extractReborrowParent(place Place) (Place, bool) {
	parent, hasDeref := place.PrefixBeforeLastDeref()
	if !hasDeref || b.view == nil || b.view.GetTypes() == nil {
		return Place{}, false
	}
	pType := parent.ElemType
	if pType == types.Invalid {
		return Place{}, false
	}
	if b.view.GetTypes().Info(pType).Kind == types.KindRef {
		return parent, true
	}
	return Place{}, false
}

func (b *funcBuilder) lowerPlaceAddressSubExprsVals(expr ast.Expr) []BridgeValID {
	switch e := expr.(type) {
	case *ast.Identifier:
		return nil
	case *ast.FieldAccessExpr:
		return b.lowerPlaceAddressSubExprsVals(e.Object)
	case *ast.IndexExpr:
		vals := b.lowerPlaceAddressSubExprsVals(e.Object)
		_, idxBV := b.lowerExpr(e.Index)
		return append(vals, idxBV)
	case *ast.UnaryExpr:
		if e.Op == "*" {
			return b.lowerPlaceAddressSubExprsVals(e.Expr)
		}
		return nil
	default:
		b.emitInternalError(expr.GetSpan(), fmt.Sprintf("取址路径包含未处理节点 %T", expr))
		return nil
	}
}

// lowerPlaceValueAccess 读取位置表达式的值并返回对应的临时值与桥接值。
// expr 可为 nil（读取编译器生成的隐藏局部变量），此时使用 place 自带的跨度信息。
func (b *funcBuilder) lowerPlaceValueAccess(expr ast.Expr, place Place) (ValueID, BridgeValID) {
	idxVals := b.lowerPlacePrereqsVals(expr, place)

	span := place.Span
	exprType := types.Invalid
	if expr != nil {
		span = expr.GetSpan()
		exprType = b.view.ExprType(expr)
	}
	if exprType == types.Invalid {
		exprType = place.ElemType
	}

	var valTemp ValueID
	if b.isRefCarryingType(exprType) {
		valTemp = b.nextTemp()
	}
	valBV := b.allocBridgeVal(exprType, false, span)
	var idxBridge *StatementBridge
	if len(idxVals) > 0 {
		idxBridge = &StatementBridge{ResultVal: valBV, IndexVals: idxVals}
	} else {
		idxBridge = &StatementBridge{ResultVal: valBV}
	}

	if exprType != types.Invalid && b.view.GetTypes().IsCopy(exprType) {
		b.emit(Statement{
			Kind:    OpCopy,
			Place:   place,
			Type:    exprType,
			ValTemp: valTemp,
			Span:    span,
			Bridge:  idxBridge,
		})
		return valTemp, valBV
	}

	b.emit(Statement{
		Kind:    OpMove,
		Place:   place,
		Type:    exprType,
		ValTemp: valTemp,
		Span:    span,
		Bridge:  idxBridge,
	})
	return valTemp, valBV
}

func (b *funcBuilder) lowerPlacePrereqsVals(expr ast.Expr, place Place) []BridgeValID {
	switch e := expr.(type) {
	case *ast.IndexExpr:
		vals := b.lowerPlacePrereqsVals(e.Object, place)
		_, idxBV := b.lowerExpr(e.Index)
		return append(vals, idxBV)
	case *ast.FieldAccessExpr:
		return b.lowerPlacePrereqsVals(e.Object, place)
	case *ast.UnaryExpr:
		if e.Op == "*" {
			if ptrPlace, ok := b.extractPlace(e.Expr); ok {
				b.emit(Statement{
					Kind:  OpRead,
					Place: ptrPlace,
					Type:  ptrPlace.ElemType,
					Span:  e.Expr.GetSpan(),
				})
			} else {
				b.lowerExprValue(e.Expr)
			}
		}
	}
	return nil
}

// extractPlace 将左值/位置表达式递归解析为静态 Place。
func (b *funcBuilder) extractPlace(expr ast.Expr) (Place, bool) {
	if expr == nil {
		return Place{}, false
	}
	symTab := b.view.GetSymbols()
	tctx := b.view.GetTypes()

	switch e := expr.(type) {
	case *ast.Identifier:
		sym := symTab.NodeSymbols[e]
		if sym == nil || (sym.Kind != symbols.SymVar && sym.Kind != symbols.SymParam) {
			return Place{}, false
		}
		return b.placeForSym(sym, e.Span), true

	case *ast.FieldAccessExpr:
		basePlace, ok := b.extractPlace(e.Object)
		if !ok {
			return Place{}, false
		}
		baseType := b.view.ExprType(e.Object)
		if baseType == types.Invalid {
			baseType = basePlace.ElemType
		}
		baseInfo := tctx.Info(baseType)
		if baseInfo.Kind == types.KindRef || baseInfo.Kind == types.KindRawPtr {
			basePlace = basePlace.AppendProj(Projection{
				Kind:     ProjDeref,
				ElemType: baseInfo.Elem,
			}, baseInfo.Elem, e.Span)
		}

		var elemType types.TypeID
		if fi := b.view.FieldRef(e); fi != nil {
			elemType = fi.Type
		} else {
			elemType = b.view.ExprType(e)
		}
		if elemType == types.Invalid {
			derefBase := baseType
			if baseInfo.Kind == types.KindRef || baseInfo.Kind == types.KindRawPtr {
				derefBase = baseInfo.Elem
			}
			elemType = findStructFieldType(derefBase, e.Field, symTab, tctx)
		}
		return basePlace.AppendField(e.Field, -1, elemType, e.Span), true

	case *ast.UnaryExpr:
		if e.Op != "*" {
			return Place{}, false
		}
		ptrPlace, ok := b.extractPlace(e.Expr)
		if !ok {
			return Place{}, false
		}
		elemType := b.view.ExprType(e)
		if elemType == types.Invalid && tctx != nil {
			ptrType := b.view.ExprType(e.Expr)
			if ptrType == types.Invalid {
				ptrType = ptrPlace.ElemType
			}
			elemType = tctx.Info(ptrType).Elem
		}
		return ptrPlace.AppendProj(Projection{
			Kind:     ProjDeref,
			ElemType: elemType,
		}, elemType, e.Span), true

	case *ast.IndexExpr:
		if _, isRng := e.Index.(*ast.RangeExpr); isRng {
			return Place{}, false
		}
		arrPlace, ok := b.extractPlace(e.Object)
		if !ok {
			return Place{}, false
		}
		elemType := b.view.ExprType(e)
		if lit, isLit := e.Index.(*ast.IntegerLiteral); isLit && lit.Valid && lit.Value != nil && lit.Value.IsInt64() {
			return arrPlace.AppendProj(Projection{
				Kind:       ProjConstIdx,
				ConstIndex: lit.Value.Int64(),
				ElemType:   elemType,
			}, elemType, e.Span), true
		}
		var idxSym symbols.SymbolID
		if id, isIdent := e.Index.(*ast.Identifier); isIdent {
			if sym := symTab.NodeSymbols[id]; sym != nil {
				idxSym = sym.ID
			}
		}
		return arrPlace.AppendProj(Projection{
			Kind:     ProjIndex,
			IndexSym: idxSym,
			ElemType: elemType,
		}, elemType, e.Span), true
	}

	return Place{}, false
}

func (b *funcBuilder) finalizeEdges() {
	for _, blk := range b.fn.Blocks {
		blk.Successors = nil
		blk.Predecessors = nil
	}
	for _, blk := range b.fn.Blocks {
		seen := make(map[BlockID]bool, len(blk.Terminator.Targets))
		for _, tgt := range blk.Terminator.Targets {
			if tgt >= 0 && int(tgt) < len(b.fn.Blocks) && !seen[tgt] {
				seen[tgt] = true
				blk.Successors = append(blk.Successors, tgt)
				b.fn.Blocks[tgt].Predecessors = append(b.fn.Blocks[tgt].Predecessors, blk.ID)
			}
		}
	}
}
