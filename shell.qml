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
import Quickshell.Services.Pipewire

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
	
//	property string wallpaper: "paintForest"		
	property bool pomodoro: false
	property bool isBreak: false
	property int notifIndex: 0 //0 = Oldest present notification	

		PanelWindow {
			id: bar
			anchors.top: true	
			anchors.right: true
			anchors.left: true
			implicitHeight: 40	
			color: "transparent"
			focusable: true	

				Rectangle { 
					id: barContent
					anchors.centerIn: parent
					implicitHeight: 40
					implicitWidth: barLayout.implicitWidth + 70
					color: black
					gradient: Gradient {
	//				orientation: Gradient.Horizontal
		        GradientStop { position: -1.8; color: grey }
		        GradientStop { position: 0.4; color: black }
		    	}
					bottomRightRadius: 10
					bottomLeftRadius: 10
		
			  	RowLayout {
						id: barLayout
						anchors.fill: parent
						anchors.margins: 8
						spacing: 15

						RowLayout {
							Layout.preferredWidth: 25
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

	Loader {
		id: flexLoader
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
				text: (Networking.connectivity == NetworkConnectivity.Full) ? "󰤨 " : (Networking.connectivity == NetworkConnectivity.Limited) ? "󰤟 " : (Networking.connectivity == NetworkConnectivity.None) ? "󰤯 " : '?'
				color: green
				font.pixelSize: 19
				anchors.centerIn: parent
			}	
		}
	}
	
	Component {
		id: audioIndicator
		Text {
			width: 30
			height: 20
			color: audioTracker.objects[0].audio.muted ? grey : yellow
			font { pixelSize: 16; family: "JetBrains Mono"; bold: true}
			text: Math.round(audioTracker.objects[0].audio.volume * 100) + "%"
		}
	}
	
	//PwNodes like defaultAudioSink have to be bound to an object of type PwObjectTracker to have certain values like volume exposed
	PwObjectTracker {
		id: audioTracker
		objects: Pipewire.defaultAudioSink
	}
				
				Process {
					id: wifiMenu
					running: false
					command: ["sh", "-c", "notify-send 'Available Networks' '" + Networking.devices + "'"]
				}		

				Loader {
					id: clockLoader
					sourceComponent: timeDisplay
				}

				Component {
					id: timeDisplay
					MouseArea {		
						width: 60
						height: 20
						onPressed: {
							pomodoro = true
							pomStartNotif.running = true
							pomWork.running = true
							clockLoader.sourceComponent = timeHide	
						}	
						Text {
							anchors.centerIn: parent	
							id: clock
							color: white 
							Layout.preferredWidth: 100
							Layout.fillWidth: true
							font { pixelSize: 16; bold: true; family: "JetBrains Mono" }
							text: Qt.formatDateTime(new Date(), "HH:mm:ss") 
						}
						Timer {	
							interval: 1000
							running: !pomodoro
							repeat: true
							onTriggered: { clock.text = Qt.formatDateTime(new Date(), "HH:mm:ss") }
						}
					}
				}

				Component {
					id: timeHide
					MouseArea {	
						width: 10
						height: 20
						onPressed: { 
							pomodoro = false
							pomWork.running = false 
							pomBreak.running = false 
							pomBreak = false
							pomAbortNotif.running = true
							clockLoader.sourceComponent = timeDisplay
						}
						Text {
							id: hideText
							text: "󰥔 "
							font {pixelSize: 19}
							color: isBreak ? green : grey
							anchors.centerIn: parent
						}
						
					}
				}
				
				Loader {
					id: notifLoader
					sourceComponent: server.trackedNotifications.values.length == 0 ? nullComp : notifs
				}
				Component {
					id: nullComp
					Rectangle {
						width: 0
					}
				}
			}
			
					Timer {	
						interval: 1000
						running: !pomodoro
						repeat: true
						onTriggered: { clock.text = Qt.formatDateTime(new Date(), "HH:mm:ss") }
					}
	
					Timer {
						id: pomWork
						interval: 1500000 //1500000 = 25 min
						running: false 
						repeat: false
						onTriggered: {
							pomBreakNotif.running = true
							pomBreak.running = true	
							isBreak = true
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
							isBreak = false
							clockLoader.sourceComponent = timeDisplay
						}
					}		
				}	
			
				Component	{
					id: notifs
			Rectangle {		
				implicitWidth: 150
				implicitHeight: 20
				color: "transparent"

				RowLayout {
					spacing: 0	
					Rectangle {
						id: notifSwitcher
						color: black
						bottomLeftRadius: 10
						visible: true
						implicitHeight: 20
						implicitWidth: 20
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
										onTriggered: { 
											notifIndex = 0 
											if (server.trackedNotifications.values.length == 0) {
												notifLoader.sourceComponent = null
											}
											modelData.dismiss()
										} 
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
						visible: true	
						height: 20
						width: 130
						id: notifCard	
						anchors.horizontalCenter: parent
						topRightRadius: 0
						topLeftRadius: 0
						radius: 10
						bottomLeftRadius: 0
						color: black
//						gradient: Gradient {
//							GradientStop { position: -1.8; color: green }
//		        	GradientStop { position: 0.4; color: black }
//						}			
	
						MouseArea {
							anchors.fill: notifCard
							anchors.horizontalCenter: bar
//							onClicked: {
//																				anchors.fill: parent
//																				onClicked: notifIndex = modelData.indexmodelData.dismiss()
//							  Qt.platform.clipboard.text = modelData.summary + " | " + modelData.body
//							}
					
							ColumnLayout {	
								anchors.centerIn: parent
								height: bar.height
								spacing: 15

								Text { 		
									text: server.trackedNotifications.values[notifIndex].summary
									Layout.preferredWidth: notifCard.width		
									height: 5
//									topPadding: 2
//									leftPadding: 8
//									bottomPadding: 8
									color: white
									elide: Text.ElideRight
									font.bold: true	
									font.family: "JetBrains Mono"
								}
		
								Text {	
									id: body
//									topPadding: 14
//									leftPadding: 8
									height: 5
									Layout.preferredWidth: 120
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
		}

	GlobalShortcut {
		appid: "quickshell"
		name: "loadAudio"
		onPressed: {
			flexLoader.sourceComponent = audioIndicator
			audioTime.running = true
		}
	}

	Timer {
		id: audioTime
		running: false
		interval: 3000
		onTriggered: {
			flexLoader.sourceComponent = wifiIndicator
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
}

}
