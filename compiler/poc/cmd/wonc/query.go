package main

import (
	"encoding/json"
	"flag"
	"fmt"
	"os"
	"sort"

	"github.com/KitiLab/WON/compiler/poc/internal/checker"
	"github.com/KitiLab/WON/compiler/poc/internal/diagnostic"
	"github.com/KitiLab/WON/compiler/poc/internal/module"
)

type querySymbol struct {
	Name   string `json:"name"`
	Kind   string `json:"kind"`
	Type   string `json:"type"`
	IsPub  bool   `json:"is_pub"`
	File   string `json:"file,omitempty"`
	Line   int    `json:"line,omitempty"`
	Column int    `json:"column,omitempty"`
}

type queryResponse struct {
	SchemaVersion    string                  `json:"schema_version"`
	EntryFile        string                  `json:"entry_file"`
	SourceFiles      []string                `json:"source_files"`
	OwnershipChecked bool                    `json:"ownership_checked"`
	DropElaborated   bool                    `json:"drop_elaborated"`
	CodegenSupported bool                    `json:"codegen_supported"`
	Symbols          []querySymbol           `json:"symbols"`
	Diagnostics      []diagnostic.Diagnostic `json:"diagnostics"`
}

func runQuery(args []string) {
	fs := flag.NewFlagSet("query", flag.ExitOnError)
	_ = fs.String("format", "json", "输出格式: json")
	_ = fs.Parse(args)

	files := fs.Args()
	if len(files) == 0 {
		fmt.Fprintln(os.Stderr, "错误: 请指定输入的 .won 源码文件")
		os.Exit(1)
	}

	srcFile := files[0]
	report := diagnostic.NewReport()
	loaded, err := module.LoadProgram(srcFile, report)
	if err != nil {
		fmt.Fprintf(os.Stderr, "%v\n", err)
		os.Exit(1)
	}

	resp := queryResponse{
		SchemaVersion: "1.0",
		EntryFile:     srcFile,
		SourceFiles:   loaded.SourceFiles,
	}

	if !report.HasErrors() {
		bindings, bindErr := resolveBindings(loaded.Program)
		if bindErr != nil {
			report.AddDiagnostic(diagnostic.Diagnostic{
				Code:     "WON-FFI-001",
				Severity: "error",
				Message:  bindErr.Error(),
				File:     srcFile,
				Span:     loaded.Program.GetSpan(),
			})
		}
		tp := checker.New(report, bindings).CheckProgram(loaded.Program)
		if tp != nil {
			resp.OwnershipChecked = tp.OwnershipChecked
			resp.DropElaborated = tp.DropElaborated
			resp.CodegenSupported = tp.CodegenSupported
			if tp.Symbols != nil && tp.Symbols.GlobalScope != nil {
				for _, sym := range tp.Symbols.GlobalScope.Symbols {
					if sym == nil {
						continue
					}
					typeStr := ""
					if tp.Types != nil {
						typeStr = tp.Types.Format(sym.Type)
					}
					resp.Symbols = append(resp.Symbols, querySymbol{
						Name:   sym.Name,
						Kind:   fmt.Sprintf("%v", sym.Kind),
						Type:   typeStr,
						IsPub:  sym.IsPub,
						File:   sym.Span.File,
						Line:   sym.Span.Start.Line,
						Column: sym.Span.Start.Column,
					})
				}
				sort.Slice(resp.Symbols, func(i, j int) bool {
					if resp.Symbols[i].Name != resp.Symbols[j].Name {
						return resp.Symbols[i].Name < resp.Symbols[j].Name
					}
					return resp.Symbols[i].Line < resp.Symbols[j].Line
				})
			}
		}
	}

	resp.Diagnostics = report.Diagnostics
	if resp.Diagnostics == nil {
		resp.Diagnostics = []diagnostic.Diagnostic{}
	}
	if resp.Symbols == nil {
		resp.Symbols = []querySymbol{}
	}

	outBytes, _ := json.MarshalIndent(resp, "", "  ")
	fmt.Println(string(outBytes))
	if report.HasErrors() {
		os.Exit(1)
	}
}
