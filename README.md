# Ridley University – Secure Cloud Infrastructure

UDE6035CM Security and Compliance in the Cloud – Group ITBgirls

Ubuntu Server 26.04 LTS on VirtualBox, hosting the Ridley University website, a MariaDB database and university storage, secured and documented for the coursework.

## What is implemented

| Area | Implementation | Evidence |
|---|---|---|
| Web server | Apache2, HTTPS (TLS 1.2+), security headers, version hidden, no directory listing | `infrastructure/server/` |
| Network | Static IP 10.0.2.15, UFW default-deny (22, 53, 80, 443), dnsmasq DNS for ridley.local | `infrastructure/network/`, `firewall/`, `dns/` |
| Access | SSH key + MFA (Google Authenticator), no password/root login, Fail2ban, password policy | `infrastructure/ssh/`, `security/` |
| Roles (RBAC) | university-admin, lecturers, students with ACLs on storage | `infrastructure/storage/` |
| Database | MariaDB on localhost only, encryption at rest, least-privilege users | `infrastructure/database/` |
| Backups | GPG-encrypted (public key only on server), off-host disk, checksums, cron every 4 h | `scripts/backup/` |
| Monitoring | Health check every 5 minutes for services, website, disks and backup age | `scripts/monitoring/` |
| Audit | Lynis and Nmap before and after hardening (index 59 → 68) | `evidence/audit/` |

## Folders
- `website/` – Ridley University homepage
- `infrastructure/` – server configuration files
- `scripts/` – backup and monitoring scripts
- `evidence/` – audit results and test output

Secrets (private keys, passphrases, the MariaDB key file, MFA secrets) are never stored in this repository.

AI assistance (Claude) was used for guidance on commands and configuration; all steps were run, tested and documented by the group.

## Configuration management (Ansible)
`ansible/site.yml` applies and verifies the server's hardened state using the config files in this repo as the source of truth: firewall, SSH key + MFA, Fail2ban, password policy, Apache HTTPS, MariaDB encryption, DNS, RBAC/ACLs, backups and monitoring. It ends with automatic compliance checks (SSH policy, DB encryption, health check).

    cd ansible
    ansible-playbook site.yml -K --check --diff   # dry run
    ansible-playbook site.yml -K                  # apply

Evidence in `evidence/ansible/`: dry run, first apply, drift test (MaxAuthTries changed to 6 and automatically restored to 3), and a second run with changed=0 (idempotent).
