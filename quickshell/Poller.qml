import Quickshell
import Quickshell.Io
import QtQuick

Scope {
   id: root

   property string command: ""
   property int interval: 1000 // ms
   property string value: ""

   Process {
      id: proc
      command: ["sh", "-c", root.command]
      running: true
      stdout: StdioCollector { 
         onStreamFinished: root.value = this.text.trim()
      }
   }

   Timer {
      interval: root.interval
      running: true
      repeat: true
      onTriggered: proc.running = true
   }
}
