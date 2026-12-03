# <Service> DevOps Manual

> Working Markdown draft for Confluence. Alert strings are verbatim so this document stays Ctrl+F-able from Sanesco.

## First Response

1. Identify the exact Sanesco alert message.
2. Find the matching entry under `Alert Entries`.
3. Identify the affected Nomad job/task/allocation.
4. Inspect the latest failed or unhealthy allocation stdout/stderr.
5. Apply the entry's mitigation or escalate with the listed evidence.

## Service Info

| Section | Details |
| --- | --- |
| Priority | <Critical/High/Medium/Low> |
| Owners | <team/contact> |
| Emergency contacts | <link or contact group> |
| Runtime platform | Nomad |
| Nomad jobs | `<job_name>` |
| Task names | `<task_name>` |
| Scheduling | <periodic batch / long-running service> |
| Executable | `<entrypoint and args>` |
| Logs | Nomad allocation stdout/stderr for `<job/task>` |
| Dashboards | <links or Unknown> |
| Alert source | Sanesco |

## Production Map

| Dependency | Production Value | Notes |
| --- | --- | --- |
| Upstream | `<host/url>` | <purpose> |
| RabbitMQ | `<host/exchange/queue>` | <publisher/consumer role> |
| Database | `<host/db/table>` | <read/write role> |
| Secrets | `<secret/env var names only>` | Do not include values |

## How To Inspect In Nomad

1. Open the affected Nomad job `<job_name>`.
2. Select the latest failed, unhealthy, or currently running allocation.
3. Inspect task stdout/stderr for the exact alert text and the first error before it.
4. If this is a periodic job, rerun only after the root cause is fixed.
5. If this is a long-running service, restart only after dependencies are healthy or config is corrected.

## Alert Entries

### Message: `<exact sanesco alert text>`

Service: `<job/task/component>`

Priority: Critical | High | Medium | Low

What it means: <one or two sentences explaining why the alert fires.>

Common causes:
- <cause 1>
- <cause 2>

What to do:
1. <inspect the most relevant log/allocation/dependency>
2. <fix or mitigate the likely root cause>
3. <verify recovery through logs, next run, queue drain, DB write, or dashboard>

Escalate when:
- <condition that requires maintainer/dev/provider help>

Background: <short implementation context that helps avoid wrong action.>

## Unknowns

- <Missing alert source/config/detail that must be confirmed before Confluence publication.>
