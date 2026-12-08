# Flag05 — WebAssembly WASI Walkthrough

## 1. Objective

This WebAssembly Text (WAT) module attempts to read up to 100 bytes from `home/flag05/.flag` and write the bytes to `tmp/flag05_result` using WASI (WebAssembly System Interface).

The paths are relative to the directory represented by file descriptor 3. If that descriptor represents the host root directory, they correspond to `/home/flag05/.flag` and `/tmp/flag05_result`.

The module does not bypass host permissions or WASI sandbox restrictions. It requires the runtime to grant the necessary directory access and file rights.

## 2. WASI imports

The module imports three functions from `wasi_snapshot_preview1`:

```wat
(import "wasi_snapshot_preview1" "path_open"
    (func $open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
(import "wasi_snapshot_preview1" "fd_read"
    (func $read (param i32 i32 i32 i32) (result i32)))
(import "wasi_snapshot_preview1" "fd_write"
    (func $write (param i32 i32 i32 i32) (result i32)))
```

| Function | Purpose |
| --- | --- |
| `path_open` | Opens or creates a file relative to a directory descriptor. |
| `fd_read` | Reads bytes from an open file into linear memory. |
| `fd_write` | Writes bytes from linear memory to an open file. |

All three return a WASI error number (`errno`): zero means success; nonzero means failure. File descriptors and byte counts are returned through pointers into linear memory.

## 3. Linear memory and paths

```wat
(memory (export "memory") 1)
(data (i32.const 100) "home/flag05/.flag")
(data (i32.const 300) "tmp/flag05_result")
```

The module allocates one WebAssembly memory page (65,536 bytes) and exports it so the WASI runtime can access it.

Both paths are 17 ASCII bytes long. WASI receives a pointer and an explicit length, so null terminators are unnecessary.

### Memory layout

| Address (decimal) | Size (bytes) | Purpose |
| --- | ---: | --- |
| 100–116 | 17 | Input path |
| 120–123 | 4 | Input file descriptor |
| 128–131 | 4 | Read iovec: buffer pointer |
| 132–135 | 4 | Read iovec: buffer capacity |
| 140–143 | 4 | Number of bytes read |
| 144–147 | 4 | Write iovec: buffer pointer |
| 148–151 | 4 | Write iovec: byte count |
| 152–155 | 4 | Number of bytes written |
| 160–163 | 4 | Output file descriptor |
| 200–299 | 100 | File content buffer |
| 300–316 | 17 | Output path |

An `i32.store` writes a four-byte integer into memory in little-endian order; `i32.load` retrieves it.

## 4. Opening the input file

Execution starts in the exported `_start` function.

```wat
(if (call $open
        (i32.const 3) (i32.const 0) (i32.const 100) (i32.const 17) (i32.const 0)
        (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 120)
    )
    then (return)
)
```

The arguments to `path_open` are:

| Parameter | Value | Meaning |
| --- | ---: | --- |
| `dirfd` | 3 | Directory descriptor used to resolve the path |
| `dirflags` | 0 | No lookup flags |
| `path` | 100 | Address of the input path |
| `path_len` | 17 | Path length |
| `oflags` | 0 | No special open flags |
| `fs_rights_base` | 2 | `RIGHT_FD_READ` (`1 << 1`) |
| `fs_rights_inheriting` | 0 | No inheriting rights requested |
| `fdflags` | 0 | No descriptor flags |
| `opened_fd` | 120 | Address where the resulting descriptor is stored |

The `if` tests the returned error number. If it is nonzero, `_start` returns immediately. Otherwise execution continues with the descriptor stored at address 120.

Descriptor 3 is commonly the first preopened directory, but its existence and mapping depend on runtime configuration.

## 5. Preparing the read buffer

```wat
(i32.store (i32.const 128) (i32.const 200))
(i32.store (i32.const 132) (i32.const 100))
```

WASI uses an I/O vector (`iovec`) to describe a memory buffer. In this 32-bit module it consists of two four-byte fields:

```c
struct iovec {
    uint32_t buf;
    uint32_t buf_len;
};
```

The read iovec starts at address 128, points to address 200, and has a capacity of 100 bytes.

## 6. Reading the input file

```wat
(drop (call $read
        (i32.load (i32.const 120))
        (i32.const 128) (i32.const 1) (i32.const 140)
      )
)
```

| Parameter | Value | Meaning |
| --- | --- | --- |
| `fd` | `memory[120]` | Previously opened input descriptor |
| `iovs` | 128 | Address of the read iovec |
| `iovs_len` | 1 | Number of I/O vectors, not bytes |
| `nread` | 140 | Address where the actual byte count is stored |

On success, the file bytes are placed in the buffer at address 200. The actual number of bytes read is stored at address 140.

`drop` discards the returned error number, not the file content. A single read can return fewer than 100 bytes, even before end-of-file.

## 7. Preparing the write buffer

```wat
(i32.store (i32.const 144) (i32.const 200))
(i32.store (i32.const 148) (i32.load (i32.const 140)))
```

The write iovec points to the same buffer at address 200. Its length is the actual number of bytes read, rather than the full buffer capacity.

For example, if the read returns 42 bytes, the write iovec describes exactly 42 bytes. This avoids writing unused buffer space.

## 8. Opening the output file

```wat
(drop (call $open
        (i32.const 3) (i32.const 0)
        (i32.const 300) (i32.const 17)
        (i32.const 9) (i64.const 64) (i64.const 0)
        (i32.const 0) (i32.const 160)
      )
)
```

The output path is stored at address 300. The resulting descriptor is stored at address 160 on success.

The important differences from the first `path_open` call are the open flags and requested rights:

| Constant | WASI meaning |
| --- | --- |
| `1` | `OFLAGS_CREAT`: create the file if absent |
| `8` | `OFLAGS_TRUNC`: truncate an existing file |
| `9` | `OFLAGS_CREAT \| OFLAGS_TRUNC` (`1 \| 8`) |
| `64` | `RIGHT_FD_WRITE` (`1 << 6`) |

Consequently, a successful open creates the output file or clears its existing contents. The parent directory must already exist and the runtime must permit creation or truncation as applicable.

Unlike the first open call, this call discards the error number.

## 9. Writing the result

```wat
(drop (call $write
        (i32.load (i32.const 160))
        (i32.const 144) (i32.const 1) (i32.const 152)
      )
)
```

| Parameter | Value | Meaning |
| --- | --- | --- |
| `fd` | `memory[160]` | Output descriptor |
| `iovs` | 144 | Address of the write iovec |
| `iovs_len` | 1 | Number of I/O vectors |
| `nwritten` | 152 | Address where the number of bytes written is stored |

The runtime attempts to write the bytes from the shared buffer to the output file. The module ignores the returned error number and does not check the actual number of bytes written.

## 10. Execution flow

```text
Open input file
    |
    +-- Error --> Return
    |
    v
Prepare read iovec
    |
Read up to 100 bytes into memory[200..299]
    |
Prepare write iovec using actual bytes read
    |
Open/create/truncate output file
    |
Write buffered bytes
    |
End
```

## Conclusion

The module demonstrates how WASI file operations exchange data with WebAssembly linear memory using pointers, file descriptors, rights bitmasks, and I/O vectors. Its intended result is to transfer up to 100 bytes from the input file into the output file, subject to runtime permissions and successful I/O.

## References

### WebAssembly (WASM)

- [WebAssembly Official Documentation](https://webassembly.org/)
  — Introduction to WebAssembly and its architecture.

- [WebAssembly Core Specification](https://webassembly.github.io/spec/core/)
  — Official specification covering instructions, linear memory, data types, and control flow.

- [MDN — Understanding WebAssembly Text Format](https://developer.mozilla.org/en-US/docs/WebAssembly/Guides/Understanding_the_text_format)
  — Explanation of WAT syntax, modules, functions, imports, and memory.

### WebAssembly System Interface (WASI)

- [WASI Official Repository](https://github.com/WebAssembly/WASI)
  — Introduction to the WebAssembly System Interface.

- [WASI Snapshot Preview 1 API Documentation](https://github.com/WebAssembly/WASI/blob/main/legacy/preview1/docs.md)
  — Documentation of WASI system calls, including `path_open`, `fd_read`, and `fd_write`, as well as rights, flags, and I/O vectors.

### Tools

- [WebAssembly Binary Toolkit (WABT)](https://github.com/WebAssembly/wabt)
  — Tools for working with WebAssembly, including `wat2wasm` and `wasm2wat`.

- [Wasmtime Documentation](https://docs.wasmtime.dev/)
  — Documentation for running WebAssembly modules and configuring WASI environments.