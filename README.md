*This project has been created as part of the 42 curriculum by npertsev.*

# Snowcrash

## Description

Snowcrash is a cybersecurity project from the 42 curriculum focused on vulnerability analysis, reverse engineering, and privilege escalation in a Linux environment.

The project consists of a series of Capture the Flag (CTF) challenges. The objective of each level is to analyze the target environment, identify security weaknesses, develop a proof of concept, and retrieve the corresponding flag.

This repository documents the investigation process, technical findings, exploitation methodology, and security implications of the vulnerabilities studied.

### Key Features

- Linux file permission and SUID binary analysis.
- Static and dynamic analysis of applications.
- Binary protocol analysis and UNIX domain socket communication.
- Authentication and authorization vulnerability analysis.
- Non-cryptographic hashing and brute-force search.
- OS command injection and privilege escalation.
- WebAssembly and WASI analysis.
- Technical walkthroughs and CWE vulnerability classifications.

## Instructions

### Prerequisites

- The Snowcrash challenge environment supplied for the project.
- A compatible virtualization platform if the environment is distributed as a virtual machine.
- A terminal and access to the challenge environment.
- Relevant analysis tools, such as `file`, `strings`, `less`, and `xxd`.
- Python 3, Perl, and a C compiler such as GCC for the corresponding proof-of-concept programs.
- WebAssembly Binary Toolkit (WABT), including `wat2wasm`, for the WebAssembly-related challenge.

The required runtime and tool versions depend on the supplied challenge environment. Use the versions provided or supported by that environment. No project-wide compilation or `.env` configuration is required for reading the walkthroughs.

### Setup and Execution

1. Clone this repository using its Git URL, or download a local copy.
2. Start the supplied Snowcrash challenge environment according to the project subject.
3. Log in using the credentials provided for the initial level.
4. Open the walkthrough corresponding to the current level in this repository.
5. Follow the documented reconnaissance, analysis, and verification steps inside the authorized challenge environment.
6. Compile or execute any supporting proof-of-concept programs as described in the relevant walkthrough.
7. Verify the result and proceed to the next level according to the challenge instructions.

Snowcrash is a collection of security challenges rather than a standalone application. Consequently, there is no single build or execution command for the entire project.

### Compilation Examples

For a standalone C proof of concept:

```bash
gcc -Wall -Wextra -o poc poc.c
./poc
```

For a Python script:

```bash
python3 poc.py
```

For a WebAssembly Text Format file:

```bash
wat2wasm module.wat -o module.wasm
```

These are generic examples; refer to the individual walkthroughs for the actual filenames, arguments, and execution requirements.

## Methodology

Each challenge is approached using a structured security analysis process:

1. **Reconnaissance:** inspect the environment, relevant files, ownership, and permissions.
2. **Analysis:** examine source code, binaries, embedded strings, and application behavior.
3. **Findings:** identify potential security weaknesses based on the collected evidence.
4. **Hypothesis formulation:** determine how the identified weaknesses could affect the application.
5. **Proof of concept:** test the hypothesis within the authorized challenge environment.
6. **Verification:** evaluate the results and confirm the vulnerability.
7. **Documentation:** record the commands, technical explanations, conclusions, and references.

## Technical Stack

| Technology | Purpose |
|---|---|
| Linux | Challenge environment and operating system security analysis. |
| Bash | Environment inspection and command-line operations. |
| C | Custom proof-of-concept programs and hash calculations. |
| Python 3 | Binary data processing and UNIX socket communication. |
| Perl | UNIX socket communication and scripting. |
| JavaScript / QuickJS | Analysis of token validation and application logic. |
| WebAssembly / WAT / WASI | Analysis of portable modules, linear memory, and system interfaces. |
| Markdown | Technical documentation and walkthroughs. |

These technologies are used according to the requirements of individual challenges. C provides low-level control over integer and byte operations, while Python and Perl simplify scripting and socket communication.

## Selected Security Findings

| Level | Security weakness studied | CWE |
|---|---|---|
| Level00 | Cleartext Storage of Sensitive Information in Executable | [CWE-318](https://cwe.mitre.org/data/definitions/318.html) |
| Level01 | Cleartext Storage of Sensitive Information | [CWE-312](https://cwe.mitre.org/data/definitions/312.html) |
| Level02 | Insecure Storage of Sensitive Information in a Temporary File | [CWE-378](https://cwe.mitre.org/data/definitions/378.html) |
| Level03 | Execution of Untrusted Code by a Privileged Service | [CWE-829](https://cwe.mitre.org/data/definitions/829.html) |
| Level05 | Incorrect Permission Assignment for Critical Resource | [CWE-732](https://cwe.mitre.org/data/definitions/732.html) |
| Level08 | Improper authorization | [CWE-285](https://cwe.mitre.org/data/definitions/285.html) |
| Level09 | Hard-coded authentication credentials | [CWE-798](https://cwe.mitre.org/data/definitions/798.html) |
| Level10 | OS command injection | [CWE-78](https://cwe.mitre.org/data/definitions/78.html) |

Other security concepts examined include insufficient input validation, insecure file permissions, and insufficient verification of data authenticity. Refer to the individual walkthroughs for evidence and detailed vulnerability classifications.

## Individual Contributions

**npertsev — Developer, Security Analyst, and Technical Documentation Author**

Responsibilities include challenge investigation, vulnerability analysis, hypothesis testing, development of supporting programs, and preparation of technical walkthroughs.

The technical work includes analysis of binary protocols, checksum calculations, authentication tokens, FNV-1a hashing, and WebAssembly modules.

## Resources

### Linux and Security

- [Linux Manual Pages](https://man7.org/linux/man-pages/)
- [GNU Bash Reference Manual](https://www.gnu.org/software/bash/manual/)
- [GNU Binutils Documentation](https://sourceware.org/binutils/docs/)
- [MITRE — Common Weakness Enumeration (CWE)](https://cwe.mitre.org/)
- [OWASP — Command Injection](https://owasp.org/www-community/attacks/Command_Injection)

### Programming and Technical Documentation

- [Python — Socket Programming](https://docs.python.org/3/library/socket.html)
- [Linux — UNIX Domain Sockets](https://man7.org/linux/man-pages/man7/unix.7.html)
- [C Language Reference](https://en.cppreference.com/w/c.html)
- [Fowler–Noll–Vo Hash Function](https://en.wikipedia.org/wiki/Fowler–Noll–Vo_hash_function)
- [QuickJS Documentation](https://bellard.org/quickjs/quickjs.html)
- [MDN — JavaScript Reference](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference)
- [WebAssembly Core Specification](https://webassembly.github.io/spec/core/)
- [WebAssembly Text Format](https://developer.mozilla.org/en-US/docs/WebAssembly/Guides/Understanding_the_text_format)
- [WebAssembly Binary Toolkit (WABT)](https://github.com/WebAssembly/wabt)
- [WASI — WebAssembly System Interface](https://wasi.dev/)

## Disclaimer

This repository is intended for educational purposes within the authorized Snowcrash challenge environment. The documented techniques must not be used against systems without explicit authorization.
