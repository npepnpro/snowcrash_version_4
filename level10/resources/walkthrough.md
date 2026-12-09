# Snowcrash — Level10

## Step 1: Search for regular files belonging to the `flag10` user

```bash
find / -user flag10 -type f 2>/dev/null
```

The search reveals:

```text
/opt/snowcrash/level10/enzo.wasm
/opt/snowcrash/level10/enzo_runner
/opt/snowcrash/level10/pipeline.sh
/opt/snowcrash/level10/validate.js
```

## Step 2: Check the current user's identity and group memberships

```bash
id
```

The output shows that `level10` belongs to the `level10` and `levelgroup` groups.

## Step 3: Inspect `/opt/snowcrash/level10/` permissions

```bash
ls -l /opt/snowcrash/level10/
```

| File | Permissions | Owner | Group |
| --- | --- | --- | --- |
| `enzo_runner` | `-r-sr-x---` | `flag10` | `level10` |
| `enzo_wasm` | `-rw-rw----` | `flag10` | `level10` |
| `pipeline.sh` | `-rwxr-x---` | `flag10` | `level10` |
| `validate.js` | `-rw-r-----` | `flag10` | `level10` |

### Findings

`enzo_runner`
The lowercase s in the owner's execute position indicates that both the SUID bit and the execute permission are enabled.
When a user executes this binary, the process runs with the effective user ID (EUID) of the file's owner rather than that of the user who launched it, assuming the operating system honors SUID.

The `enzo_wasm` file is writable by the `level10` user.

## Step 4: Inspect `/opt/snowcrash/level10/pipeline.sh`

```bash
cat /opt/snowcrash/level10/pipeline.sh
```

### Output

```text
wasmtime /opt/snowcrash/level10/enzo_wasm | /opt/snowcrash/level10/validate.js
```

## Step 5: Execute `/opt/snowcrash/level10/enzo_wasm` and inspect the output

```bash
wasmtime /opt/snowcrash/level10/enzo_wasm
```

### Output

```text
v1:00517fb5ce:fc1188f7
```

### Findings

The `/opt/snowcrash/level10/enzo_wasm` binary writes a
string "v1:00517fb5ce:fc1188f7" to standard output (stdout), which is then piped
to the `/opt/snowcrash/level10/validate.js`.

## Step 6: Inspect `/opt/snowcrash/level10/validate.js`

```bash
less -N /opt/snowcrash/level10/validate.js
```

### Findings

The inspected script validates a token read from standard input (stdin), as shown in lines 76–77.

The `validate()` function (lines 62–74) implements a validation pipeline consisting of several consecutive stages.

#### 1. Token normalization (lines 14–19, 40, 63)

The `_normalize()` function applies a sequence of transformations to the input token:

- Removes leading and trailing whitespace using `trim()`.
- Applies Unicode NFC normalization.
- Applies additional character replacement.
- Removes control characters in the range `0x00–0x1F`.

#### 2. Token splitting (lines 41, 64)

The `_split()` function checks whether the token contains a colon (`:`) and splits it into separate fields using `:` as a delimiter.

If the delimiter is missing, the function returns a `malformed` error.

#### 3. Field count validation (lines 43, 65)

The `_validateL()` function verifies that the token consists of exactly three fields.

Otherwise, the function returns an `invalid field count` error.

The expected token structure is:

`version:identifier:signature`

#### 4. Version validation (lines 42, 66)

The `_validateV()` function verifies that the first field (`xs[0]`) is equal to `v1`.

Any other version results in an `unsupported version` error.

#### 5. Reserved identifier validation (lines 20, 44–45, 67)

The `_checkReserved()` function checks whether the second field (`xs[1]`) matches one of the following reserved identifiers:

- `__proto__`
- `constructor`
- `prototype`

If a match is found, the function returns a `reserved identifier` error.

#### 6. Signature verification (lines 26–27, 47–50, 68)

The `_verify()` function calculates a 32-bit hash of the second field using an FNV-1a-style hashing algorithm.

The calculated hash is converted into an eight-character hexadecimal string and compared with the third field (`xs[2]`).

If the values do not match, the function returns a `signature mismatch` error.

#### 7. Action dispatching (lines 52–60, 69–73)

Once the token passes the preceding validation stages, the script calculates a dispatch key and attempts to locate a corresponding handler in the `_dispatch` object.

If a matching handler exists, it is invoked with the second field of the token as an argument.

Otherwise, the function returns a `no handler` error.

#### 8. Error handling (lines 78–81)

If the validation process fails at any stage, the script writes an error message to standard error (stderr) and terminates with exit code `1`.

#### 9. Potential vulnerability

Potential OS command injection: The handlers defined in lines 57–59 construct command strings through concatenation and pass them to std.popen(). This is a potential vulnerability because the identifier originates from user-controlled input.

## Step 7: Write a C program to generate an identifier with a hash starting with `fc`

The purpose of this program is to generate an identifier whose FNV-1a hash begins with the hexadecimal prefix `fc`. This identifier and its corresponding hash are intended to form part of a valid token that triggers the `logger` handler.
We will inject the `cat /home/flag10/.flag >&2` command into the identifier, expecting it to be executed with the privileges of the `flag10` user.

```bash
nano /tmp/hash_token.c
gcc /tmp/hash_token.c
./a.out
```

## Step 8: Write a WAT module `/tmp/enzo.wat` which purpose is to store a predefined token in linear memory and write it to standard output

```bash
nano /tmp/enzo.wat
wat2wasm /tmp/enzo.wat -o /tmp/enzo.wasm
```

## Step 9: Replace `/opt/snowcrash/level10/enzo.wasm with` with `/tmp/enzo.wasm` and execute `/opt/snowcrash/level10/enzo_runner` to retrieve the flag

```bash
cp /tmp/enzo.wasm /opt/snowcrash/level10/enzo.wasm
/opt/snowcrash/level10/enzo_runner
```

## Conclusion

By exploiting an OS command injection vulnerability in the
token validation script, we were able to execute an arbitrary
shell command with the privileges of the `flag10` user.

The exploitation was made possible by several security weaknesses:

- Improper validation of user-controlled input.
- The use of a non-cryptographic FNV-1a hash for token
  signature verification.
- Unsafe construction of shell commands through string
  concatenation.
- Insufficient file permission restrictions on the WebAssembly
  module.

By exploiting these weaknesses, we successfully retrieved
the flag.

## References

### Vulnerabilities

- [CWE-78: OS Command Injection](https://cwe.mitre.org/data/definitions/78.html)
- [CWE-20: Improper Input Validation](https://cwe.mitre.org/data/definitions/20.html)
- [CWE-345: Insufficient Verification of Data Authenticity](https://cwe.mitre.org/data/definitions/345.html)
- [CWE-732: Incorrect Permission Assignment for Critical Resource](https://cwe.mitre.org/data/definitions/732.html)
- [OWASP — Command Injection](https://owasp.org/www-community/attacks/Command_Injection)

### JavaScript and QuickJS

- [QuickJS Documentation](https://bellard.org/quickjs/quickjs.html)
- [MDN — Math.imul()](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Math/imul)
- [MDN — Array.prototype.reduce()](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Array/reduce)
- [MDN — String.prototype.normalize()](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/String/normalize)

### Hashing and C programming

- [Fowler–Noll–Vo Hash Function](https://en.wikipedia.org/wiki/Fowler–Noll–Vo_hash_function)
- [Brute-force Search](https://en.wikipedia.org/wiki/Brute-force_search)
- [Linux printf(3) — printf and sprintf](https://man7.org/linux/man-pages/man3/printf.3.html)
- [Linux strncmp(3)](https://man7.org/linux/man-pages/man3/strncmp.3.html)
- [C Integer Types and Format Macros](https://en.cppreference.com/w/c/types/integer.html)

### WebAssembly and WASI

- [WebAssembly Text Format](https://developer.mozilla.org/en-US/docs/WebAssembly/Guides/Understanding_the_text_format)
- [WebAssembly Core Specification](https://webassembly.github.io/spec/core/)
- [WebAssembly Binary Toolkit (WABT)](https://github.com/WebAssembly/wabt)
- [WASI — WebAssembly System Interface](https://wasi.dev/)

### Linux and shell scripting

- [Linux inode(7) — File Permissions](https://man7.org/linux/man-pages/man7/inode.7.html)
- [GNU Bash — Command Substitution](https://www.gnu.org/software/bash/manual/html_node/Command-Substitution.html)
- [GNU Bash — Redirections](https://www.gnu.org/software/bash/manual/html_node/Redirections.html)
- [GNU Bash — Pipelines](https://www.gnu.org/software/bash/manual/html_node/Pipelines.html)