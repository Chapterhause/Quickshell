import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import QtQuick.Controls
import Quickshell.Services.Notifications
import Quickshell.Services.UPower 
import Quickshell.Networking

ShellRoot {	
	property int volume
	
// For battery notifications
	property bool isCharging: UPower.displayDevice.state == UPowerDeviceState.Charging
	property bool	chargePending: UPower.displayDevice.state == UPowerDeviceState.PendingCharge
	property bool wasCharging: false
	property int timeUntilCharged: UPower.displayDevice.timeToFull / 60	
	property int batLevel: UPower.displayDevice.percentage * 100

// Colors
	property string black: "#282828" 	
	property string grey: "#7C6F64"	
	property string white: "#EBDBB2"
	property string blue: "#458588"
	property string yellow: "#D79921"
	property string green: "#98971A"
	
	property string wallpaper: "paintForest"	
	property string app: "firefox"	
	property bool pomodoro: false
	property int notifIndex: 0 //Oldest present notification
	property string wifiStrength: (Networking.connectivity == NetworkConnectivity.Full) ? '󰤨' : (Networking.connectivity == NetworkConnectivity.Limited) ? '󰤟' : (Networking.connectivity == NetworkConnectivity.None) ? '󰤯' : '?'

		PanelWindow {
			id: bar
			anchors.top: true	
			anchors.right: true
			anchors.left: true
			implicitHeight: 40	
			color: "transparent"
			focusable: true	
//			RowLayout {
//				spacing: 10
//				anchors.fill: parent
//				anchors.centerIn: parent
//				Rectangle {
//					id: filler
//					implicitWidth: 600
//					implicitHeight: 40
//					color: "transparent" 
//				}

				Rectangle { 
					id: barContent
					x: 600
					implicitHeight: 40
					implicitWidth: 240
					color: black
					gradient: Gradient {
	//				orientation: Gradient.Horizontal
		        GradientStop { position: -1.8; color: grey }
		        GradientStop { position: 0.4; color: black }
		    	}
					bottomRightRadius: 10
					bottomLeftRadius: 10
		
			  	RowLayout {
				    anchors.fill: parent
						anchors.margins: 8
						spacing: 20

						RowLayout {
							Layout.preferredWidth: 30
							spacing: 3
					   	Repeater {
					      model: 5
					
					      Rectangle {
					        property var ws: Hyprland.workspaces.values.find(w => w.id === index + 1)
									property bool isActive: Hyprland.focusedWorkspace?.id === (index + 1)
									property string workspaceColor: isActive ? green : (ws ? grey : black)
									width: 9
									height: 9
									color: workspaceColor
									rotation: 45	
					        MouseArea {
					          anchors.fill: parent
					          onClicked: Hyprland.dispatch("workspace " + (index + 1))
				        }
				      }
			    	}	
					}		
			
	//				Process {
	//						id: wallpaperChange		
	//						command: [ "sh", "-c", "awww img --transition-type fade --transition-duration 1 ~/wallpaper/gruvbox/" + wallpaper + ".png"]
	//						running: false
	//					}
	//					
	//					ScrollView {	
	//						implicitWidth: 120
	//						implicitHeight: 20	
	//						ScrollBar.vertical.policy: ScrollBar.AlwaysOff
	//						focus: true	
	//						
	//						ColumnLayout {		
	//							Repeater {
	//								model: [ 
	//								"paintForest", 
	//								"studio", 
	//								"vendingMachines", 
	//								"corona",
	//								"cherryBlossom",
	//								"minimalSunset",
	//								"starfish",
	//								"antennas",
	//								"greenValley"
	//							]	
	//							
	//							MouseArea {
	//								required property var modelData
	//								height: 64
	//								width: 64
	//								Image {	
	//									source: "/home/simonn/wallpaper/gruvbox/" + modelData + ".png"
	//									fillMode: Image.Stretch
	//									sourceSize.width: 64
	//									sourceSize.height: 64
	//								}
	//								onClicked: {
	//									wallpaper = modelData
	//									wallpaperChange.running = true
	//								}
	//							}
	//						}
	//					}
	//				}	
			
					MouseArea {
						id: batArea
						Layout.preferredWidth: 10
						height: 25	
						anchors.verticalCenter: barContent 
						hoverEnabled: true
						Text {
							text: isCharging ? "󰂄" : (batLevel > 85) ? "󰁹" : (batLevel > 60) ? "󰂀" : (batLevel > 40) ? "󰁾" : (batLevel > 20) ? "󰁻" : "󰁺" 
							color: green
							font.pixelSize: 19
						}
						onPressed: { 
							batNotif.running = true
						}
					}			

	
				Process {
					id: batNotif
					command: ["sh", "-c", "notify-send '" + batLevel + "%' 'Battery Level Check'"]
				}
	
				Timer {
					id: chargeCheck
					interval: 15000
					running: true
					repeat: true
					onTriggered: {
						chargingNotif.running = (wasCharging !== (isCharging || chargePending))	
						wasCharging = (isCharging || chargePending)	
					}
				}		
	
				Process {
					id: chargingNotif
					command: [ "sh", "-c", "notify-send 'Laptop is now " + (isCharging ? "charging' 'Time until full: '" + (timeUntilCharged==0 ? "unknown" : timeUntilCharged + " minutes") : "discharging' 'Time until empty: unknown'")]
					running: false
				}
				
				Timer {
					id: lowBatCheck
					interval: 600000 // 600000 = Ten minutes
					running: true
					repeat: true
					onTriggered: {	
						lowBatWarning.running = (batLevel < 20) && !isCharging
					}
				}
	
				Process {
					id: lowBatWarning
					command: ["sh", "-c", "notify-send 'Only at " + batLevel + "%' 'Low battery - Charging recommended'"]
					running: false
				}	

//				ListModel {
//					id: dynamicBarModel
//					ListElement { text: (Networking.connectivity == NetworkConnectivity.Full) ? '󰤨' : (Networking.connectivity == NetworkConnectivity.Limited) ? '󰤟' : (Networking.connectivity == NetworkConnectivity.None) ? '󰤯' : '?'; color: "green"; press: "wifiMenu"}
//				}
//
//				RowLayout {
//					spacing: 5
//					Repeater {
//						id: dynamicBarElements
//						model: dynamicBarModel
//						delegate: MouseArea {
//							Layout.fillWidth: true
//							height: 25	
//							Text {
//								anchors.fill: parent
//								text: model.text
//								color: model.color
//							}
//						}
//					}
//				}	

	Loader {
		id: wifiLoader
		sourceComponent: wifiIndicator
	}

	Component {
		id: wifiIndicator
		MouseArea {
			width: 20
			height: 20
			onPressed: {
				wifiMenu.running = true
			}
			Text {
				text: (Networking.connectivity == NetworkConnectivity.Full) ? "󰤨" : (Networking.connectivity == NetworkConnectivity.Limited) ? "󰤟" : (Networking.connectivity == NetworkConnectivity.None) ? "󰤯" : '?'
				color: green
				font.pixelSize: 19
				anchors.centerIn: parent
			}	
		}
	}

//				MouseArea {
//					Text {
//						id: wifiText	
//						color: green 	
//						width: 12
//						height: 20
//						Layout.fillWidth: true
//						font.pixelSize: 19
//						text: (Networking.connectivity == NetworkConnectivity.Full) ? "󰤨" : (Networking.connectivity == NetworkConnectivity.Limited) ? "󰤟" : (Networking.connectivity == NetworkConnectivity.None) ? "󰤯" : '?'
//					}
//					Layout.preferredWidth: 20
//					height: 25
//					onPressed: {
//						wifiMenu.running = true
//					}
//				}
				
				Process {
					id: wifiMenu
					running: false
					command: ["sh", "-c", "notify-send 'Available Networks' '" + Networking.devices + "'"]
				}		

				MouseArea {	
					Layout.preferredWidth: 60
					height: 20
					onPressed: {
						if (!pomodoro) {							
							pomodoro = true
							pomStartNotif.running = true
							pomWork.running = true
							clock.text = " "
						}
						else {
							pomodoro = false
							pomWork.running = false 
							pomBreak.running = false 
							clock.color = white 
							pomAbortNotif.running = true
						}
					}	
					Text {
						anchors.centerIn: parent	
						id: clock
						color: white 
						Layout.preferredWidth: 100
						Layout.fillWidth: true
						font { pixelSize: 16; bold: true; family: "JetBrains Mono" }
						text: Qt.formatDateTime(new Date(), "HH:mm:ss")
						ToolTip {
							visible: hover
							text: "Test"
							delay: 10
						} 
					}
				}
			}
			
					Timer {	
						interval: 1000
						running: !pomodoro
						repeat: true
						onTriggered: clock.text = Qt.formatDateTime(new Date(), "HH:mm:ss") 
					}
	
					Timer {
						id: pomWork
						interval: 1500000 //1500000 = 25 min
						running: false 
						repeat: false
						onTriggered: {
							pomBreakNotif.running = true
							pomBreak.running = true	
							clock.color = green
						}
					}
	
					Process {
						id: pomStartNotif
						running: false
						command: ["sh", "-c", "notify-send 'Pomodoro Started' '25 minutes on the clock...'"]
					}
					
					Process {
						id: pomBreakNotif
						running: false
						command: ["sh", "-c", "notify-send 'Break started' '5 minutes on the clock...'"]
					}
	
					Process {
						id: pomEndNotif
						running: false
						command: ["sh", "-c", "notify-send 'All Done!' 'Press the clock to start again'"]
					}

					Process {
						id: pomAbortNotif
						running: false
						command: ["sh", "-c", "notify-send 'Pomodoro Aborted' 'No, no, wait--'"]
					}
					
					Timer {
						id: pomBreak
						interval: 300000 //300000 = 5 min
						running: false
						repeat: false	
						onTriggered: {
							pomEndNotif.running = true	
							pomodoro = false
							clock.color = white
						}
					}	
				}	
			
			
			Rectangle {
				id: notifs
				anchors.left: barContent.right
				anchors.leftMargin: 100
				implicitWidth: 600
				implicitHeight: 40
				color: "transparent"

				RowLayout {
					spacing: 0	
					Rectangle {
						id: notifSwitcher
						color: black
						bottomLeftRadius: 10
						visible: server.trackedNotifications.values == "" ? false : true
						height: 40
						width: 20
						ColumnLayout {
//							anchors.fill: parent
							anchors.left: parent.left
							anchors.leftMargin: 5		
							anchors.top: parent.top
							anchors.topMargin: 2
							Repeater {
								model: server.trackedNotifications		
								Layout.fillWidth: true
								delegate: Rectangle {	
									width: 9
									height: 9
									rotation: 45
									color: notifIndex == index ? white : black 
									border.color: white
									border.width: 1
									
									Timer {
										running: true
										interval: 5000
										onTriggered: { notifIndex = 0; modelData.dismiss()} 
									}
									MouseArea {
										anchors.fill: parent
										onClicked: notifIndex = index
									}
								}
							}
						}
					}
					
					Rectangle {	
						visible: server.trackedNotifications.values == "" ? false : true	
						height: 40
						width: 200
						id: notifCard	
						anchors.horizontalCenter: parent
						topRightRadius: 0
						topLeftRadius: 0
						radius: 10
						bottomLeftRadius: 0
						color: black
	
	
						MouseArea {
							anchors.fill: notifCard
							anchors.horizontalCenter: bar
//							onClicked: {
//																				anchors.fill: parent
//																				onClicked: notifIndex = modelData.indexmodelData.dismiss()
//							  Qt.platform.clipboard.text = modelData.summary + " | " + modelData.body
//							}
					
							ColumnLayout {	
								implicitHeight: parent.height - 5
								implicitWidth: notifCard.width
								spacing: 10

								Text { 		
									text: server.trackedNotifications.values[notifIndex].summary
									Layout.preferredWidth: notifCard.width	
									height: 5
									topPadding: 2
									leftPadding: 8
									bottomPadding: 8
									color: white
									elide: Text.ElideRight
									font.bold: true	
									font.family: "JetBrains Mono"
								}
		
								Text {	
									id: body
//									topPadding: 14
									leftPadding: 8
									Layout.preferredWidth: notifCard.width 
									text: server.trackedNotifications.values[notifIndex].body
									color: white
									anchors.centerIn: parent
									elide: Text.ElideRight
								}
							}	
						}
					}
				}
			}
	
//	PanelWindow {
//		id: pAnchor	
//		color: "transparent"
//		anchors.top: true
//		anchors.right: true			
//	}
//
//	PopupWindow {
//		id: pieMenu		
//		anchor.window: pAnchor
//		anchor.gravity: Edges.Top | Edges.Left
//		implicitWidth: 1400
//		implicitHeight: 1000 
//		visible: false
//		color: "transparent"
//			Repeater {
//				id: rep	
//				model: ["firefox", "nemo", "blender", "obsidian", "rawtherapee", "sioyek"]	
//    		delegate: Item {
//					id: element
//					height: 500
//					width: 160
//					y: -50
//					x: 625
//        	transformOrigin: Item.Bottom
//        	rotation: 360 / rep.model.length * index
//					
//					MouseArea {
//						id: pieButton
//						anchors.fill: parent	
//						hoverEnabled: true
//						onEntered: {
//							app = modelData		
//						}
//						
//						Rectangle {	
//							color: black
//							anchors.centerIn: element
//							y: 400
//							width: 150
//							height: 20
//							radius: 20	
//							rotation: -element.rotation
//							
//							Text {
//								text: modelData
//								anchors.centerIn: parent
//								color: modelData == app ? blue : white
//								font.pixelSize: 17 	
//							} 
//						}
//						anchors.horizontalCenter: parent.horizontalCenter
//					}
//    		}
//			}
			
//	}

//	Process {
//		id: launchApp
//		command: [ "sh", "-c", app ]
//		running: false
//	}
//
//	GlobalShortcut {
//    appid: "quickshell"
//    name: "pieMenuOn"
//    onPressed: {	
//			pieMenu.visible = true	
//		}	
//		onReleased: {	
//			launchApp.running = pieMenu.visible ? true : false
//			pieMenu.visible = false
//		}
//	}
//
////  GlobalShortcut {
//    appid: "quickshell"
//    name: "pieMenuOff"
//    onPressed: {	
//			pieMenu.visible = false
//			launchApp.running = true
//		}	
//	}

	GlobalShortcut {
		appid: "quickshell"
		name: "loadAudio"
		onPressed: {
			audioLoader.loading = true
			audioCount.running = true
		}
	}

	NotificationServer {
		id: server
		actionsSupported: true	
		bodySupported: true

		onNotification: n => {
			n.tracked = true	
		}
	}

//	PanelWindow {
//		id: fillerWindow
//		anchors.bottom: true
//		anchors.left: true
//		anchors.top: true
//		implicitWidth: 100
//		color: "transparent"
//	}

//	PanelWindow {
//		id: notifyWindow		
//		anchors.right: true
//		anchors.bottom: true		
//		anchors.top: true
//		margins.top: 50
//
//		implicitWidth: 100
//		implicitHeight: 500
//		color: "transparent" 
//
//		ColumnLayout {
//			width: parent.width		
//			spacing: 10
//
//			Repeater {
//				id: cards
//				model: server.trackedNotifications
//				delegate: Rectangle {
//					required property var modelData
//					width: parent.width	
//					height: 50
//					radius: 10	
//					border.color: white
//					border.width: 2
//					color: black
//
//					Timer {
//						running: true
//						interval: 5000
//						onTriggered: modelData.dismiss()
//					}
//
//					MouseArea {
//						anchors.fill: parent
//						onClicked: {
//							modelData.dismiss()
//						}
//				
//						ColumnLayout {	
//							width: parent.width	
//							spacing: 2
//							
//							Text { 	
//								topPadding: 5
//								leftPadding: 8
//								text: modelData.summary
//								width: parent.width
//								color: white
//								font.bold: true
//								font.family: "JetBrains Mono"
//								elide: Text.ElideRight
//							}
//	
//							Text {
//								leftPadding: 8
//								visible: text !== ""
//								width: parent.width
//								text: modelData.body
//								color: white
//								font.family: "JetBrains Mono"
//								wrapMode: Text.WordWrap	
//							}
//						}	
//					}
//				}
//			}
// }
}

}
