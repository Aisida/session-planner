# Jenkins vs GitHub Actions

How Jenkins concepts map to GitHub Actions, with examples from this repo's
[`pr.yml`](../.github/workflows/pr.yml).

## Quick reference

| Jenkins | GitHub Actions | Main difference |
|---|---|---|
| `Jenkinsfile` | `.github/workflows/*.yml` | A repo can have many workflows, each with its own triggers |
| Stage | Job or step | Steps share a machine; jobs don't |
| Agent | Runner (`runs-on`) | GitHub-hosted runners start clean for every job |
| Credentials | Secrets | Withheld from PRs that come from forks |
| Plugin | Action (`uses`) | Versioned per workflow, not installed on a server |
| Build triggers | `on:` events | Defined in the workflow file, not in job settings |

## Stage → job or step

A Jenkins stage has two possible equivalents:

- **Step:** when the work needs files from earlier work, or must run in order.
- **Job:** when the work needs a different machine, should run in parallel, or
  should report its own pass or fail on the PR.

In this repo, analyze, test and the APK build are **steps** in the `test` job
because they share one checkout. The iOS build is a separate **job**,
`build-ios`, because it needs macOS.

Two defaults are the reverse of Jenkins:

- **Order:** stages run one after another unless wrapped in `parallel`. Jobs run
  in parallel unless one declares `needs:`. Here, `build-ios` has `needs: test`,
  so it starts only after `test` passes.
- **Files:** stages on the same agent share a workspace. Jobs share nothing, so
  each one checks out the code again. Pass files between jobs with
  `upload-artifact` and `download-artifact`, much like `stash` and `unstash`.

## Agent → runner

```groovy
agent { label 'macos' }
```

```yaml
runs-on: macos-latest
```

A Jenkins agent is usually a long-lived machine that you maintain, so tools and
caches stay on it between builds. A GitHub-hosted runner is a new virtual machine
for every job. This has three consequences:

- Each job installs its own tools, which is why both jobs use `flutter-action`.
- Nothing is kept unless it is cached, which is why `cache:` is set for Flutter
  and Gradle.
- You depend on GitHub having a machine free. During a macOS shortage,
  `build-ios` failed after about 15 minutes in the queue without ever starting.
  `timeout-minutes` doesn't cover this, because it counts only once a job runs.

Self-hosted runners are the closest match to a Jenkins agent.

## Credentials → secrets

```groovy
withCredentials([string(credentialsId: 'api-key', variable: 'API_KEY')]) {
    sh './deploy.sh'
}
```

```yaml
- run: ./deploy.sh
  env:
    API_KEY: ${{ secrets.API_KEY }}
```

- Add secrets under **Settings → Secrets and variables → Actions**. They can
  belong to a repository, an environment or an organization.
- Both tools mask secret values in logs, but masking can miss a value that has
  been transformed, for example by base64 encoding.
- Secrets are plain strings. Store a file, such as a signing keystore, as base64
  and decode it in a step.
- Workflows triggered by `pull_request` from a fork don't receive secrets.
- `GITHUB_TOKEN` is created automatically for each job, so basic access to the
  repo needs no stored credential.

This repo's workflow uses no secrets yet. Signed release builds would need them.

## Plugins → actions

```yaml
- uses: actions/upload-artifact@v4
  with:
    name: app-debug-apk
    path: app/build/app/outputs/flutter-apk/app-debug.apk
```

An admin installs a Jenkins plugin once, and every job on that server uses the
same version. An action is referenced by the workflow that needs it, with its
version after the `@`. Upgrading `setup-java` from `v4` to `v5` was a one-line
change in a PR and affected only this repo.

An action is third-party code running in your build. A tag such as `@v2` can be
moved to different code, so pin actions you don't fully trust to a full commit
SHA.

| Jenkins plugin or step | Equivalent |
|---|---|
| Git (`checkout scm`) | `actions/checkout` |
| JDK tool | `actions/setup-java` |
| `archiveArtifacts` | `actions/upload-artifact` |
| Job Cacher | `actions/cache`, or `cache:` on a setup action |
| Shared library | Reusable workflow or composite action |

## Build triggers → `on:` events

```yaml
on:
  pull_request:
  push:
    branches: [main]
```

| Jenkins | GitHub Actions |
|---|---|
| Webhook, push | `on: push` |
| Multibranch pipeline, PR builds | `on: pull_request` |
| `cron('H 2 * * *')` | `on: schedule` with `cron: '17 2 * * *'` |
| **Build with Parameters** | `on: workflow_dispatch` with `inputs` |
| `upstream(...)` | `on: workflow_run` |
| `pollSCM(...)` | Not needed; GitHub sends the event itself |

Scheduled workflows use UTC by default, don't support Jenkins' `H`, and run only
from the default branch.

## Other useful equivalents

| Jenkins | GitHub Actions |
|---|---|
| `when { ... }` | `if:` |
| `post { always { ... } }` | A step with `if: always()` |
| `post { failure { ... } }` | A step with `if: failure()` |
| `environment { ... }` | `env:` |
| `dir('app') { ... }` | `working-directory: app` (for `run:` steps only) |
| `timeout(time: 30, unit: 'MINUTES')` | `timeout-minutes: 30` |
| `disableConcurrentBuilds(abortPrevious: true)` | `concurrency` with `cancel-in-progress: true` |
| `matrix { ... }` | `strategy: matrix:` |
| `input 'Deploy?'` | An environment with required reviewers |

## This repo's pipeline as a Jenkinsfile

A sketch for comparison only; it has not been run. It assumes agents labelled
`linux` and `macos` with Flutter already installed.

```groovy
pipeline {
    agent none
    options { disableConcurrentBuilds(abortPrevious: true) }
    stages {
        stage('test') {
            agent { label 'linux' }
            steps {
                dir('app') {
                    sh 'flutter pub get'
                    sh 'flutter analyze'
                    sh 'flutter test --coverage'
                    sh 'flutter build apk --debug'
                    archiveArtifacts 'build/app/outputs/flutter-apk/app-debug.apk'
                }
            }
        }
        stage('build-ios') {
            agent { label 'macos' }
            options { timeout(time: 30, unit: 'MINUTES') }
            steps {
                dir('app') {
                    sh 'flutter pub get'
                    sh 'flutter build ios --no-codesign'
                }
            }
        }
    }
}
```

The sketch differs from `pr.yml` in three ways:

- **Triggers** are set up in the Jenkins multibranch job, not in this file.
- **Tool installation** is missing because the agents are assumed to have Flutter.
- **Cancelling** applies to every branch here, while `pr.yml` cancels only PR runs.
