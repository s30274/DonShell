import Quickshell
import Quickshell.Networking
import QtQuick
import QtQuick.Layouts
import qs.config
import qs.components

SlideMenu {
	id: root
	property WifiDevice wifiDevice: getWifiDevice()
	property bool scanNetwork: root.visible

	function getWifiDevice():WifiDevice {
		return Networking.devices.values.filter((device) => device.type == 1).shift()
	}

	onScanNetworkChanged: {
		if(scanNetwork){
			scannerEnabled: true
		} else {
			scannerEnabled: false
		}
	}

	ColumnLayout {
		id: menu
		anchors.horizontalCenter: parent.horizontalCenter
		Text {
			text: "Wi-fi networks:"
			color: Colors.white
			font { family: Appearance.fontFamily; pixelSize: Appearance.fontSize; bold: true }
		}
		Repeater {
			model: wifiDevice.networks.values
			required property Network modelData

			Rectangle {
				id: wifiEntryHighlight
				anchors.fill: wifiEntry
				color: Colors.muted

				MouseArea {
					anchors.fill: parent
					hoverEnabled: true
					onEntered: entryHighlight.color = Colors.muted
					onExited: entryHighlight.color = Colors.transparent
				}
			}

			RowLayout {
				id: wifiEntry
				spacing: Appearance.fontSize
				Text {
					function getWifiIcon(signalStrength: real): string {
						if (signalStrength <= 0.25)
							return "󰤟"
						else if (signalStrength <= 0.5)
							return "󰤢"
						else if (signalStrength <= 0.75)
								return "󰤥"
						return "󰤨"
					}

					Layout.fillWidth: true
					text: getWifiIcon(modelData.signalStrength) + " " + modelData.name
					color: Colors.white
					font { family: Appearance.fontFamily; pixelSize: Appearance.fontSize; bold: false }
					MouseArea {
						anchors.fill: parent
						onClicked: {
							console.log(NetworkState.toString(modelData.state))
							if (!modelData.connected)
								modelData.connect()
						}
					}
				}
				Text {
					text: modelData.connected ? "" : (NetworkState.toString(modelData.state) === "Connecting" ? "o" : " ")
					color: Colors.white
					font { family: Appearance.fontFamily; pixelSize: Appearance.fontSize; bold: false }
					MouseArea {
						anchors.fill: parent
						onClicked: {
							if (!modelData.connected)
								modelData.connect()
						}
					}
				}
			}
		}

		Text {
			text: "Disconnect"
			color: Colors.white
			font { family: Appearance.fontFamily; pixelSize: Appearance.fontSize; bold: false }

			MouseArea {
				anchors.fill: parent
				onClicked: {
					if(wifiDevice.connected)
						wifiDevice.disconnect()
				}
			}
		}
	}
}
