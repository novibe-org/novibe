# Classification

**Classify the change first**, before research and before any question: it decides how much effort the change
gets. It is yours to do, from the ticket and the project, in seconds. Say it in one line (*New capability,
high risk: runs commands unattended; touches two repositories*); the driver can correct it.

| | Low | High | Decides |
|---|---|---|---|
| **Novelty** | one more rule in a feature that exists, a bug fix, a refactoring, a changed value or wording | a new capability, integration, service or library | high: [research](research.md) |
| **Risk** | a wrong choice is seen at once and corrected in a word | it touches access, secrets, personal data, money or a law; crosses another trust boundary, such as untrusted input, a dependency, CI, or an LLM's prompt or tools; can lose data; or is hard to take back, such as a public interface or stored data | high: a choice no source settles is asked, and what was decided on it stands first in the pull request |
| **Size** | one part of one repository | a new part, a job no part owns yet, who talks to whom, or several repositories | high: the architecture step with its design review, and a slice cut thinner |

- **Each on its own** — a one-line change can be high risk, a big one low. No total, no score.
- **By what it touches**, never by what the ticket calls it.
- **In doubt, high.** Found out later that it is higher? Raise it, say so, and do what it calls for.
- **Risk is judged by the choice too** — in a high-risk change, the wording of a message is still low.
