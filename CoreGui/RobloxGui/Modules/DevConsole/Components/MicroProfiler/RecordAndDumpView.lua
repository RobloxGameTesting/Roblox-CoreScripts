local CorePackages = game:GetService("CorePackages")
local MicroProfilerService = game:GetService("MicroProfilerService")
local TelemetryService = game:GetService("TelemetryService")

local BoxButton = require(script.Parent.Parent.BoxButton)
local Constants = require(script.Parent.Parent.Parent.Constants)
local MicroProfilerPanel = require(script.Parent.MicroProfilerPanel)
local NumberInput = require(script.Parent.Parent.NumberInput)

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings

local Actions = script.Parent.Parent.Parent.Actions
local AppendRecentDumpPath = require(Actions.AppendRecentDumpPath)
local SetRCCProfilerState = require(Actions.SetRCCProfilerState)

local getClientReplicator = require(script.Parent.Parent.Parent.Util.getClientReplicator)

local RecordAndDumpView = Roact.Component:extend("RecordAndDumpView")

local v = {
	eventName = "DevConsoleMpRecordAndDumpCounter",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 2025, 11, 24 },
	description = [[
		Counter to track the action of using the Developer Console to record and save MicroProfiler
		dumps for either the client or server.
	]],
}

function RecordAndDumpView:logRecordAndDumpAction(context: string)
	TelemetryService:LogCounter(v, {
		customFields = {
			context = context,
			secondsToDelay = self.state[`{context}SecondsToDelay`],
			framesToRecord = self.state[`{context}FramesToRecord`],
		},
	}, 1)
end

function RecordAndDumpView:numericInputRow(data)
	return {
		UIListLayout = Roact.createElement("UIListLayout", {
			Padding = UDim.new(0, 8),
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		UIPadding = Roact.createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 4),
			PaddingLeft = UDim.new(0, Constants.MicroProfilerFormatting.OptionTextPadding),
			PaddingRight = UDim.new(0, 4),
			PaddingTop = UDim.new(0, 4),
		}),
		OptionLabel = Roact.createElement("TextLabel", {
			Font = Constants.Font.MainWindow,
			Text = data.Text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = Constants.MicroProfilerFormatting.OptionTextSize,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Position = UDim2.fromOffset(8, 0),
			Size = UDim2.fromScale(0, 1),
		}, {
			UIFlexItem = Roact.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
		}),
		NumberInput = Roact.createElement(NumberInput, {
			Size = UDim2.new(0, 72, 1, 0),
			LayoutOrder = 3,
			OnNumberInputChanged = data.OnNumberInputChanged,
			Range = data.Range,
			DefaultValue = data.DefaultValue,
			IntegerOnly = data.IntegerOnly,
		}),
		NumberLimitsHint = Roact.createElement("TextLabel", {
			Font = Constants.Font.Log,
			Text = `({data.Range.Min}-{data.Range.Max})`,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 12,
			TextTransparency = 0.5,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			LayoutOrder = 2,
			Size = UDim2.new(0, 32, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Right,
		}),
	}
end

function RecordAndDumpView:recordAndDumpRows(data)
	local isClient = data.Context == "Client"

	return {
		self:numericInputRow({
			Context = data.Context,
			Text = "Number of frames to record",
			DefaultValue = if isClient then self.state.ClientFramesToRecord else self.state.ServerFramesToRecord,
			Range = NumberRange.new(1, 60),
			IntegerOnly = true,
			OnNumberInputChanged = function(p: number)
				if isClient then
					self:setState({ ClientFramesToRecord = p })
				else
					gameSettings.RCCProfilerRecordFrameRate = p
					self:setState({ ServerFramesToRecord = p })
				end
			end,
		}),
		self:numericInputRow({
			Context = data.Context,
			Text = "Seconds to delay",
			DefaultValue = if isClient then self.state.ClientSecondsToDelay else self.state.ServerSecondsToDelay,
			Range = NumberRange.new(1, 4),
			IntegerOnly = true,
			OnNumberInputChanged = function(p: number)
				if isClient then
					self:setState({ ClientSecondsToDelay = p })
				else
					gameSettings.RCCProfilerRecordTimeFrame = p
					self:setState({ ServerSecondsToDelay = p })
				end
			end,
		}),
		{
			UIPadding = Roact.createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 2),
				PaddingLeft = UDim.new(0, 2),
				PaddingRight = UDim.new(0, 2),
				PaddingTop = UDim.new(0, 2),
			}),
			Button = Roact.createElement(BoxButton, {
				text = if isClient
					then (if self.state.IsClientRecording then data.RecordButtonText.Recording else data.RecordButtonText.Idle)
					elseif self.props.IsServerRecording
					then data.RecordButtonText.Recording
					else data.RecordButtonText.Idle,
				size = UDim2.fromScale(1, 1),
				pos = UDim2.new(0, 0, 0, 0),
				onClicked = data.OnRecordButtonClicked,
				enabled = if isClient then not self.state.IsClientRecording else not self.props.IsServerRecording,
			}),
		},
	}
end

function RecordAndDumpView:init()
	self.state = {
		IsClientRecording = false,
		ClientFramesToRecord = 32,
		ClientSecondsToDelay = 1,

		ServerFramesToRecord = gameSettings.RCCProfilerRecordFrameRate,
		ServerSecondsToDelay = gameSettings.RCCProfilerRecordTimeFrame,
	}

	self.RecordingTasks = { Client = nil }
end

function RecordAndDumpView:willUnmount()
	if self.RecordingTasks.Client and coroutine.status(self.RecordingTasks.Client) ~= "dead" then
		task.cancel(self.RecordingTasks.Client)
	end
end

function RecordAndDumpView:render()
	return Roact.createElement(MicroProfilerPanel, {
		Title = "Record and dump",
		LayoutOrder = self.props.LayoutOrder,
		Sections = {
			{
				Name = "Client",
				Rows = self:recordAndDumpRows({
					Context = "Client",
					RecordButtonText = { Idle = "Begin client recording", Recording = "Recording client..." },
					OnRecordButtonClicked = function()
						if self.state.IsClientRecording then
							return
						end

						self:logRecordAndDumpAction("Client")
						self:setState({ IsClientRecording = true })

						self.RecordingTasks.Client = task.spawn(function()
							local result = MicroProfilerService:DumpToFileAsync(
								self.state.ClientSecondsToDelay,
								self.state.ClientFramesToRecord
							)

							self.props.dispatchAppendRecentDumpPath(result)

							self:setState(function(_)
								return { IsClientRecording = false }
							end)

							self.RecordingTasks.Client = nil
						end)
					end,
				}),
			},
			{
				Name = "Server",
				Rows = self:recordAndDumpRows({
					Context = "Server",
					RecordButtonText = { Idle = "Begin server recording", Recording = "Recording server..." },
					OnRecordButtonClicked = function()
						if self.props.IsServerRecording then
							return
						end

						local clientReplicator = getClientReplicator()
						if not clientReplicator then
							return
						end

						self:logRecordAndDumpAction("Server")

						clientReplicator:RequestRCCProfilerData(
							self.state.ServerFramesToRecord,
							self.state.ServerSecondsToDelay
						)

						self.props.dispatchSetRCCProfilerState(true)
					end,
				}),
			},
		},
	})
end

local function mapStateToProps(props, _)
	return { IsServerRecording = props.MicroProfiler.waitingForRecording }
end

local function mapDispatchToProps(callback)
	return {
		dispatchAppendRecentDumpPath = function(path: string)
			callback(AppendRecentDumpPath(path))
		end,
		dispatchSetRCCProfilerState = function(flag: boolean, p: string?)
			callback(SetRCCProfilerState(flag, p))
		end,
	}
end

return RoactRodux.connect(mapStateToProps, mapDispatchToProps)(RecordAndDumpView)