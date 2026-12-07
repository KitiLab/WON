// Package module 实现 WON Phase 2 多文件模块加载、循环依赖检测、pub 可见性校验与单编译单元确定性合并。
package module

import (
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"os"
	"path/filepath"
	"sort"
	"strings"

	"github.com/KitiLab/WON/compiler/poc/internal/ast"
	"github.com/KitiLab/WON/compiler/poc/internal/diagnostic"
	"github.com/KitiLab/WON/compiler/poc/internal/lexer"
	"github.com/KitiLab/WON/compiler/poc/internal/parser"
)

// LoadedProgram 保存模块解析与合并后的程序 AST 及全部参与编译的源文件哈希。
type LoadedProgram struct {
	Program     *ast.Program
	SourceFiles []string
	FileHashes  map[string]string
}

type loadedMod struct {
	absPath string
	modKey  string
	prog    *ast.Program
	fns     map[string]*ast.FunctionDecl
	aliases map[string]*loadedMod // alias -> target module
	froms   map[string]fromTarget // local ident -> imported item
}

type fromTarget struct {
	mod  *loadedMod
	item string
}

// LoadProgram 从入口 .won 文件出发加载全部可达模块，执行循环检测与 pub 可见性验证并合并为单个 *ast.Program。
func LoadProgram(entryPath string, report *diagnostic.Report) (*LoadedProgram, error) {
	absEntry, err := filepath.Abs(entryPath)
	if err != nil {
		return nil, fmt.Errorf("解析入口路径失败 %q: %w", entryPath, err)
	}

	ldr := &loader{
		report:     report,
		visiting:   make(map[string]bool),
		modsByPath: make(map[string]*loadedMod),
		fileHashes: make(map[string]string),
	}
	entryMod, err := ldr.loadFile(entryPath, absEntry, "")
	if err != nil {
		return nil, err
	}

	sort.Strings(ldr.sourceFiles)
	if len(ldr.order) == 1 && len(entryMod.prog.ModuleImports) == 0 {
		return &LoadedProgram{
			Program:     entryMod.prog,
			SourceFiles: ldr.sourceFiles,
			FileHashes:  ldr.fileHashes,
		}, nil
	}

	// 按拓扑顺序解析导入别名与可见性并合并 AST
	merged := &ast.Program{
		Span: entryMod.prog.Span,
	}
	importSeen := make(map[string]bool)

	for _, m := range ldr.order {
		isEntry := m.absPath == absEntry
		ldr.bindImports(m)
		if report.HasErrors() {
			continue
		}
		for _, imp := range m.prog.Imports {
			if !importSeen[imp.HeaderPath] {
				importSeen[imp.HeaderPath] = true
				merged.Imports = append(merged.Imports, imp)
				merged.Decls = append(merged.Decls, imp)
			}
		}
		for _, fn := range m.prog.Functions {
			ldr.rewriteFuncCalls(m, fn, isEntry)
			if !isEntry {
				fn.Name = mangleModFn(m.modKey, fn.Name)
			}
			merged.Functions = append(merged.Functions, fn)
		}
		for _, decl := range m.prog.Decls {
			switch d := decl.(type) {
			case *ast.ImportDecl, *ast.ModuleImportDecl:
				continue
			case *ast.StructDecl:
				for _, f := range d.Fields {
					ldr.rewriteTypeNode(m, f.Type)
				}
				merged.Decls = append(merged.Decls, d)
			default:
				merged.Decls = append(merged.Decls, decl)
			}
		}
	}

	return &LoadedProgram{
		Program:     merged,
		SourceFiles: ldr.sourceFiles,
		FileHashes:  ldr.fileHashes,
	}, nil
}

type loader struct {
	report      *diagnostic.Report
	visiting    map[string]bool
	modsByPath  map[string]*loadedMod
	order       []*loadedMod
	sourceFiles []string
	fileHashes  map[string]string
}

func (l *loader) loadFile(displayPath, absPath, modKey string) (*loadedMod, error) {
	if existing, ok := l.modsByPath[absPath]; ok {
		return existing, nil
	}
	content, err := os.ReadFile(absPath)
	if err != nil {
		return nil, fmt.Errorf("无法读取文件 %s: %w", displayPath, err)
	}
	sum := sha256.Sum256(content)
	l.fileHashes[absPath] = hex.EncodeToString(sum[:])
	l.sourceFiles = append(l.sourceFiles, absPath)

	lex := lexer.New(displayPath, string(content), l.report)
	prog := parser.New(lex, l.report, displayPath).ParseProgram()

	m := &loadedMod{
		absPath: absPath,
		modKey:  modKey,
		prog:    prog,
		fns:     make(map[string]*ast.FunctionDecl, len(prog.Functions)),
		aliases: make(map[string]*loadedMod),
		froms:   make(map[string]fromTarget),
	}
	for _, fn := range prog.Functions {
		m.fns[fn.Name] = fn
	}

	l.visiting[absPath] = true
	baseDir := filepath.Dir(absPath)
	for _, imp := range prog.ModuleImports {
		targetAbs, ok := resolveModuleFile(baseDir, imp.Path)
		if !ok {
			pathStr := strings.Join(imp.Path, "::")
			l.report.AddDiagnostic(diagnostic.Diagnostic{
				Code:     "WON-NAM-004",
				Severity: "error",
				Message:  fmt.Sprintf("无法解析模块导入 %q：未找到对应 .won 或 mod.won 文件", pathStr),
				File:     imp.Span.File,
				Span:     imp.Span,
			})
			continue
		}
		if l.visiting[targetAbs] {
			l.report.AddDiagnostic(diagnostic.Diagnostic{
				Code:     "WON-MOD-001",
				Severity: "error",
				Message:  fmt.Sprintf("检测到循环模块导入: %s", strings.Join(imp.Path, "::")),
				File:     imp.Span.File,
				Span:     imp.Span,
			})
			continue
		}
		depKey := strings.Join(imp.Path, "_")
		if _, err := l.loadFile(targetAbs, targetAbs, depKey); err != nil {
			return nil, err
		}
	}
	delete(l.visiting, absPath)

	l.modsByPath[absPath] = m
	l.order = append(l.order, m)
	return m, nil
}

func resolveModuleFile(baseDir string, segs []string) (string, bool) {
	if len(segs) == 0 {
		return "", false
	}
	rel := filepath.Join(segs...)
	candidates := []string{
		filepath.Join(baseDir, rel+".won"),
		filepath.Join(baseDir, rel, "mod.won"),
	}
	if segs[0] == "std" || segs[0] == "compiler" {
		if stdRoot := findStdParentDir(); stdRoot != "" {
			candidates = append(candidates,
				filepath.Join(stdRoot, rel+".won"),
				filepath.Join(stdRoot, rel, "mod.won"),
			)
		}
	}
	for _, cand := range candidates {
		if info, err := os.Stat(cand); err == nil && !info.IsDir() {
			abs, err := filepath.Abs(cand)
			if err == nil {
				return abs, true
			}
			return cand, true
		}
	}
	return "", false
}

func findStdParentDir() string {
	if env := strings.TrimSpace(os.Getenv("WON_STD_ROOT")); env != "" {
		return env
	}
	for _, p := range []string{".", "..", "../..", "../../.."} {
		if info, err := os.Stat(filepath.Join(p, "std")); err == nil && info.IsDir() {
			if abs, err := filepath.Abs(p); err == nil {
				return abs
			}
			return p
		}
	}
	return ""
}

func (l *loader) bindImports(m *loadedMod) {
	baseDir := filepath.Dir(m.absPath)
	for _, imp := range m.prog.ModuleImports {
		targetAbs, ok := resolveModuleFile(baseDir, imp.Path)
		if !ok {
			continue
		}
		dep := l.modsByPath[targetAbs]
		if dep == nil {
			continue
		}
		if !imp.IsFrom {
			alias := imp.Alias
			if alias == "" && len(imp.Path) > 0 {
				alias = imp.Path[len(imp.Path)-1]
			}
			m.aliases[alias] = dep
			continue
		}
		if imp.Wildcard {
			for name, fn := range dep.fns {
				if fn.IsPub {
					m.froms[name] = fromTarget{mod: dep, item: name}
				}
			}
			continue
		}
		for _, item := range imp.Items {
			fn, exists := dep.fns[item]
			if !exists {
				l.report.AddDiagnostic(diagnostic.Diagnostic{
					Code:     "WON-NAM-004",
					Severity: "error",
					Message:  fmt.Sprintf("模块 '%s' 中不存在导出项 '%s'", strings.Join(imp.Path, "::"), item),
					File:     imp.Span.File,
					Span:     imp.Span,
				})
				continue
			}
			if !fn.IsPub {
				l.report.AddDiagnostic(diagnostic.Diagnostic{
					Code:     "WON-VIS-001",
					Severity: "error",
					Message:  fmt.Sprintf("模块 '%s' 中的 '%s' 为私有项，必须使用 pub 导出后方可跨模块导入", strings.Join(imp.Path, "::"), item),
					File:     imp.Span.File,
					Span:     imp.Span,
				})
				continue
			}
			m.froms[item] = fromTarget{mod: dep, item: item}
		}
	}
}

func (l *loader) rewriteFuncCalls(m *loadedMod, fn *ast.FunctionDecl, isEntry bool) {
	if fn == nil {
		return
	}
	for _, p := range fn.Params {
		l.rewriteTypeNode(m, p.TypeAST)
	}
	l.rewriteTypeNode(m, fn.ReturnTypeAST)
	if fn.Body == nil {
		return
	}
	l.rewriteBlock(m, fn.Body, isEntry)
}

func (l *loader) rewriteTypeNode(m *loadedMod, tn ast.TypeNode) {
	if tn == nil {
		return
	}
	switch t := tn.(type) {
	case *ast.NamedType:
		if len(t.Path) >= 2 {
			if _, isAlias := m.aliases[t.Path[0]]; isAlias {
				t.Path = t.Path[1:]
			}
		}
		for _, ga := range t.GenericArgs {
			l.rewriteTypeNode(m, ga)
		}
	case *ast.RefType:
		l.rewriteTypeNode(m, t.Elem)
	case *ast.RawPtrType:
		l.rewriteTypeNode(m, t.Elem)
	case *ast.SliceType:
		l.rewriteTypeNode(m, t.Elem)
	case *ast.ArrayType:
		l.rewriteTypeNode(m, t.Elem)
	}
}

func (l *loader) rewritePattern(m *loadedMod, pat ast.Pattern) {
	if pat == nil {
		return
	}
	switch p := pat.(type) {
	case *ast.EnumPattern:
		if len(p.Path) >= 3 {
			if _, isAlias := m.aliases[p.Path[0]]; isAlias {
				p.Path = p.Path[1:]
			}
		}
		for _, sub := range p.Args {
			l.rewritePattern(m, sub)
		}
	}
}

func (l *loader) rewriteBlock(m *loadedMod, b *ast.BlockStmt, isEntry bool) {
	if b == nil {
		return
	}
	for _, s := range b.Statements {
		l.rewriteStmt(m, s, isEntry)
	}
}

func (l *loader) rewriteStmt(m *loadedMod, stmt ast.Stmt, isEntry bool) {
	if stmt == nil {
		return
	}
	switch s := stmt.(type) {
	case *ast.LetStmt:
		l.rewriteTypeNode(m, s.TypeAST)
		s.Init = l.rewriteExpr(m, s.Init, isEntry)
	case *ast.AssignStmt:
		s.Value = l.rewriteExpr(m, s.Value, isEntry)
	case *ast.IfStmt:
		s.Cond = l.rewriteExpr(m, s.Cond, isEntry)
		l.rewriteBlock(m, s.Then, isEntry)
		if s.Else != nil {
			l.rewriteStmt(m, s.Else, isEntry)
		}
	case *ast.WhileStmt:
		s.Cond = l.rewriteExpr(m, s.Cond, isEntry)
		l.rewriteBlock(m, s.Body, isEntry)
	case *ast.ForStmt:
		s.Iter = l.rewriteExpr(m, s.Iter, isEntry)
		l.rewriteBlock(m, s.Body, isEntry)
	case *ast.ReturnStmt:
		s.Value = l.rewriteExpr(m, s.Value, isEntry)
	case *ast.ExprStmt:
		s.Expr = l.rewriteExpr(m, s.Expr, isEntry)
	case *ast.BlockStmt:
		l.rewriteBlock(m, s, isEntry)
	}
}

func (l *loader) rewriteExpr(m *loadedMod, expr ast.Expr, isEntry bool) ast.Expr {
	if expr == nil {
		return nil
	}
	switch e := expr.(type) {
	case *ast.NamespacedCallExpr:
		for i, a := range e.Args {
			e.Args[i] = l.rewriteExpr(m, a, isEntry)
		}
		if dep, ok := m.aliases[e.Namespace]; ok {
			targetFn, exists := dep.fns[e.Function]
			if !exists {
				l.report.AddDiagnostic(diagnostic.Diagnostic{
					Code:     "WON-NAM-004",
					Severity: "error",
					Message:  fmt.Sprintf("模块 '%s' 中未找到函数 '%s'", e.Namespace, e.Function),
					File:     e.Span.File,
					Span:     e.Span,
				})
				return e
			}
			if !targetFn.IsPub {
				l.report.AddDiagnostic(diagnostic.Diagnostic{
					Code:     "WON-VIS-001",
					Severity: "error",
					Message:  fmt.Sprintf("函数 '%s::%s' 为私有函数，必须使用 pub fn 导出", e.Namespace, e.Function),
					File:     e.Span.File,
					Span:     e.Span,
				})
				return e
			}
			return &ast.CallExpr{
				Callee: mangleModFn(dep.modKey, e.Function),
				Args:   e.Args,
				Span:   e.Span,
			}
		}
	case *ast.CallExpr:
		for i, a := range e.Args {
			e.Args[i] = l.rewriteExpr(m, a, isEntry)
		}
		if ft, ok := m.froms[e.Callee]; ok {
			e.Callee = mangleModFn(ft.mod.modKey, ft.item)
		} else if !isEntry {
			if _, local := m.fns[e.Callee]; local {
				e.Callee = mangleModFn(m.modKey, e.Callee)
			}
		}
	case *ast.MethodCallExpr:
		e.Receiver = l.rewriteExpr(m, e.Receiver, isEntry)
		for i, a := range e.Args {
			e.Args[i] = l.rewriteExpr(m, a, isEntry)
		}
	case *ast.BinaryExpr:
		e.Left = l.rewriteExpr(m, e.Left, isEntry)
		e.Right = l.rewriteExpr(m, e.Right, isEntry)
	case *ast.UnaryExpr:
		e.Expr = l.rewriteExpr(m, e.Expr, isEntry)
	case *ast.BorrowExpr:
		e.Expr = l.rewriteExpr(m, e.Expr, isEntry)
	case *ast.CastExpr:
		l.rewriteTypeNode(m, e.TargetType)
		e.Expr = l.rewriteExpr(m, e.Expr, isEntry)
	case *ast.PathExpr:
		if len(e.Segments) >= 3 {
			if _, isAlias := m.aliases[e.Segments[0]]; isAlias {
				e.Segments = e.Segments[1:]
			}
		}
	case *ast.IndexExpr:
		e.Object = l.rewriteExpr(m, e.Object, isEntry)
		e.Index = l.rewriteExpr(m, e.Index, isEntry)
	case *ast.UnsafeExpr:
		l.rewriteBlock(m, e.Block, isEntry)
	case *ast.StructLiteral:
		if len(e.TypePath) >= 2 {
			if _, isAlias := m.aliases[e.TypePath[0]]; isAlias {
				e.TypePath = e.TypePath[1:]
			}
		}
		for i := range e.Fields {
			e.Fields[i].Value = l.rewriteExpr(m, e.Fields[i].Value, isEntry)
		}
	case *ast.FieldAccessExpr:
		e.Object = l.rewriteExpr(m, e.Object, isEntry)
	case *ast.TryExpr:
		e.Expr = l.rewriteExpr(m, e.Expr, isEntry)
	case *ast.TupleLiteral:
		for i, el := range e.Elems {
			e.Elems[i] = l.rewriteExpr(m, el, isEntry)
		}
	case *ast.ArrayLiteral:
		for i, el := range e.Elems {
			e.Elems[i] = l.rewriteExpr(m, el, isEntry)
		}
	case *ast.MatchExpr:
		e.Subject = l.rewriteExpr(m, e.Subject, isEntry)
		for _, arm := range e.Arms {
			l.rewritePattern(m, arm.Pattern)
			if arm.Guard != nil {
				arm.Guard = l.rewriteExpr(m, arm.Guard, isEntry)
			}
			l.rewriteBlock(m, arm.Body, isEntry)
		}
	}
	return expr
}

func mangleModFn(modKey, fnName string) string {
	safeKey := strings.NewReplacer("-", "_", ".", "_", "/", "_", ":", "_").Replace(modKey)
	return "__won_mod_" + safeKey + "__" + fnName
}
