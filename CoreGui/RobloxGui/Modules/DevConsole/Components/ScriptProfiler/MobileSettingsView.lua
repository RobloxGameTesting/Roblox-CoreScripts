local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local ScriptContext = game:GetService("ScriptContext")

local ProfilerUtil = require(script.Parent.ProfilerUtil)

local Components = script.Parent.Parent.Parent.Components
local DropDown = require(Components.DropDown)

local Actions = script.Parent.Parent.Parent.Actions
local SetScriptProfilerState = require(Actions.SetScriptProfilerState)

local Constants = require(script.Parent.Parent.Parent.Constants)
local offset = Constants.GeneralFormatting.MainRowPadding * 2
local SmallFrameHeight = Constants.UtilityBarFormatting.SmallFrameHeight

local MainWindowHeader = Constants.Font.MainWindowHeader
local MainWindow = Constants.Font.MainWindow
local ButtonTextSize = Constants.MicroProfilerFormatting.ButtonTextSize
local Text = Constants.Color.Text

local UnselectedGray = Constants.Color.UnselectedGray
local unselectedGray = Constants.Color.UnselectedGray
local SelectedBlue = Constants.Color.SelectedBlue

local ColorUnselectedGray = Constants.Color.UnselectedGray

local ButtonWidth = Constants.MicroProfilerFormatting.ButtonWidth

local DropDownArrowHeight = Constants.GeneralFormatting.DropDownArrowHeight
local halfDropDownArrowHeight = DropDownArrowHeight / 2
local DownArrow = Constants.Image.DownArrow

local defineFastFlag = game:DefineFastFlag("ScriptProfilerShowPlugins2", false)

local function makeFormattedStringTable(list, callback) -- 3 equivalent calls inferred from this helper
	local formattedStringTable = table.create(#list)

	for _, item in list do
		table.insert(formattedStringTable, callback(item))
	end

	return formattedStringTable
end

local function formatTimeSelection(p)
	if p == 0 then
		return "Off"
	end
	return ProfilerUtil.formatTimer(p)
end

local dropDownList = { "Callgraph", "Functions" }

local list = { 0, 1, 60, 300, 600 }
local formattedStringTable = makeFormattedStringTable(list, formatTimeSelection) -- inferred equivalent call
local list2 = { 1000, 10000 }
local formattedStringTable2 = makeFormattedStringTable(list2, ProfilerUtil.formatFrequency) -- inferred equivalent call

local list3 = { 0, 60, 300, 600 }
local formattedStringTable3 = makeFormattedStringTable(list3, formatTimeSelection) -- inferred equivalent call
local MobileSettingsView = Roact.PureComponent:extend("MobileSettingsView")

function MobileSettingsView:init() end

function MobileSettingsView:didMount() end

function MobileSettingsView:didUpdate() end

function MobileSettingsView:GetState(key)
	local v = if self.props.isClientView then self.props.client else self.props.server

	return v[key]
end

function MobileSettingsView:UpdateState(key, p)
	local v = if self.props.isClientView then self.props.client else self.props.server

	local clone = table.clone(v)
	clone[key] = p

	self.props.dispatchSetScriptProfilerState(self.props.isClientView, clone)
end

function MobileSettingsView:renderToggle(text, flag, callback)
	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, SmallFrameHeight),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
	}, {
		Label = Roact.createElement("TextLabel", {
			Size = UDim2.new(0, ButtonWidth, 0, SmallFrameHeight),
			Position = UDim2.new(0.1, 0, 0, 0),
			Text = text,
			Font = MainWindowHeader,
			TextSize = ButtonTextSize,
			TextColor3 = Constants.Color.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			BackgroundColor3 = ColorUnselectedGray,
			BackgroundTransparency = 1,
		}),

		ToggleButton = Roact.createElement("TextLabel", {
			Size = UDim2.new(0, ButtonWidth * 2, 0, SmallFrameHeight),
			Position = UDim2.new(0.9, -ButtonWidth * 2, 0, 0),
			BackgroundTransparency = 1,
		}, {
			OffButton = Roact.createElement("TextButton", {
				Size = UDim2.new(0.5, 0, 1, 0),
				Text = "Off",
				Font = MainWindowHeader,
				TextSize = ButtonTextSize,
				TextColor3 = Constants.Color.Text,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				BackgroundColor3 = flag and unselectedGray or SelectedBlue,

				[Roact.Event.Activated] = function()
					callback(false)
				end,
			}),

			OnButton = Roact.createElement("TextButton", {
				Size = UDim2.new(0.5, 0, 1, 0),
				Position = UDim2.new(0.5, 0, 0, 0),
				Text = "On",
				Font = MainWindowHeader,
				TextSize = ButtonTextSize,
				TextColor3 = Constants.Color.Text,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				BackgroundColor3 = flag and SelectedBlue or unselectedGray,

				[Roact.Event.Activated] = function()
					callback(true)
				end,
			}),
		}),
	})
end

function MobileSettingsView:renderStateToggle(text, p, _)
	local state = self:GetState(p)

	return self:renderToggle(text, state, function(p2)
		self:UpdateState(p, p2)
	end)
end

function MobileSettingsView:renderDropDown(text, p, dropDownList, dict, selectedIndex, flag)
	local dropDown = if flag
		then Roact.createElement("TextButton", {
			Position = UDim2.new(0.9, -ButtonWidth, 0, 0),
			Size = UDim2.new(0, ButtonWidth, 0, SmallFrameHeight),
			Text = dropDownList[selectedIndex],
			TextSize = ButtonTextSize,
			TextColor3 = Text,
			Font = MainWindow,
			AutoButtonColor = true,

			BackgroundColor3 = Constants.Color.InactiveBox,
			BackgroundTransparency = 0,
		}, {
			arrow = Roact.createElement("ImageLabel", {
				Image = DownArrow,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, DropDownArrowHeight, 0, DropDownArrowHeight),
				Position = UDim2.new(1, -DropDownArrowHeight - halfDropDownArrowHeight, 0.5, -halfDropDownArrowHeight),
			}),
		})
		else Roact.createElement("Frame", {
			Position = UDim2.new(0.9, -ButtonWidth, 0, 0),
			Size = UDim2.new(0, ButtonWidth, 0, SmallFrameHeight),
		}, {
			Selection = Roact.createElement(DropDown, {
				buttonSize = UDim2.new(1, 0, 0, SmallFrameHeight),
				dropDownList = dropDownList,
				selectedIndex = selectedIndex,
				onSelection = function(key)
					local state = self:GetState(p)

					if typeof(state) == "boolean" then
						state = key == 2
					elseif typeof(state) == "number" then
						state = dict[key]
					end

					self:UpdateState(p, state)
				end,
			}),
		})

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, SmallFrameHeight),
		BackgroundTransparency = 1,
	}, {
		Label = Roact.createElement("TextLabel", {
			Size = UDim2.new(0, ButtonWidth, 0, SmallFrameHeight),
			Position = UDim2.new(0.1, 0, 0, 0),
			Text = text,
			Font = MainWindowHeader,
			TextSize = ButtonTextSize,
			TextColor3 = Constants.Color.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			BackgroundColor3 = ColorUnselectedGray,
			BackgroundTransparency = 1,
		}),

		DropDown = dropDown,
	})
end

function MobileSettingsView:render()
	local isProfiling = self:GetState("isProfiling")

	return Roact.createElement("ScrollingFrame", {
		Size = self.props.size,
		BackgroundColor3 = Constants.Color.BaseGray,
		BackgroundTransparency = 1,
		LayoutOrder = 2,

		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			Padding = UDim.new(0, offset),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		Percentages = self:renderToggle("Percentages", self.props.usePercentages, function(p)
			self.props.dispatchSetScriptProfilerUsePercentages(p)
		end),

		LiveToggle = self:renderStateToggle("Live Update", "liveUpdate"),

		PluginsToggle = if defineFastFlag then self:renderStateToggle("Show Plugins", "showPlugins") else nil,

		GCToggle = self:renderStateToggle("GC Overhead", "showGc"),

		AverageDropDown = self:renderDropDown(
			"Average",
			"average",
			formattedStringTable,
			list,
			table.find(list, self:GetState("average")) or 1
		),

		FrequencyDropDown = self:renderDropDown(
			"Frequency",
			"frequency",
			formattedStringTable2,
			list2,
			table.find(list2, self:GetState("frequency")) or 1,
			isProfiling
		),

		TimerDropDown = self:renderDropDown(
			"Timer"
				.. (if isProfiling then ": " .. ProfilerUtil.formatTimer(self:GetState("timedProfilingCountdown")) else ""),
			"timedProfilingDuration",
			formattedStringTable3,
			list3,
			table.find(list3, self:GetState("timedProfilingDuration")) or 1,
			isProfiling
		),

		ViewDropDown = self:renderDropDown(
			"View",
			"isFunctionsView",
			dropDownList,
			nil,
			if self:GetState("isFunctionsView") then 2 else 1
		),
	})
end

local function mapStateToProps(props, _)
	return {
		usePercentages = props.ScriptProfiler.usePercentages,
		isClientView = props.ScriptProfiler.isClientView,
		client = props.ScriptProfiler.client,
		server = props.ScriptProfiler.server,
	}
end

local function mapDispatchToProps(callback)
	return {
		dispatchSetScriptProfilerState = function(isClientView, p)
			if isClientView then
				callback(SetScriptProfilerState(isClientView, nil, p, nil))
			else
				callback(SetScriptProfilerState(isClientView, nil, nil, p))
			end
		end,

		dispatchSetScriptProfilerUsePercentages = function(p)
			callback(SetScriptProfilerState(nil, p))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(MobileSettingsView)