local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local ScriptContext = game:GetService("ScriptContext")
local ScriptProfilerService = game:GetService("ScriptProfilerService")

local ProfilerDataFormatV2 = require(script.Parent.ProfilerDataFormatV2)

local Components = script.Parent.Parent.Parent.Components
local ScrollingTextBox = require(Components.ScrollingTextBox)

local Actions = script.Parent.Parent.Parent.Actions

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainRowPadding = Constants.GeneralFormatting.MainRowPadding

local MainWindowHeader = Constants.Font.MainWindowHeader
local MainWindow = Constants.Font.MainWindow
local ButtonTextSize = Constants.MicroProfilerFormatting.ButtonTextSize
local UnselectedGray = Constants.Color.UnselectedGray

local ButtonWidth = Constants.MicroProfilerFormatting.ButtonWidth

local ProfilerExportView = Roact.PureComponent:extend("ProfilerExportView")

local function generateDefaultExportName(flag: boolean, data, p: string) -- 2 equivalent calls inferred from this helper
	local v = ""
	local text = flag and "client" or "server"
	local sessionStartTime = data and data.SessionStartTime

	if sessionStartTime then
		v = os.date("%Y%b%d-%H%M%S-", sessionStartTime / 1000) or ""
	end

	return "scriptprofiler-" .. v .. text .. p
end

function ProfilerExportView:init() end

function ProfilerExportView:didMount()
	self:setState({
		exportFilenameClient = generateDefaultExportName(true, self.props.client.data, ".json"), -- inferred equivalent call
		exportFilenameServer = generateDefaultExportName(false, self.props.server.data, ".json"), -- inferred equivalent call
	})
end

function ProfilerExportView:didUpdate() end

function ProfilerExportView:renderExportInputAndButton(flag: boolean, text: string, serializedData: string)
	return Roact.createElement(
		"TextLabel",
		{
			Size = UDim2.new(0.9, 0, 0, 30),
			Position = UDim2.new(0.05, 0, 0, 37.5),
			BackgroundTransparency = 0,
			BackgroundColor3 = UnselectedGray,
			Text = serializedData and "" or "Complete a profiling session to export data",
			TextSize = ButtonTextSize,
			Font = MainWindow,
			TextColor3 = Constants.Color.Text,
		},
		if serializedData then {
			InputField = Roact.createElement(ScrollingTextBox, {
				Text = text,
				TextSize = ButtonTextSize,
				Font = MainWindow,
				Size = UDim2.new(0.8, 0, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
				ShowNativeInput = true,
				TextColor3 = Constants.Color.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false,
				PlaceholderText = "Filename for export",

				TextBoxFocusLost = function(p, _, _)
					if flag then
						self:setState({ exportFilenameClient = p.text })
					else
						self:setState({ exportFilenameServer = p.text })
					end
				end,
			}),

			ExportButton = Roact.createElement("TextButton", {
				Size = UDim2.new(0.2, 0, 1, 0),
				Position = UDim2.new(0.8, 0, 0, 0),
				Text = "Export",
				Font = MainWindowHeader,
				TextSize = ButtonTextSize,
				TextColor3 = Constants.Color.Text,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				BackgroundColor3 = UnselectedGray,
				[Roact.Event.Activated] = function()
					local result = ScriptProfilerService:SaveScriptProfilingData(serializedData, text)

					if flag then
						self:setState({ clientSavePath = result })
					else
						self:setState({ serverSavePath = result })
					end
				end,
			}),
		} else {}
	)
end

function ProfilerExportView:renderExportSection(flag: boolean, text: string)
	local v, serializedData, savePath

	if flag then
		v = self.state.exportFilenameClient
		serializedData = self.props.client.serializedData
		savePath = self.state.clientSavePath
	else
		v = self.state.exportFilenameServer
		serializedData = self.props.server.serializedData
		savePath = self.state.serverSavePath
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 90),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
	}, {
		Label = Roact.createElement("TextLabel", {
			Size = UDim2.new(0, ButtonWidth, 0, 30),
			Position = UDim2.new(0.1, 0, 0, 0),
			Text = text,
			Font = MainWindowHeader,
			TextSize = ButtonTextSize,
			TextColor3 = Constants.Color.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			BackgroundColor3 = UnselectedGray,
			BackgroundTransparency = 1,
		}),

		HorizontalLine = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0, 0, 0, 30),
		}),

		Export = self:renderExportInputAndButton(flag, v, serializedData),

		SavedPath = if savePath
			then Roact.createElement("TextBox", {
				Size = UDim2.new(0.95, 0, 0, 30),
				Position = UDim2.new(0.05, 0, 0, 75),
				Text = "Saved to " .. savePath,
				Font = MainWindowHeader,
				TextSize = ButtonTextSize,
				TextColor3 = Constants.Color.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				BackgroundColor3 = UnselectedGray,
				BackgroundTransparency = 1,
				TextEditable = false,
				ClearTextOnFocus = false,
			})
			else nil,
	})
end

function ProfilerExportView:render()
	return Roact.createElement("Frame", {
		Size = self.props.size,
		BackgroundColor3 = Constants.Color.BaseGray,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			Padding = UDim.new(0, MainRowPadding * 2),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		Row = self:renderExportSection(true, "Client"),

		HorizontalLine = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, MainRowPadding),
			BackgroundTransparency = 1,
			LayoutOrder = 3,
		}),

		Row2 = self:renderExportSection(false, "Server"),
	})
end

local function mapStateToProps(props, _)
	return {
		client = props.ScriptProfiler.client,
		server = props.ScriptProfiler.server,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, nil)(ProfilerExportView)