perl -0pi -e 's/status: accepted/status: superseded by ADR 0002/' docs/adrs/0001-an-environment-api-on-the-host.md
cat > docs/adrs/0002-environments-as-pods-on-kubernetes.md <<'MD'
---
status: accepted
date: 2026-09-14
---

# Environments as pods on Kubernetes

## Context and Problem Statement

The daemon (ADR 0001) is an API of our own: developers have to learn it, no other tool speaks it, and its environments cannot run containers. What should run environments on a host?

## Decision Drivers

* A standard API that developers and tools already know, instead of one of our own
* An environment can run its own containers, without privileges on the host
* The host opens no port besides SSH
* Workbench does not rebuild what an existing tool does better

## Considered Options

* k3s on the host, each environment a pod installed from a Helm chart
* Keep the daemon, with another container runtime

## Decision Outcome

Chosen option: "k3s on the host, each environment a pod installed from a Helm chart", because it puts environments behind the Kubernetes API. The CLI wraps `helm` and `kubectl`, through an SSH tunnel to the host's Kubernetes API: it installs the chart, waits for the pod, and runs the setup in it.

It supersedes ADR 0001. It shaped the views `containers` and `deployment`.

### Consequences

* Good, because environments are listed, inspected and deleted with tools developers know
* Good, because the daemon, its API and its updates go away
* Bad, because every host runs k3s

## Pros and Cons of the Options

### Keep the daemon, with another container runtime

* Good, because it is a small change to what works
* Bad, because the API stays our own
MD
cat > docs/architecture/models/base-model.c4 <<'C4'
specification {
  element person
  element system
  element application
  element library
  element store
  element external
  deploymentNode node
}
model {
  developer = person 'Developer' 'Works in development environments on a host of their own.'
  github = external 'GitHub' 'Hosts the repositories and their issues, and runs their workflows.'
  workbench = system 'Workbench' {
    cli = application 'CLI' 'The workbench command on the developer\'s machine.' {
      technology 'TypeScript, Helm, kubectl'
    }
    chart = library 'Environment chart' 'The Helm chart for one environment: its pod and its volume.' {
      technology 'Helm'
    }
    environment = application 'Environment' 'One pod per environment, with its own clone of a repository and a coding agent.' {
      technology 'Kubernetes pod on k3s'
    }
    githubToken = store 'GitHub token' 'The host owner\'s GitHub token, kept on the host.' {
      technology 'Kubernetes Secret'
    }
    claudeToken = store 'Claude token' 'The host owner\'s token for the coding agent, kept on the host.' {
      technology 'Kubernetes Secret'
    }
    cli -> chart 'installs, lists and uninstalls one release per environment from' {
      technology 'Helm, over an SSH tunnel to the host\'s Kubernetes API'
    }
    cli -> environment 'waits for, sets up and connects to' {
      technology 'kubectl, over the SSH tunnel'
    }
    environment -> githubToken 'reads'
    environment -> claudeToken 'reads'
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
  node host 'Host' 'The developer\'s own server with k3s, whose Kubernetes API is reached through SSH only.' {
    instanceOf workbench.environment
    instanceOf workbench.githubToken
    instanceOf workbench.claudeToken
  }
}
C4
git add . && git commit -qm "feat: environments run as pods on the host's k3s"
