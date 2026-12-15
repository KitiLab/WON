<div class="won-hero" markdown="1">

![WON Programming Language Logo](../assets/won-logo.svg)

**Python 같은 명확함. C 수준의 네이티브 속도. Zero GC. Zero GIL. Zero-IPC 내장 Python.**

</div>

WON(`v3.0.0`, Edition 2026)은 **100% 자체 호스팅(self-hosted), Go 의존성 없는 시스템 프로그래밍 언어**입니다. 검증된 Typed IR(TIR)을 거쳐 `.won` 소스를 이식성 높은 **C11**(`--backend=c11`), borrow-checker `noalias` 힌트가 포함된 직접 **LLVM IR**(`--backend=llvm`), 또는 빠른 **QBE IL**(`--backend=qbe`) 네이티브 바이너리로 컴파일합니다.

## 한 줄 설치

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
export PATH="$HOME/.won/bin:$PATH"
```

툴체인 확인:

```bash
won version
won doctor
```

## 30초 만에 살펴보는 WON (`v3.0.0`)

```python
enum Shape:
    Circle(i64)
    Rect(i64, i64)
    Empty

fn area(s: Shape) -> i64:
    return match s:
        Shape::Circle(r) => r * r * 3
        Shape::Rect(w, h) => w * h
        Shape::Empty => 0

fn main() -> i32:
    let o: Option[i64] = Option::Some(area(Shape::Rect(6, 7)))
    println(f"Hello from WON v3.0! area={o.unwrap()}")
    return 0
```

C11, LLVM IR 또는 QBE 백엔드로 빌드 및 실행:

```bash
wonc build --release -o /tmp/hello hello.won && /tmp/hello
wonc build --backend=llvm --release -o /tmp/hello_llvm hello.won
wonc build --emit-qbe -o /tmp/hello hello.won
```

## 공정 검증 벤치마크 (`v3.0.0`)

![WON v3.0 Fair Benchmarks](../assets/won-benchmarks.svg)

전체 7개 언어 비교 및 멀티코어 HPC 결과는 [실시간 벤치마크](../benchmarks-latest.md) 페이지에서 확인하세요.

## 아키텍처

![WON Self-Hosted Compiler Architecture](../assets/won-architecture.svg)

## 다음 단계

- **[언어 명세](../language-spec/README.md)** — 문법, 타입 시스템, 소유권/NLL, `match`, 제네릭, 트레이트 및 `unsafe`/FFI
- **[표준 라이브러리 (`std/`)](../stdlib.md)** — `Vec`, `HashMap`, `Arena`, `SpscI64`, AVX2/NEON SIMD `tensor`, `Mutex`/`Scope`, `Poller`, 내장 CPython, Arrow 및 DLPack v1.0
- **[스파스 레지스트리 및 에디터 LSP](../registry.md)** — `won publish`, `won add <pkg>@^1.0`, `won update`, 실시간 `won lsp` 및 VS Code 확장
- **[CLI 및 AI 에이전트 툴링](../toolchain/CLI-AND-TOOLCHAIN.md)** — `won check --format=json`, `won query`, `won fix`, `won explain` 및 [WON AI 가이드](../ai/WON-AI-GUIDE.md)
- **[컴파일러 및 부트스트랩](../compiler-architecture.md)** — 콜드 C11 시드 부트스트랩 및 Stage 2 == Stage 3 수렴 검증
- **[아키텍처 결정 기록 (ADR)](../decisions/ADR-001-c-codegen-backend.md)** — ADR-001 ~ ADR-012
