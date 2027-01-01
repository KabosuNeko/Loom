pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Polkit

// The session's polkit agent: `flow` is the question being asked (the runtime queues the rest), or null.
// Only one agent can register, so with another one running `registered` stays false
Singleton {
  readonly property var flow: agent.flow
  readonly property bool registered: agent.isRegistered

  PolkitAgent { id: agent }
}
