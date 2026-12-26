local CorePackages = game:GetService("CorePackages")
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings

local FFlagDevConsoleMicroProfilerImproveWording = require(script.Parent.Flags.FFlagDevConsoleMicroProfilerImproveWording)
local defineFastFlag = game:DefineFastFlag("DevConsoleMicroProfilerFixAutoTextClear", false)

local getClientReplicator = require(script.Parent.Parent.Parent.Util.getClientReplicator)

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local Components = script.Parent.Parent.Parent.Components

local Actions = script.Parent.Parent.Parent.Actions
local SetRCCProfilerState = require(Actions.SetRCCProfilerState)

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainRowPadding = Constants.GeneralFormatting.MainRowPadding
local ButtonWidth = Constants.MicroProfilerFormatting.ButtonWidth
local ButtonTextSize = Constants.MicroProfilerFormatting.ButtonTextSize
local MainWindow = Constants.Font.MainWindow
local MainWindowHeader = Constants.Font.MainWindowHeader
local UnselectedGray = Constants.Color.UnselectedGray
local SelectedBlue = Constants.Color.SelectedBlue

local unselectedGray = Constants.Color.UnselectedGray

local ServerProfilerInteraface = Roact.Component:extend("ServerProfilerInteraface")

function ServerProfilerInteraface:init()
	function self.onUtilTabHeightChanged(utilTabHeight)
		self:setState({ utilTabHeight = utilTabHeight })
	end

	function self.onFocusLostFrameRate(guiObject, _, _)
		gameSettings.RCCProfilerRecordFrameRate = guiObject.Text

		guiObject.Text = gameSettings.RCCProfilerRecordFrameRate
	end

	function self.onFocusLostTimeFrame(guiObject, _, _)
		gameSettings.RCCProfilerRecordTimeFrame = guiObject.Text

		guiObject.Text = gameSettings.RCCProfilerRecordTimeFrame
	end

	function self.requestRCCProfilerData(_)
		local clientReplicator = getClientReplicator()
		if clientReplicator then
			clientReplicator:RequestRCCProfilerData(
				gameSettings.RCCProfilerRecordFrameRate,
				gameSettings.RCCProfilerRecordTimeFrame
			)
			self.props.dispatchSetRCCProfilerState(true)
		end
	end

	function self.changeProfilerState(p)
		return function()
			gameSettings.OnScreenProfilerEnabled = p
			self:setState({ clientProfilerEnabled = p })
		end
	end

	self.state = {
		frameRate = gameSettings.RCCProfilerRecordFrameRate,
		timeFrame = gameSettings.RCCProfilerRecordTimeFrame,
	}
end

function ServerProfilerInteraface:render()
	local _size = self.props.size
	local _formFactor = self.props.formFactor
	local _tabList = self.props.tabList
	local waitingForRecording = self.props.waitingForRecording
	local lastFileOutputLocation = self.props.lastFileOutputLocation

	local _utilTabHeight = self.state.utilTabHeight

	local frameRate = self.state.frameRate
	local timeFrame = self.state.timeFrame
	local _clientProfilerEnabled = self.state.clientProfilerEnabled

	local flag = not waitingForRecording and #lastFileOutputLocation > 0

	local udim = UDim2.new(0.8, -ButtonWidth, 0, 30)
	local _ = UDim2.new(0.6, ButtonWidth, 0, 0)

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 135),
		BackgroundTransparency = 1,
		LayoutOrder = 4,
	}, {
		Label = Roact.createElement("TextLabel", {
			Size = UDim2.new(0, ButtonWidth, 0, 30),
			Position = UDim2.new(0.1, 0, 0, 0),
			Text = FFlagDevConsoleMicroProfilerImproveWording and "Server MicroProfiler" or "ServerProfiler",
			Font = MainWindowHeader,
			TextSize = ButtonTextSize,
			TextColor3 = Constants.Color.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			BackgroundColor3 = unselectedGray,
			BackgroundTransparency = 1,
		}),

		HorizontalLine = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0, 0, 0, 30),
		}),

		LabelFPS = Roact.createElement("TextLabel", {
			Size = UDim2.new(0, ButtonWidth, 0, 30),
			Position = UDim2.new(0.1, 0, 0, 37.5),
			Text = FFlagDevConsoleMicroProfilerImproveWording and "Frames to dump" or "Frames Per Second",
			Font = MainWindow,
			TextSize = ButtonTextSize,
			TextColor3 = Constants.Color.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			BackgroundColor3 = unselectedGray,
			BackgroundTransparency = 1,
		}),

		FPSTextBox = Roact.createElement("TextBox", {
			Size = udim,
			Position = UDim2.new(0.09999999999999998, ButtonWidth, 0, 37.5),
			Text = frameRate,
			Font = MainWindow,
			TextSize = ButtonTextSize,
			TextColor3 = Constants.Color.Text,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			BackgroundColor3 = unselectedGray,
			BackgroundTransparency = 0,
			ClearTextOnFocus = not defineFastFlag,

			[Roact.Event.FocusLost] = self.onFocusLostFrameRate,
		}),

		LabelTimeFrame = Roact.createElement("TextLabel", {
			Size = UDim2.new(0, ButtonWidth, 0, 30),
			Position = UDim2.new(0.1, 0, 0, 67.5),
			Text = FFlagDevConsoleMicroProfilerImproveWording and "Seconds to delay" or "Seconds to Record",
			Font = MainWindow,
			TextSize = ButtonTextSize,
			TextColor3 = Constants.Color.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			BackgroundTransparency = 1,
		}),

		TimeFrameTextBox = Roact.createElement("TextBox", {
			Size = udim,
			Position = UDim2.new(0.09999999999999998, ButtonWidth, 0, 67.5),
			Text = timeFrame,
			Font = MainWindow,
			TextSize = ButtonTextSize,
			TextColor3 = Constants.Color.Text,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			BackgroundColor3 = unselectedGray,
			BackgroundTransparency = 0,
			ClearTextOnFocus = not defineFastFlag,

			[Roact.Event.FocusLost] = self.onFocusLostTimeFrame,
		}, {
			GetDumpButton = Roact.createElement("TextButton", {
				Size = UDim2.new(0, ButtonWidth * 0.7, 0, 30),
				Position = UDim2.new(1, -ButtonWidth * 0.7, 1, 30),
				Text = waitingForRecording and "Recording" or "Start Recording",
				Font = MainWindow,
				TextSize = ButtonTextSize,
				TextColor3 = Constants.Color.Text,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				BackgroundColor3 = waitingForRecording and UnselectedGray or SelectedBlue,
				BackgroundTransparency = if waitingForRecording then 0.3 else 0,
				AutoButtonColor = not waitingForRecording,
				Active = not waitingForRecording,

				[Roact.Event.Activated] = self.requestRCCProfilerData,
			}),
		}),

		OutputPath = flag and Roact.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 0, 30),
			Position = UDim2.new(0, 0, 0, 97.5),
			Text = lastFileOutputLocation,
			Font = MainWindow,
			TextSize = ButtonTextSize,
			TextColor3 = Constants.Color.Text,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
		}),
	})
end

local function mapStateToProps(props, _)
	return {
		waitingForRecording = props.MicroProfiler.waitingForRecording,
		lastFileOutputLocation = props.MicroProfiler.lastFileOutputLocation,
	}
end

local function mapDispatchToProps(callback)
	return {
		dispatchSetRCCProfilerState = function(a, b)
			callback(SetRCCProfilerState(a, b))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(ServerProfilerInteraface)