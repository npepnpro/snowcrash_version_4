### Hash prefix

The purpose of the program is to perform a search
for a string whose 32-bit FNV-1a hash begins with the
required hexadecimal prefix `fc`.

The program generates different candidate strings by changing
an integer value, calculates their hashes, and checks whether
the resulting hashes satisfy the required condition.

#### 1. Header files

| Header | Purpose |
|---|---|
| `stdio.h` | Provides `printf()` and `sprintf()`. |
| `stdint.h` | Provides the `uint32_t` data type. |
| `inttypes.h` | Provides the `PRIx32` format macro. |
| `string.h` | Provides `strncmp()` and `strlen()`. |

#### 2. Hash function implementation

```c
uint32_t hash(const char *s)
{
    uint32_t h = 0x811c9dc5;

    while (*s)
    {
        h = h ^ (unsigned char)*s;
        h = h * 0x01000193;
        s++;
    }
    return h;
}
```

The `hash()` function implements the 32-bit FNV-1a
hashing algorithm.

- `const char *s` — a pointer to the input string.
- `uint32_t h` — a 32-bit unsigned integer used to store
  the current hash value.
- `0x811c9dc5` — the FNV offset basis (initial hash value).
- `while (*s)` — iterates over the input string until
  the terminating null byte (`\0`) is reached.
- `h ^ (unsigned char)*s` — performs a bitwise XOR
  operation between the current hash value and the
  current byte.
- `h * 0x01000193` — multiplies the current hash value
  by the FNV prime.
- `s++` — advances the pointer to the next character.
- `return h` — returns the resulting 32-bit hash value.

#### 3. Variable declarations

```c
char s[100];
char hex[9];

const char *prefix = "fc";
```

- `s[100]` — a buffer used to store the generated
  candidate string.
- `hex[9]` — a buffer used to store the hexadecimal
  representation of the calculated hash.
- `prefix` — the required hexadecimal hash prefix.

The `hex` buffer requires exactly nine bytes because
a 32-bit integer is represented by eight hexadecimal
digits followed by a terminating null byte (`\0`).

For example:

```text
 f  c  1  2  3  4  5  6  \0
 0  1  2  3  4  5  6  7   8
```

#### 4. Search loop

```c
for (int i = 0; i < 1000; i++)
```

The loop allows the program to generate and test up to
one thousand different candidate strings.

The integer `i` is incremented after each unsuccessful
iteration, producing a different input string.

The program terminates earlier if a matching hash
is found.

#### 5. Candidate string generation

The `sprintf()` function constructs a candidate string
by replacing the `%d` format specifier with the current
value of `i` and storing the result in the buffer `s`.

For example, consider the following simplified string
template:

```c
sprintf(s, "hello%d", i);
```

| Iteration | Value of `i` | Generated string |
|---|---|---|
| 1 | 0 | `hello0` |
| 2 | 1 | `hello1` |
| 3 | 2 | `hello2` |
| 4 | 3 | `hello3` |

Changing the integer produces a different input for
the hash function.

Note that `sprintf()` only constructs a string and
writes it to a destination buffer. It does not execute
any commands contained in the generated string.

#### 6. Hash calculation

```c
uint32_t h = hash(s);
```

The generated candidate string is passed to the
`hash()` function.

The resulting 32-bit FNV-1a hash is stored in the
variable `h`.

The hash is recalculated on every iteration because
the input string changes.

#### 7. Conversion to hexadecimal representation

```c
sprintf(hex, "%08" PRIx32, h);
```

The `sprintf()` function converts the calculated
32-bit integer into a hexadecimal string and stores
it in the `hex` buffer.

| Element | Description |
|---|---|
| `%` | Introduces a format specifier. |
| `0` | Enables padding with leading zeros. |
| `8` | Specifies a minimum output width of eight characters. |
| `PRIx32` | Provides a portable hexadecimal format specifier for `uint32_t`. |
| `h` | The integer to be converted. |
| `hex` | The destination buffer. |

Examples:

| Hash value | Hexadecimal string |
|---|---|
| `0x1234` | `00001234` |
| `0xABCD1234` | `abcd1234` |
| `0xFC123456` | `fc123456` |

This conversion allows the program to compare the
hexadecimal representation of the hash with the
required prefix.

#### 8. Hash prefix verification

```c
if (strncmp(hex, prefix, strlen(prefix)) == 0)
```

The `strlen()` function calculates the length of the
required prefix.

Since the prefix is `fc`, its length is two characters.

Therefore, the condition is equivalent to:

```c
if (strncmp(hex, "fc", 2) == 0)
```

The `strncmp()` function compares the first two
characters of the calculated hexadecimal hash with
the required prefix.

It returns `0` if the compared characters match.

| Calculated hash | Required prefix | Result |
|---|---|---|
| `ab123456` | `fc` | No match |
| `fd123456` | `fc` | No match |
| `fc123456` | `fc` | Match |
| `fcabcdef` | `fc` | Match |

The remaining six hexadecimal characters are
irrelevant to the prefix verification.

#### 9. Displaying the result

```c
printf("String: %s\n", s);
printf("Hash: %s\n", hex);
return 0;
```

If the calculated hash begins with the required prefix,
the program displays:

- The matching candidate string.
- Its complete hexadecimal hash.

The `return 0` statement terminates the program
successfully.

If no matching hash is found after one thousand
iterations, the program terminates without displaying
a result.
