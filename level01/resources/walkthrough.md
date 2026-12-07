# Level 01

## Step 1: Searching for files owned by flag01

```bash
find / -user flag01 -type f 2>/dev/null
```

### Explanation

This command searches the entire filesystem for regular files
owned by the user `flag01`, suppressing error messages such
as "Permission denied".

- `/` — starts the search from the root directory.
- `-user flag01` — filters files by owner.
- `-type f` — searches only for regular files.
- `2>/dev/null` — redirects standard error (stderr) to
  `/dev/null`, hiding error messages.


### Findings

Among the files owned by `flag01`, the following path
caught my attention:

`/sys/fs/cgroup/system.slice/gargoyle.service/memory.pressure`

- `/sys/fs/cgroup/` — the Linux control group filesystem.
- `system.slice` — a standard systemd slice used to
  organize system services.
- `gargoyle.service` — a systemd service unit name.
- `memory.pressure` — a kernel interface providing
  memory pressure statistics for the control group.

The most interesting discovery is `gargoyle.service`,
which appears to be a custom systemd service.

The ownership of the discovered file suggests a possible
connection between this service and the `flag01` user.

## Step 2: Examining the systemd service configuration

After discovering `gargoyle.service`, I decided to inspect
its configuration to understand its purpose, execution
parameters, and relationship with the `flag01` user.

```bash
systemctl cat gargoyle.service
```

### Explanation

- `systemctl` — a command-line utility used to inspect
  and manage systemd units.
- `cat` — displays the contents of a unit's configuration
  files, including any drop-in configuration files.
- `gargoyle.service` — the service being investigated.

### Findings

The `User=flag01` directive confirms that the service
is configured to run under the target user account.

The `ExecStart` directive exposes the flag in plaintext
as a command-line argument.

Since the systemd service configuration is readable
by the `level01` user, the flag can be recovered
without elevated privileges.

### Conclusion

The flag was successfully recovered by inspecting
the systemd service configuration.

## Vulnerability

### Cleartext Storage of Sensitive Information

**Classification:** CWE-312

The vulnerability consists of storing sensitive information
in plaintext inside a publicly readable service
configuration file.

### Root cause

- Sensitive information stored in a systemd unit file.
- Insufficient protection of sensitive data.
- Sensitive information passed as a command-line argument.

### Security impact

- Information disclosure.
- Loss of confidentiality.
- Unauthorized access to sensitive information.

### Mitigation

- Avoid storing secrets directly in service configuration files.
- Avoid passing sensitive information as command-line arguments.
- Use secure credential management mechanisms, such as
  systemd's `LoadCredential=`.
- Apply appropriate access controls and the principle
  of least privilege.

## References

- [CWE-312: Cleartext Storage of Sensitive Information](https://cwe.mitre.org/data/definitions/312.html)
- [CWE-214: Invocation of Process Using Visible Sensitive Information](https://cwe.mitre.org/data/definitions/214.html)
- [systemctl documentation](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html)
- [systemd.service documentation](https://www.freedesktop.org/software/systemd/man/latest/systemd.service.html)
- [systemd.exec documentation](https://www.freedesktop.org/software/systemd/man/latest/systemd.exec.html)
- [Linux Control Groups](https://docs.kernel.org/admin-guide/cgroup-v2.html)