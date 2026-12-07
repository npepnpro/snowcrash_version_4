# Level 02

## Step 1: Searching for files owned by flag02

```bash
find / -user flag02 -type f 2>/dev/null
```

### Explanation

This command searches the entire filesystem for regular
files owned by the user `flag02`, suppressing error messages.

### Output (relevant excerpt)

```text
/sys/fs/cgroup/system.slice/kourier.service/memory.pressure
/tmp/kourier_delivery.tmp
```

### Findings

Two paths caught my attention:

- `kourier.service` — a systemd service potentially
  associated with the `flag02` user.
- `/tmp/kourier_delivery.tmp` — a temporary file
  potentially containing data related to the service.

The similar names suggest a possible relationship
between the service and the temporary file.

Unlike the virtual files located in `/proc` and `/sys`,
the temporary file may contain application-generated data.

## Step 2: Examining the temporary file

I decided to inspect the contents of the discovered
temporary file.

```bash
cat /tmp/kourier_delivery.tmp
```

### Explanation

- `cat` — reads and displays the contents of a file.
- `/tmp/kourier_delivery.tmp` — the temporary file
  being investigated.

### Findings

The command successfully displayed a plaintext string
stored inside the temporary file.

The file was readable by the `level02` user without
requiring elevated privileges.

### Conclusion

The flag was recovered by reading the contents of
an insufficiently protected temporary file.

## Vulnerability

### Insecure Storage of Sensitive Information in a Temporary File

**Primary classification:** CWE-312

**Related classification:** CWE-378

The vulnerability consists of storing sensitive information
in plaintext inside a temporary file accessible to an
unprivileged user.

### Root cause

- Sensitive information stored in a temporary file.
- Insufficient access restrictions.
- Storage of sensitive information in plaintext.

### Security impact

- Information disclosure.
- Loss of confidentiality.
- Unauthorized access to sensitive information.

### Mitigation

- Avoid storing sensitive information in temporary files
  whenever possible.
- Restrict file permissions to authorized users.
- Use secure temporary file creation mechanisms.
- Remove temporary files when they are no longer needed.
- Apply the principle of least privilege.

## References

- [CWE-312: Cleartext Storage of Sensitive Information](https://cwe.mitre.org/data/definitions/312.html)
- [CWE-378: Creation of Temporary File With Insecure Permissions](https://cwe.mitre.org/data/definitions/378.html)
- [CWE-732: Incorrect Permission Assignment for Critical Resource](https://cwe.mitre.org/data/definitions/732.html)
- [mkstemp(3) — Linux manual page](https://man7.org/linux/man-pages/man3/mkstemp.3.html)
- [cat(1) — Linux manual page](https://man7.org/linux/man-pages/man1/cat.1.html)
- [Linux file permissions — inode(7)](https://man7.org/linux/man-pages/man7/inode.7.html)