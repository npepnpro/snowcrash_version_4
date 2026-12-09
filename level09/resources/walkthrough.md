# Snowcrash — Level09

## Step 1: Search for regular files belonging to the `flag09` user

```bash
find / -user flag09 -type f 2>/dev/null
```

The search reveals:

```text
/opt/snowcrash/level09/da5id
```

## Step 2: Check the current user's identity and group memberships

```bash
id
```

The output shows that `level09` belongs to the `da5id` group (GID 4008), in addition to the `level09` and `levelgroup` groups.

## Step 3: Inspect `/opt/snowcrash/level09/da5id` permissions

```bash
ls -l /opt/snowcrash/level09/da5id
```

| File | Permissions | Owner | Group |
| --- | --- | --- | --- |
| `da5id` | `-r-sr-x---` | `flag09` | `da5id` |

### Findings

The lowercase s in the owner's execute position indicates that both the SUID bit and the execute permission are enabled.
When a user executes this binary, the process runs with the effective user ID (EUID) of the file's owner rather than that of the user who launched it, assuming the operating system honors SUID.

## Step 4: Inspect `/opt/snowcrash/level09/da5id` content

strings `/opt/snowcrash/level09/da5id` | less

### Findings

​```text
Token contains non-printable characters.
Token does not meet policy requirements.
Iheartpwnage
​```

Based on these findings, we assume that the
`/opt/snowcrash/level09/da5id` binary implements token
validation logic and that `Iheartpwnage` may be a valid token.

## Step 5: Execute the binary with `Iheartpwnage` as an argument

/opt/snowcrash/level09/da5id Iheartpwnage

## Conclusion

By exploiting a hard-coded credentials vulnerability, we were able to identify a valid authentication token embedded in the SUID binary. By passing the extracted token as a command-line argument, we successfully bypassed the intended authentication mechanism and retrieved the flag.

## References

- [GNU strings](https://sourceware.org/binutils/docs/binutils/strings.html)
- [Linux inode(7) — File Permissions and SUID](https://man7.org/linux/man-pages/man7/inode.7.html)
- [Linux execve(2)](https://man7.org/linux/man-pages/man2/execve.2.html)
- [CWE-798: Use of Hard-coded Credentials](https://cwe.mitre.org/data/definitions/798.html)
- [OWASP — Use of hard-coded password](https://owasp.org/www-community/vulnerabilities/Use_of_hard-coded_password)
