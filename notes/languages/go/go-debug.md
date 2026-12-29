---
title: Debugging
---

# Go Debug

- [go-delve/delve](https://github.com/go-delve/delve)
  - MIT, Go

```bash
go install github.com/go-delve/delve/cmd/dlv@latest

# 仓库内运行 go.mod
dlv debug --headless --listen=:2345 --api-version=2 --accept-multiclient
# 编译后远程运行
go build -gcflags "all=-N -l" github.com/app/demo
dlv --listen=:2345 --headless=true --api-version=2 --accept-multiclient exec ./demo
```

## pprof

```go
var cpuprofile = flag.String("cpuprofile", "", "write cpu profile to file")

func main() {
    flag.Parse()
    if *cpuprofile != "" {
        f, err := os.Create(*cpuprofile)
        if err != nil {
            log.Fatal(err)
        }
        pprof.StartCPUProfile(f)
        defer pprof.StopCPUProfile()
    }
}
```

```bash
go build main.go
./main -cpuprofile=out.prof
go tool pprof main out.prof
```

## Goroutine 时间线

- 参考
  - [felixge/fgtrace](https://github.com/felixge/fgtrace)
    - MIT, Go
    - 实验性 profiler，以经过时间展示每个 goroutine 的时间线，可用来观察等待时间；与聚焦 CPU 开销的采样不同。

## benchstat

```bash
go install golang.org/x/perf/cmd/benchstat@latest

# 测试然后输出统计
go test ./contextx/ -bench=BenchmarkCopy -benchmem -run=^$ -count=10 > out.txt
benchstat out.txt

# 对比
# delta 为 ~ 表示两次没有差异
benchstat old.txt new.txt
```

- https://pkg.go.dev/golang.org/x/perf/cmd/benchstat
