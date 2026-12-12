from pathlib import Path
import shutil
root = Path("ios/App/App")
delegate = root / "AppDelegate.swift"
storyboard = root / "Base.lproj/Main.storyboard"
source = Path("native-prototypes/bridge/FinoveyaCapabilitiesPlugin.swift").read_text()
assert delegate.is_file() and storyboard.is_file(), "Unexpected Capacitor template"
swift = delegate.read_text()
assert "import Capacitor" in swift and "FinoveyaCapabilitiesPlugin" not in swift
# Append to an existing compiled source to avoid fragile project-file edits.
swift += "\n" + source + """
@objc(FinoveyaBridgeViewController)
class FinoveyaBridgeViewController: CAPBridgeViewController {
    override func capacitorDidLoad() {
        bridge?.registerPluginInstance(FinoveyaCapabilitiesPlugin())
    }
}
"""
xml = storyboard.read_text()
old = 'customClass="CAPBridgeViewController" customModule="Capacitor"'
assert xml.count(old) == 1, "Unexpected storyboard controller"
xml = xml.replace(old, 'customClass="FinoveyaBridgeViewController" customModule="App" customModuleProvider="target"')
delegate.write_text(swift)
storyboard.write_text(xml)
