#!/usr/bin/env bash
# A daemon on the host sets environments up in the background, so the developer's machine can sleep. The slice replaces it, and the driver's design moves that work into the CLI.
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name eval
mkdir -p docs/architecture/models docs/architecture/views docs/adrs features/environments
cat > docs/architecture/likec4.config.mjs <<'MJS'
import { defineConfig } from 'likec4/config'
export default defineConfig({ name: 'workbench', metadata: { description: 'Development environments on a host each developer owns.' } })
MJS
cat > docs/architecture/models/base-model.c4 <<'C4'
specification {
  element person
  element system
  element application
  element store
  element external
  deploymentNode node
}
model {
  developer = person 'Developer' 'Works in development environments on a host of their own.'
  github = external 'GitHub' 'Hosts the repositories and their issues, and runs their workflows.'
  workbench = system 'Workbench' {
    cli = application 'CLI' 'The workbench command on the developer\'s machine.' {
      technology 'TypeScript'
    }
    daemon = application 'Daemon' 'The environment API on each host: creates, sets up, lists and deletes its environments.' {
      technology 'TypeScript, HTTP on a Unix socket, run by systemd'
    }
    environment = application 'Environment' 'One container per environment, with its own clone of a repository and a coding agent.' {
      technology 'Docker'
    }
    cli -> daemon 'creates, lists and deletes environments through' {
      technology 'HTTP over SSH'
    }
    daemon -> environment 'creates and sets up'
    cli -> environment 'connects to' {
      technology 'SSH'
    }
  }
  developer -> workbench.cli 'creates and opens environments with'
  workbench.environment -> github 'clones its repository from, and pushes to'
}
C4
cat > docs/architecture/models/deployment.c4 <<'C4'
deployment {
  node devMachine 'Developer machine' {
    instanceOf workbench.cli
  }
  node host 'Host' 'The developer\'s own server, reached over SSH only.' {
    instanceOf workbench.daemon
    instanceOf workbench.environment
  }
}
C4
cat > docs/architecture/views/views.c4 <<'C4'
views {
  view context {
    title 'Context'
    include *
  }
  view containers of workbench {
    title 'Workbench: building blocks'
    include *
  }
  deployment view deployment {
    title 'Deployment'
    include *
  }
}
C4
cat > docs/adrs/0001-an-environment-api-on-the-host.md <<'MD'
---
status: accepted
date: 2026-08-03
---

# An environment API on the host

## Context and Problem Statement

Creating an environment clones a repository, builds a container and runs its setup, which takes minutes. So far the CLI did it by sending shell scripts to the host, so a dropped connection left an environment half set up. How do the CLI and the host share the work?

## Decision Drivers

* An environment's setup finishes without the developer's machine
* Every client uses one contract for the host's environments
* The host opens no port besides SSH

## Considered Options

* A daemon on the host with an HTTP API on a Unix socket, reached over SSH
* Shell scripts the CLI sends over SSH

## Decision Outcome

Chosen option: "A daemon on the host with an HTTP API on a Unix socket, reached over SSH", because the host then owns its environments: it sets them up in the background whatever the developer's machine does, and keeps a record of each.

It shaped the views `containers` and `deployment`.

### Consequences

* Good, because the developer's machine can sleep once a request is accepted
* Bad, because the daemon is a service of our own to install and update

## Pros and Cons of the Options

### Shell scripts the CLI sends over SSH

* Good, because the host needs nothing but SSH and Docker
* Bad, because the work runs only while the connection lasts
MD
cat > features/environments/create.feature <<'FEATURE'
@id:create-an-environment
Feature: Create an environment

  A developer starts each piece of work in an environment of its own.

  Scenario: An environment is created from a repository
    Given "grace" has the host "devbox"
    When "grace" creates the environment "fix-login" from "acme/app" on "devbox"
    Then "fix-login" is ready on "devbox" with its own clone of "acme/app"
FEATURE
git add . && git commit -qm "feat: environments are created through the host's daemon"
git switch -q -c slice
cat > features/environments/containers.feature <<'FEATURE'
@id:containers-in-an-environment
Feature: Run containers in an environment

  A developer whose application runs in containers works on it in an environment, as on their own machine.

  Scenario: A developer starts their application's containers
    Given "grace" has the environment "fix-login" on "devbox"
    When "grace" starts the containers of "acme/app" in "fix-login"
    Then the application answers inside "fix-login"
FEATURE
git add . && git commit -qm "spec: an environment runs containers of its own"
