local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local Actions = script.Parent.Parent.Parent.Actions

local Components = script.Parent.Parent.Parent.Components
local DataConsumer = require(Components.DataConsumer)
local LineGraph = require(Components.LineGraph)
local Sparkline = require(Components.Sparkline)
local MainViewConnectivityPanel = require(script.Parent.MainViewConnectivityPanel)
local MainViewSubscriptionsPanel = require(script.Parent.MainViewSubscriptionsPanel)
local MainViewRemoteOperationsPanel = require(script.Parent.MainViewRemoteOperationsPanel)
local MainViewClientOperationQueuePanel = require(script.Parent.MainViewClientOperationQueuePanel)
local CollapsibleSection = require(script.Parent.CollapsibleSection)

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainRowPadding = Constants.GeneralFormatting.MainRowPadding
local LineGraphHeight = Constants.GeneralFormatting.LineGraphHeight

local UtilAndTab = require(Components.UtilAndTab)

local set = {
	rttMs = true,
	incomingBitrateKbps = true,
	outgoingBitrateKbps = true,
	incomingJitterMs = true,
	outgoingJitterMs = true,
	jitterBufferDelayMs = true,
	incomingLossPercent = true,
	outgoingLossPercent = true,
}

local texts = { "Connection", "Incoming", "Outgoing" }

local convertTimeStamp = require(script.Parent.Parent.Parent.Util.convertTimeStamp)

local VoiceDebugFieldMeta = require(script.Parent.VoiceDebugFieldMeta)
local VoiceDebugFieldDisplayOrder = require(script.Parent.VoiceDebugFieldDisplayOrder)

local GetFFlagVoiceDebugConsoleV2 = require(script.Parent.GetFFlagVoiceDebugConsoleV2)
local ShouldShowVoiceDebugRoleViews = require(script.Parent.Parent.ShouldShowVoiceDebugRoleViews)
local GetFFlagDevConsoleVoiceDebugRoleSwitcher = require(script.Parent.Parent.GetFFlagDevConsoleVoiceDebugRoleSwitcher)

local InfoBanner = require(Components.InfoBanner)
local VoiceDebugViewerRole = require(script.Parent.VoiceDebugViewerRole)
local VoiceDebugRoleAccess = require(script.Parent.VoiceDebugRoleAccess)
local VoiceDebugRoleDerived = require(script.Parent.VoiceDebugRoleDerived)
local VoiceDebugRoleConstants = require(script.Parent.VoiceDebugRoleConstants)
local VoiceDebugRoleConnectivity = require(script.Parent.VoiceDebugRoleConnectivity)
local VoiceDebugRoleSubscriptions = require(script.Parent.VoiceDebugRoleSubscriptions)
local VoiceDebugRoleMessageLog = require(script.Parent.VoiceDebugRoleMessageLog)
local VoiceDebugRoleClientActivity = require(script.Parent.VoiceDebugRoleClientActivity)
local VoiceDebugRoleSwitcher = require(script.Parent.VoiceDebugRoleSwitcher)

local FreezeToggle = require(script.Parent.FreezeToggle)
local VoiceSourceToggle = require(script.Parent.VoiceSourceToggle)

local list = {
	"incomingBitrateKbps",
	"outgoingBitrateKbps",
	"outgoingCodec",
	"incomingLossPercent",
	"totalConcealmentEvents",
	"lastPublisherAudioLevelDbov",
	"lastSubscriberAudioLevelDbov",
}

local set2 = {
	totalConcealmentEvents = true,
	lastPublisherAudioLevelDbov = true,
	lastSubscriberAudioLevelDbov = true,
}

local clone = table.clone(VoiceDebugFieldDisplayOrder)
for _, item in list do
	table.insert(clone, item)
end

table.insert(
	clone,
	table.find(clone, "incomingLossPercent") + 1,
	"outgoingLossPercent"
)

local function getX(p)
	return p.time
end

local function getY(p)
	return p.value
end

local function makeStringFormatY(key: string) -- 2 equivalent calls inferred from this helper
	local unit = VoiceDebugFieldMeta[key] and VoiceDebugFieldMeta[key].unit
	return function(p): string
		if unit then
			return string.format("%.1f %s", p, unit)
		end
		return string.format("%.1f", p)
	end
end

local function getFieldSeverity(key: string, p) -- 7 equivalent calls inferred from this helper
	return VoiceDebugFieldMeta.getFieldSeverity(key, p)
end

local function severityColor(severity, color: Color3) -- 3 equivalent calls inferred from this helper
	if severity == "error" then
		return Constants.Color.ErrorRed
	elseif severity == "warn" then
		return Constants.Color.WarningYellow
	elseif severity == "ok" then
		return Constants.Color.HoverGreen
	end
	return color
end

local function formatNumber(key: string, p: number): string -- 2 equivalent calls inferred from this helper
	if set[key] then
		return string.format("%.2f", p)
	end
	return tostring(p)
end

local function formatValue(key: string, stat)
	if stat == nil then
		return "—"
	end
	local entry = VoiceDebugFieldMeta[key]
	local unit = entry and entry.unit
	local formattedNumber = formatNumber(key, stat) -- inferred equivalent call
	if unit then
		return string.format("%s %s", formattedNumber, unit)
	end
	return formattedNumber
end

local function formatCardSubCaption(p, unit: string?): string -- 6 equivalent calls inferred from this helper
	local text = p and string.format("%.1f", p.max) or "—"
	if unit then
		return string.format("%s · peak %s%s", unit, text, unit)
	end
	return string.format("peak %s", text)
end

local function formatCardValue(value, decimals: number?): string -- 6 equivalent calls inferred from this helper
	if type(value) ~= "number" then
		return "—"
	end
	return string.format("%." .. tostring(decimals or 0) .. "f", value)
end

local function HealthCard(props)
	local textColor = severityColor(props.severity, Constants.Color.Text) -- inferred equivalent call

	return Roact.createElement("Frame", {
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(0, 110, 0, 56),
		BackgroundColor3 = Constants.Color.TextBoxGray,
		BorderSizePixel = 0,
	}, {
		Stroke = Roact.createElement("UIStroke", {
			Color = Constants.Color.BorderGray,
			Thickness = 1,
			BorderStrokePosition = Enum.BorderStrokePosition.Inner,
			Transparency = 0.5,
		}),

		Padding = Roact.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
			PaddingTop = UDim.new(0, 6),
			PaddingBottom = UDim.new(0, 6),
		}),

		Layout = Roact.createElement("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),

		Caption = Roact.createElement("TextLabel", {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 14),
			Text = props.caption,
			Font = Constants.Font.MainWindowHeader,
			TextSize = Constants.DefaultFontSize.MainWindowHeader,
			TextColor3 = Constants.Color.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
		}),

		Value = Roact.createElement("TextLabel", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 20),
			Text = props.value,
			Font = Constants.Font.MainWindowBold,
			TextSize = 18,
			TextColor3 = textColor,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
		}),

		SubCaption = Roact.createElement("TextLabel", {
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 12),
			Text = props.subCaption or "",
			Font = Constants.Font.MainWindow,
			TextSize = 11,
			TextColor3 = Constants.Color.BorderGray,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
		}),
	})
end

local MainViewVoiceDebug = Roact.PureComponent:extend("MainViewVoiceDebug")

function MainViewVoiceDebug:init()
	function self.onUtilTabHeightChanged(utilTabHeight)
		self:setState({ utilTabHeight = utilTabHeight })
	end

	function self.onStatsUpdated(stats)
		if self.state.frozen then
			return
		end
		self:setState({
			stats = stats,
			series = self.props.VoiceDebugData:getSeries(),
			connectivity = self.props.VoiceDebugData:getConnectivity(),
			subscriptions = self.props.VoiceDebugData:getSubscriptions(),
			remoteOperations = self.props.VoiceDebugData:getRemoteOperations(),
			source = self.props.VoiceDebugData:getSource(),
		})
	end

	function self.onSourceChanged(source)
		self.props.VoiceDebugData:setSource(source)
		self:setState({
			source = source,
			stats = self.props.VoiceDebugData:getCurrentData(),
			series = self.state.frozen and self.props.VoiceDebugData:getSeriesSnapshot()
				or self.props.VoiceDebugData:getSeries(),
			connectivity = self.props.VoiceDebugData:getConnectivity(),
			subscriptions = self.props.VoiceDebugData:getSubscriptions(),
			remoteOperations = self.props.VoiceDebugData:getRemoteOperations(),
		})
	end

	function self.onFreezeToggled()
		if self.state.frozen then
			self:setState({
				frozen = false,
				stats = self.props.VoiceDebugData:getCurrentData(),
				series = self.props.VoiceDebugData:getSeries(),
				connectivity = self.props.VoiceDebugData:getConnectivity(),
				subscriptions = self.props.VoiceDebugData:getSubscriptions(),
				remoteOperations = self.props.VoiceDebugData:getRemoteOperations(),
			})
		else
			self:setState({ frozen = true, series = self.props.VoiceDebugData:getSeriesSnapshot() })
		end
	end

	function self.onViewerRoleSelected(viewerRoleOverride)
		if not GetFFlagDevConsoleVoiceDebugRoleSwitcher() then
			return
		end
		self:setState({ viewerRoleOverride = viewerRoleOverride })
	end

	local signal = self.props.VoiceDebugData:Signal()
	self._statsUpdatedConnection = signal:Connect(self.onStatsUpdated)

	self.utilRef = Roact.createRef()

	self.state = {
		utilTabHeight = 0,
		stats = {},
		series = {},
		connectivity = {},
		subscriptions = {},
		remoteOperations = {},
		source = self.props.VoiceDebugData:getSource(),
		selectedGraphKeyByGroup = {},
		frozen = false,
	}
end

function MainViewVoiceDebug:didMount()
	local size = self.utilRef.current.Size
	self:setState({ utilTabHeight = size.Y.Offset })
end

function MainViewVoiceDebug:didUpdate()
	local size = self.utilRef.current.Size
	if size.Y.Offset ~= self.state.utilTabHeight then
		self:setState({ utilTabHeight = size.Y.Offset })
	end
end

function MainViewVoiceDebug:willUnmount()
	if self._statsUpdatedConnection then
		self._statsUpdatedConnection:Disconnect()
		self._statsUpdatedConnection = nil
	end
end

function MainViewVoiceDebug:onGraphRowClicked(key: string)
	local entry = VoiceDebugFieldMeta[key]
	local key2 = entry and entry.group or key

	local clone = table.clone(self.state.selectedGraphKeyByGroup)
	if clone[key2] == key then
		clone[key2] = nil
	else
		clone[key2] = key
	end
	self:setState({ selectedGraphKeyByGroup = clone })
end

function MainViewVoiceDebug:renderHealthStrip()
	local stats = self.state.stats
	local series = self.state.series

	return Roact.createElement("Frame", {
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 56),
		BackgroundTransparency = 1,
	}, {
		Layout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, MainRowPadding),
		}),

		RoundTrip = Roact.createElement(HealthCard, {
			layoutOrder = 1,
			caption = "Round-trip",
			value = formatCardValue(stats.rttMs, 2), -- inferred equivalent call
			severity = getFieldSeverity("rttMs", stats.rttMs), -- inferred equivalent call
			subCaption = formatCardSubCaption(series.rttMs, "ms"), -- inferred equivalent call
		}),

		LossIn = Roact.createElement(HealthCard, {
			layoutOrder = 2,
			caption = "Loss in",
			value = formatCardValue(stats.incomingLossPercent, 1), -- inferred equivalent call
			severity = getFieldSeverity("incomingLossPercent", stats.incomingLossPercent), -- inferred equivalent call
			subCaption = formatCardSubCaption(series.incomingLossPercent, "%"), -- inferred equivalent call
		}),

		JitterIn = Roact.createElement(HealthCard, {
			layoutOrder = 3,
			caption = "Jitter in",
			value = formatCardValue(stats.incomingJitterMs, 2), -- inferred equivalent call
			severity = getFieldSeverity("incomingJitterMs", stats.incomingJitterMs), -- inferred equivalent call
			subCaption = formatCardSubCaption(series.incomingJitterMs, "ms"), -- inferred equivalent call
		}),

		Streams = Roact.createElement(HealthCard, {
			layoutOrder = 4,
			caption = "Streams",
			value = string.format(
				"%s / %s",
				tostring(stats.incomingStreams or "—"),
				tostring(stats.outgoingStreams or "—")
			),
			severity = nil,
			subCaption = "in / out",
		}),
	})
end

function MainViewVoiceDebug:getViewerRole()
	if GetFFlagDevConsoleVoiceDebugRoleSwitcher() then
		return VoiceDebugViewerRole.resolveViewerRole(self.props.viewerRole, self.state.viewerRoleOverride)
	end
	return self.props.viewerRole
end

function MainViewVoiceDebug:isRoleSwitcherVisible()
	return GetFFlagDevConsoleVoiceDebugRoleSwitcher()
		and #VoiceDebugViewerRole.permittedRoles(self.props.viewerRole) >= VoiceDebugRoleConstants.MIN_SWITCHABLE_ROLES
end

function MainViewVoiceDebug:renderRoleSwitcher(layoutOrder: number)
	if not self:isRoleSwitcherVisible() then
		return nil
	end
	return Roact.createElement(VoiceDebugRoleSwitcher, {
		tabRole = self.props.viewerRole,
		selectedRole = VoiceDebugViewerRole.resolveTabRole(self:getViewerRole()),
		onRoleSelected = self.onViewerRoleSelected,
		layoutOrder = layoutOrder,
	})
end

function MainViewVoiceDebug:isRoleView()
	return ShouldShowVoiceDebugRoleViews() and VoiceDebugViewerRole.isRoleView(self:getViewerRole())
end

function MainViewVoiceDebug:renderRoleHealthStrip()
	if not ShouldShowVoiceDebugRoleViews() then
		return nil
	end
	local stats = self.state.stats
	local series = self.state.series
	local isPlayer = self:getViewerRole() == VoiceDebugViewerRole.Player
	local value = VoiceDebugRoleDerived.rateConnectionQuality(stats)
	local text = VoiceDebugRoleConstants.Text

	local children = {
		Layout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, MainRowPadding),
		}),

		Quality = Roact.createElement(HealthCard, {
			layoutOrder = 1,
			caption = text.ConnectionCaption,
			value = value or text.Unknown,
			severity = value and VoiceDebugRoleConstants.QUALITY_SEVERITY[value],
			subCaption = if isPlayer then text.ConnectionSubCaptionPlayer else text.ConnectionSubCaptionCreator,
		}),
	}

	if isPlayer then
		local incomingStreams = stats.incomingStreams
		local outgoingStreams = stats.outgoingStreams
		local flag = type(outgoingStreams) == "number" and outgoingStreams >= VoiceDebugRoleConstants.MIN_ACTIVE_STREAMS

		children.Hearing = Roact.createElement(HealthCard, {
			layoutOrder = 2,
			caption = text.HearingCaption,
			value = if type(incomingStreams) == "number"
				then string.format(
					if incomingStreams == VoiceDebugRoleConstants.SINGULAR_COUNT then text.HearingValueSingularFormat else text.HearingValueFormat,
					incomingStreams
				)
				else text.Unknown,
			severity = nil,
			subCaption = if type(outgoingStreams) ~= "number"
				then text.Unknown
				elseif flag then text.MicConnected
				else text.NoMicConnected,
		})
	else
		children.RoundTrip = Roact.createElement(HealthCard, {
			layoutOrder = 2,
			caption = text.RoundTripCaption,
			value = formatCardValue(stats.rttMs, VoiceDebugRoleConstants.RTT_DECIMALS), -- inferred equivalent call
			severity = getFieldSeverity("rttMs", stats.rttMs), -- inferred equivalent call
			subCaption = formatCardSubCaption(series.rttMs, text.MillisecondsUnit), -- inferred equivalent call
		})
		children.LossIn = Roact.createElement(HealthCard, {
			layoutOrder = 3,
			caption = text.LossInCaption,
			value = formatCardValue(stats.incomingLossPercent, VoiceDebugRoleConstants.LOSS_DECIMALS), -- inferred equivalent call
			severity = getFieldSeverity("incomingLossPercent", stats.incomingLossPercent), -- inferred equivalent call
			subCaption = formatCardSubCaption(series.incomingLossPercent, text.PercentUnit), -- inferred equivalent call
		})
		children.JitterIn = Roact.createElement(HealthCard, {
			layoutOrder = 4,
			caption = text.JitterInCaption,
			value = formatCardValue(stats.incomingJitterMs, VoiceDebugRoleConstants.JITTER_DECIMALS), -- inferred equivalent call
			severity = getFieldSeverity("incomingJitterMs", stats.incomingJitterMs), -- inferred equivalent call
			subCaption = formatCardSubCaption(series.incomingJitterMs, text.MillisecondsUnit), -- inferred equivalent call
		})
		children.Streams = Roact.createElement(HealthCard, {
			layoutOrder = 5,
			caption = text.StreamsCaption,
			value = string.format(
				text.StreamsValueFormat,
				tostring(stats.incomingStreams or text.Unknown),
				tostring(stats.outgoingStreams or text.Unknown)
			),
			severity = nil,
			subCaption = text.StreamsSubCaption,
		})
	end

	return Roact.createElement("Frame", {
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 56),
		BackgroundTransparency = 1,
	}, children)
end

function MainViewVoiceDebug:renderRoleTipBanner()
	if not ShouldShowVoiceDebugRoleViews() then
		return nil
	end
	if self:getViewerRole() ~= VoiceDebugViewerRole.Player then
		return nil
	end
	local rateConnectionQuality = VoiceDebugRoleDerived.rateConnectionQuality(self.state.stats)
	if rateConnectionQuality == nil or rateConnectionQuality == VoiceDebugRoleConstants.QualityRating.Good then
		return nil
	end
	return Roact.createElement(InfoBanner, {
		layoutOrder = 1,
		text = VoiceDebugRoleConstants.Text.PlayerTip,
		autoHeight = true,
	})
end

local function buildStatRow(object, key: string, stat, layoutOrder: number)
	local entry = VoiceDebugFieldMeta[key]
	local text = entry and entry.label or key

	if GetFFlagVoiceDebugConsoleV2() then
		local unit = entry and entry.unit or ""
		local entry2 = object.state.series[key]
		local flag = entry ~= nil and entry.plottable == true and entry2 ~= nil
		local fieldSeverity = getFieldSeverity(key, stat) -- inferred equivalent call
		local textColor = severityColor(fieldSeverity, Constants.Color.Text) -- inferred equivalent call
		local isWarn = fieldSeverity == "warn" or fieldSeverity == "error"

		local children = {
			Accent = Roact.createElement("Frame", {
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(0, 3, 1, 0),
				BackgroundColor3 = severityColor(fieldSeverity, Constants.Color.WarningYellow), -- inferred equivalent call
				BackgroundTransparency = if isWarn then 0 else 1,
				BorderSizePixel = 0,
			}),

			Label = Roact.createElement("TextLabel", {
				Position = UDim2.new(0, 11, 0, 0),
				Size = UDim2.new(1, -251, 1, 0),
				Text = text,
				Font = Constants.Font.MainWindow,
				TextSize = Constants.DefaultFontSize.MainWindow,
				TextColor3 = Constants.Color.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
			}),

			Value = Roact.createElement("TextLabel", {
				Position = UDim2.new(1, -180, 0, 0),
				Size = UDim2.new(0, 56, 1, 0),
				Text = stat ~= nil and formatNumber(key, stat) or "—", -- inferred equivalent call
				Font = Constants.Font.MainWindowBold,
				TextSize = Constants.DefaultFontSize.MainWindow,
				TextColor3 = textColor,
				TextXAlignment = Enum.TextXAlignment.Right,
				BackgroundTransparency = 1,
			}),

			Unit = Roact.createElement("TextLabel", {
				Position = UDim2.new(1, -116, 0, 0),
				Size = UDim2.new(0, 36, 1, 0),
				Text = unit,
				Font = Constants.Font.MainWindow,
				TextSize = Constants.DefaultFontSize.MainWindow,
				TextColor3 = Constants.Color.BorderGray,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
			}),

			Delta = Roact.createElement("TextLabel", {
				Position = UDim2.new(1, -72, 0, 0),
				Size = UDim2.new(0, 72, 1, 0),
				Text = flag and string.format("peak %.1f", entry2.max) or "—",
				Font = Constants.Font.MainWindow,
				TextSize = Constants.DefaultFontSize.MainWindow,
				TextColor3 = Constants.Color.BorderGray,
				TextXAlignment = Enum.TextXAlignment.Right,
				BackgroundTransparency = 1,
			}),
		}

		if flag then
			children.SparklineButton = Roact.createElement("TextButton", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(1, -240, 0.5, 0),
				Size = UDim2.new(0, 52, 0, 13),
				Text = "",
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				[Roact.Event.Activated] = function()
					object:onGraphRowClicked(key)
				end,
			}, {
				Sparkline = Roact.createElement(Sparkline, {
					dataSet = entry2.dataSet,
					getY = getY,
					minY = entry2.min,
					maxY = entry2.max,
					color = isWarn and Constants.Color.WarningYellow or Constants.Color.HighlightBlue,
					size = UDim2.new(1, 0, 1, 0),
				}),
			})
		end

		return Roact.createElement("Frame", {
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
		}, children)
	end

	local text2 = string.format("%s: %s", text, formatValue(key, stat))
	return Roact.createElement("TextLabel", {
		LayoutOrder = layoutOrder,
		Size = UDim2.new(1, 0, 0, 20),
		Text = text2,
		TextColor3 = Constants.Color.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
	})
end

local function buildGraphElement(props, p, key: string, layoutOrder: number)
	return Roact.createElement(LineGraph, {
		pos = UDim2.new(0, 0, 0, MainRowPadding),
		size = UDim2.new(1, -32, 0, LineGraphHeight),
		layoutOrder = layoutOrder,
		graphData = props.dataSet,
		minY = props.min,
		maxY = props.max,

		getX = getX,
		getY = getY,
		axisLabelX = "Time",

		axisLabelY = p.label,

		stringFormatX = convertTimeStamp,
		stringFormatY = makeStringFormatY(key), -- inferred equivalent call
	})
end

function MainViewVoiceDebug:renderStatLabels(items)
	local children = {}
	local layoutOrder = 0
	local sum = 0

	local function addRow(key: string) -- 5 equivalent calls inferred from this helper
		layoutOrder += 1
		sum += 20
		children[key] = buildStatRow(self, key, self.state.stats[key], layoutOrder)
	end

	local function insertGraph(key: string, value) -- 2 equivalent calls inferred from this helper
		local props = self.state.series[key]
		if not props then
			return
		end
		layoutOrder += 1
		sum += LineGraphHeight + MainRowPadding
		children["__graph_" .. key] = buildGraphElement(props, value, key, layoutOrder)
	end

	if GetFFlagVoiceDebugConsoleV2() then
		local dict = {}
		for _, text in texts do
			dict[text] = {}
		end
		local list = {}
		for _, item in items do
			local entry = VoiceDebugFieldMeta[item]
			local group = entry and entry.group
			if group and dict[group] then
				table.insert(dict[group], item)
			else
				table.insert(list, item)
			end
		end

		for _, text in texts do
			local entry = dict[text]
			if #entry > 0 then
				layoutOrder += 1
				sum += 18
				children["__group_header_" .. text] = Roact.createElement("TextLabel", {
					LayoutOrder = layoutOrder,
					Size = UDim2.new(1, 0, 0, 18),
					Text = text,
					Font = Constants.Font.MainWindowHeader,
					TextSize = Constants.DefaultFontSize.MainWindowHeader,
					TextColor3 = Constants.Color.BorderGray,
					TextXAlignment = Enum.TextXAlignment.Left,
					BackgroundTransparency = 1,
				})
				for _, v in entry do
					addRow(v) -- inferred equivalent call
				end

				local entry2 = self.state.selectedGraphKeyByGroup[text]
				local v = entry2 and VoiceDebugFieldMeta[entry2]
				if v and v.plottable then
					insertGraph(entry2, v) -- inferred equivalent call
				end
			end
		end
		for _, item in list do
			addRow(item) -- inferred equivalent call

			local entry = VoiceDebugFieldMeta[item]
			if entry and entry.plottable and self.state.selectedGraphKeyByGroup[item] == item then
				insertGraph(item, entry) -- inferred equivalent call
			end
		end
	else
		for _, item in items do
			addRow(item) -- inferred equivalent call
		end
	end

	if self:isRoleView() then
		for k in self.state.stats do
			if not children[k] and VoiceDebugRoleAccess.canSeeStat(self:getViewerRole(), k) then
				addRow(k) -- inferred equivalent call
			end
		end
	else
		local fFlagVoiceDebugConsoleV2 = GetFFlagVoiceDebugConsoleV2()
		for k in self.state.stats do
			if not children[k] and (fFlagVoiceDebugConsoleV2 or not set2[k]) then
				addRow(k) -- inferred equivalent call
			end
		end
	end

	return children, sum
end

function MainViewVoiceDebug:renderGraphs(items)
	local children = {}
	local layoutOrder = 0

	if GetFFlagVoiceDebugConsoleV2() then
		return children, layoutOrder
	end

	for _, item in items do
		local entry = VoiceDebugFieldMeta[item]
		local entry2 = self.state.series[item]
		if entry and entry.plottable and entry2 then
			layoutOrder += 1
			children[item] = Roact.createElement(LineGraph, {
				pos = UDim2.new(),
				size = UDim2.new(1, -32, 0, LineGraphHeight),
				layoutOrder = layoutOrder,
				graphData = entry2.dataSet,
				minY = entry2.min,
				maxY = entry2.max,

				getX = getX,
				getY = getY,
				axisLabelX = "Time",

				axisLabelY = entry.label,

				stringFormatX = convertTimeStamp,
				stringFormatY = makeStringFormatY(item), -- inferred equivalent call
			})
		end
	end

	return children, layoutOrder
end

function MainViewVoiceDebug:render()
	local size = self.props.size
	local formFactor = self.props.formFactor
	local tabList = self.props.tabList

	local roleView = self:isRoleView()
	local viewerRole = if roleView then self:getViewerRole() else nil
	local flag = size.X.Offset >= VoiceDebugRoleConstants.ROLE_SWITCHER_INLINE_MIN_WINDOW_WIDTH

	local items
	if roleView then
		items = VoiceDebugRoleAccess.filterStatKeys(viewerRole, clone)
	else
		items = GetFFlagVoiceDebugConsoleV2() and clone or VoiceDebugFieldDisplayOrder
	end

	local statLabels, yOffset = self:renderStatLabels(items)
	local graphs, layoutOrder = self:renderGraphs(items)

	local yOffset2 = layoutOrder * LineGraphHeight + math.max(0, layoutOrder - 1) * MainRowPadding
	local utilTabHeight = self.state.utilTabHeight

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundTransparency = 1,
		LayoutOrder = 3,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Padding = UDim.new(0, MainRowPadding),
		}),

		FramePadding = Roact.createElement("UIPadding", { PaddingLeft = UDim.new(0, 16) }),

		UtilAndTab = Roact.createElement(UtilAndTab, {
			windowWidth = size.X.Offset,
			formFactor = formFactor,
			tabList = tabList,
			layoutOrder = 1,
			refForParent = self.utilRef,
			onHeightChanged = self.onUtilTabHeightChanged,
			hideSearch = true,

			extraContent = GetFFlagVoiceDebugConsoleV2() and Roact.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.new(0, 0, 1, 0),
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(
					1,
					if formFactor == Constants.FormFactor.Small then -24 else -20,
					0.5,
					0
				),
			}, {
				Layout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 8),
				}),
				RoleSwitcher =
					if flag then self:renderRoleSwitcher(VoiceDebugRoleConstants.ROLE_SWITCHER_LAYOUT_ORDER) else nil,
				VoiceSourceToggle = GetFFlagVoiceDebugConsoleV2() and Roact.createElement(VoiceSourceToggle, {
					source = self.state.source,
					onSourceChanged = self.onSourceChanged,
					layoutOrder = 1,
				}) or nil,
				FreezeToggle = Roact.createElement(FreezeToggle, {
					frozen = self.state.frozen,
					onToggle = self.onFreezeToggled,
					layoutOrder = 2,
				}),
			}) or nil,
		}),

		Content = Roact.createElement("ScrollingFrame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 1, -utilTabHeight),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 5,
		}, GetFFlagVoiceDebugConsoleV2() and {
			UIListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, MainRowPadding),
			}),
			ContentPadding = Roact.createElement("UIPadding", { PaddingRight = UDim.new(0, 24) }),

			RoleSwitcherRow = if flag then nil else self:renderRoleSwitcher(0),

			MetricsSection = Roact.createElement(CollapsibleSection, {
				title = "Metrics",
				headerNote = string.format(
					"Data may lag up to %ds",
					self.props.VoiceDebugData.PARTY_STATS_POLL_INTERVAL_SECONDS
				),
				layoutOrder = 1,
			}, {
				HealthStrip = if roleView then self:renderRoleHealthStrip() else self:renderHealthStrip(),

				TipBanner = if roleView then self:renderRoleTipBanner() else nil,

				StatsContainer = if roleView and viewerRole == VoiceDebugViewerRole.Player
					then nil
					else Roact.createElement("Frame", {
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 0, yOffset),
						BackgroundTransparency = 1,
					}, {
						UIListLayout = Roact.createElement("UIListLayout", {
							SortOrder = Enum.SortOrder.LayoutOrder,
						}),

						Labels = Roact.createFragment(statLabels),
					}),
			}),

			ConnectivityContainer = if roleView
				then Roact.createElement(VoiceDebugRoleConnectivity, {
					connectivity = self.state.connectivity,
					viewerRole = viewerRole,
					layoutOrder = 2,
				})
				else Roact.createElement(MainViewConnectivityPanel, {
					connectivity = self.state.connectivity,
					layoutOrder = 2,
				}),

			SubscriptionsContainer = if roleView
				then Roact.createElement(VoiceDebugRoleSubscriptions, {
					subscriptions = self.state.subscriptions,
					viewerRole = viewerRole,
					layoutOrder = 3,
				})
				else Roact.createElement(MainViewSubscriptionsPanel, {
					subscriptions = self.state.subscriptions,
					layoutOrder = 3,
				}),

			RemoteOperationsContainer = if roleView
				then Roact.createElement(VoiceDebugRoleMessageLog, {
					remoteOperations = self.state.remoteOperations,
					viewerRole = viewerRole,
					layoutOrder = 4,
				})
				else Roact.createElement(MainViewRemoteOperationsPanel, {
					remoteOperations = self.state.remoteOperations,
					layoutOrder = 4,
				}),

			ClientOperationQueueContainer = if roleView
				then Roact.createElement(VoiceDebugRoleClientActivity, {
					remoteOperations = self.state.remoteOperations,
					viewerRole = viewerRole,
					layoutOrder = 5,
				})
				else Roact.createElement(MainViewClientOperationQueuePanel, {
					remoteOperations = self.state.remoteOperations,
					layoutOrder = 5,
				}),

			BottomSpacer = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 16),
				LayoutOrder = 6,
				BackgroundTransparency = 1,
			}),
		} or {
			UIListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, MainRowPadding),
			}),

			ContentPadding = Roact.createElement("UIPadding", { PaddingRight = UDim.new(0, 24) }),

			StatsContainer = Roact.createElement("Frame", {
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, yOffset),
				BackgroundTransparency = 1,
			}, {
				UIListLayout = Roact.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),

				Labels = Roact.createFragment(statLabels),
			}),

			GraphsContainer = Roact.createElement("Frame", {
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, yOffset2),
				BackgroundTransparency = 1,
			}, {
				UIListLayout = Roact.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, MainRowPadding),
				}),

				Graphs = Roact.createFragment(graphs),
			}),

			ConnectivityContainer = Roact.createElement(MainViewConnectivityPanel, {
				connectivity = self.state.connectivity,
				layoutOrder = 3,
			}),
		}),
	})
end

return DataConsumer(MainViewVoiceDebug, "VoiceDebugData")