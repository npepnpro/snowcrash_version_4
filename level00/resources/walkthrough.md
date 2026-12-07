# Level 00

## Step 1: Searching for files owned by flag00

```bash
find / -user flag00 -type f 2>/dev/null
```

### Explanation

This command searches the entire filesystem for regular files
owned by the user `flag00`, suppressing error messages such
as "Permission denied".

- `/` — starts the search from the root directory.
- `-user flag00` — filters files by owner.
- `-type f` — searches only for regular files.
- `2>/dev/null` — redirects standard error (stderr) to
  `/dev/null`, hiding error messages.

### Output

```
/opt/snowcrash/level00/hiro
```

### Findings

The search revealed a regular file named `hiro` owned by
`flag00`. Since this file belongs to the target user,
it may contain useful information for solving the challenge.

The next step is to inspect its permissions and ownership.

## Step 2: Inspecting the discovered file

```bash
ls -l /opt/snowcrash/level00/hiro
```

The `-l` option displays detailed file information, including
permissions, owner, group, size, and modification date.

### Output

```text
-r-sr-x--- 1 flag00 level00 27112 Jun 9 19:03 /opt/snowcrash/level00/hiro
```

### Findings

The output reveals the following information about the file:

- **Owner:** `flag00`
- **Group:** `level00`
- **Size:** 27112 bytes
- **Permissions:** `-r-sr-x---`

### Permissions analysis

- `-` — indicates a regular file.
- `r-s` — the owner has read and execute permissions,
  and the SUID (Set User ID) bit is set.
- `r-x` — members of the `level00` group have read
  and execute permissions.
- `---` — other users have no permissions.

The most important finding is the SUID bit, represented
by `s` in the owner's execute permission position.

For a native executable, the SUID bit allows the program
to run with the effective user ID of its owner (`flag00`),
provided the operating system honors the SUID bit.

## Step 3: Identifying the file type

After discovering that `hiro` has the SUID bit set,
I decided to determine its file type before investigating
its contents and behavior.

```bash
file /opt/snowcrash/level00/hiro
```

### Explanation

The `file` command identifies the type of a file by examining
its contents and characteristic signatures rather than
relying on its filename or extension.

This helps determine whether `hiro` is a compiled executable,
a script, a text file, or another type of file.

### Output

```text
/opt/snowcrash/level00/hiro: setuid ELF 64-bit LSB pie executable,
x86-64, version 1 (SYSV), dynamically linked,
interpreter /lib64/ld-linux-x86-64.so.2,
BuildID[sha1]=858e654e61250bbc89279fc13e47f74251359047,
for GNU/Linux 3.2.0, not stripped
```

### Findings

The output confirms that `hiro` is a compiled Linux executable.

- `setuid` — the SUID bit is set.
- `ELF` — Executable and Linkable Format, the standard
  binary format used on Linux.
- `not stripped` — the binary retains symbol information,
  which can make binary analysis easier.

## Step 4: Examining the symbol table

Since the previous command revealed that the binary is
not stripped, I decided to examine its symbol table
for symbols related to the flag.

```bash
readelf -s /opt/snowcrash/level00/hiro | grep flag
```

### Explanation

- `readelf` — displays information about ELF binaries.
- `-s` — displays the symbol table.
- `|` — passes the output of the first command to
  the next command.
- `grep flag` — filters the output to display only
  lines containing the word `flag`.

### Output

```text
12: 0000000000004640  27 OBJECT LOCAL DEFAULT 19 flag_data
13: 0000000000006060   4 OBJECT LOCAL DEFAULT 27 g_shutdown_flag
```

## Step 5: Examining the ELF section headers

The previous command revealed that the `flag_data` symbol
belongs to section 19. To better understand the structure
of the binary and identify this section, I examined the
ELF section headers.

```bash
readelf -SW /opt/snowcrash/level00/hiro
```

### Explanation

- `readelf` — displays information about ELF binaries.
- `-S` — displays the section headers.
- `-W` — enables wide output, preventing section
  information from being split across multiple lines.

### Output (relevant excerpt)

```text
[Nr] Name        Type      Address          Off    Size   ES Flg
[18] .rodata     PROGBITS  0000000000003000 003000 001640 00 A
[19] .flag_data  PROGBITS  0000000000004640 004640 00001b 00 A
[26] .data       PROGBITS  0000000000006000 005000 000018 00 WA
[27] .bss        NOBITS    0000000000006020 005018 000790 00 WA
```

### Findings

The binary contains 32 sections, including a custom
section named `.flag_data`.

## Step 6: Examining the contents of the .flag_data section

The previous command revealed a custom section named
`.flag_data`. I decided to inspect its contents to
determine what data was stored inside it.

```bash
readelf -x .flag_data /opt/snowcrash/level00/hiro
```

### Explanation

- `readelf` — displays information about ELF binaries.
- `-x` — displays a hexadecimal dump of a specified section.
- `.flag_data` — specifies the section to examine.
- `/opt/snowcrash/level00/hiro` — the binary being analyzed.

### Output

The output displays the contents of the `.flag_data`
section in three columns:

- **Left column:** virtual addresses in hexadecimal.
- **Middle column:** raw data represented in hexadecimal.
- **Right column:** ASCII representation of the data.

### Findings

The ASCII representation reveals a sequence of 26
printable characters followed by a null byte (`00`).

The null byte (`\0`) indicates the termination of a
C-style string.

### Conclusion

By examining the ELF symbol table, section headers,
and section contents, I was able to identify a string
embedded directly in the executable.

This technique is known as static binary analysis,
as the binary was examined without executing it.

## Vulnerability

### Cleartext Storage of Sensitive Information in Executable

**Classification:** CWE-318

The vulnerability consists of storing sensitive information
directly inside a compiled executable in plaintext.

The `hiro` binary contains a custom ELF section named
`.flag_data`, which stores the flag without encryption
or other protection.

Since the binary is readable by members of the `level00`
group, its contents can be examined through static
binary analysis.

### Root cause

- Sensitive information embedded directly in the executable.
- Storage of sensitive data in plaintext.
- Read access to the binary granted to the `level00` group.

### Security impact

- Disclosure of sensitive information.
- Loss of confidentiality.
- Exposure of the flag without executing the program.

### Mitigation

- Avoid embedding sensitive information in executables.
- Store secrets separately using appropriate access controls.
- Apply the principle of least privilege.
- Review compiled binaries for accidentally embedded secrets.

### Conclusion

The vulnerability was identified through static binary
analysis, without executing the binary, exploiting its
SUID permissions, or brute-forcing the SSH login.

This level demonstrates that compiled executables should
not be considered secure storage for sensitive information.

## References

- [CWE-318: Cleartext Storage of Sensitive Information in Executable](https://cwe.mitre.org/data/definitions/318.html)
- [CWE-312: Cleartext Storage of Sensitive Information](https://cwe.mitre.org/data/definitions/312.html)
- [GNU Binutils — readelf documentation](https://sourceware.org/binutils/docs/binutils/readelf.html)
- [ELF — Executable and Linkable Format](https://man7.org/linux/man-pages/man5/elf.5.html)
- [find(1) — Linux manual page](https://man7.org/linux/man-pages/man1/find.1.html)