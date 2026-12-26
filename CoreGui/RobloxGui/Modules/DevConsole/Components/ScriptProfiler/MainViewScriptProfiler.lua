local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local ScriptProfilerService = game:GetService("ScriptProfilerService")
local Players = game:GetService("Players")

local Immutable = require(script.Parent.Parent.Parent.Immutable)

local Components = script.Parent.Parent.Parent.Components
local UtilAndTab = require(Components.UtilAndTab)
local BoxButton = require(Components.BoxButton)
local DropDown = require(Components.DropDown)
local ProfilerView = require(script.Parent.ProfilerView)
local ProfilerFunctionsView = require(script.Parent.ProfilerFunctionsView)
local ProfilerDataFormatV2 = require(script.Parent.ProfilerDataFormatV2)
local ProfilerExportView = require(script.Parent.ProfilerExportView)
local MobileSettingsView = require(script.Parent.MobileSettingsView)

local ProfilerUtil = require(script.Parent.ProfilerUtil)
local getPluginFlag = ProfilerUtil.getPluginFlag
local getDurations = ProfilerUtil.getDurations
local formatFrequency = ProfilerUtil.formatFrequency

local Actions = script.Parent.Parent.Parent.Actions
local SetScriptProfilerState = require(Actions.SetScriptProfilerState)
local SetIsProfiling = require(script.Parent.Actions.SetIsProfiling)
local SetData = require(script.Parent.Actions.SetData)
local SetThreads = require(script.Parent.Actions.SetThreads)
local SetTimerState = require(script.Parent.Actions.SetTimerState)
local ClearStateForNewProfilingSession = require(script.Parent.Actions.ClearStateForNewProfilingSession)
local SetAverage = require(script.Parent.Actions.SetAverage)
local SetFrequency = require(script.Parent.Actions.SetFrequency)
local SetDataView = require(script.Parent.Actions.SetDataView)
local SetLiveUpdate = require(script.Parent.Actions.SetLiveUpdate)
local SetShowPlugins = require(script.Parent.Actions.SetShowPlugins)
local SetShowGC = require(script.Parent.Actions.SetShowGC)
local SetSearchData = require(script.Parent.Actions.SetSearchData)

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainRowPadding = Constants.GeneralFormatting.MainRowPadding
local SmallFrameHeight = Constants.UtilityBarFormatting.SmallFrameHeight

local MainWindowHeader = Constants.Font.MainWindowHeader
local mainWindowHeader = Constants.DefaultFontSize.MainWindowHeader
local Text = Constants.Color.Text
local UnselectedGray = Constants.Color.UnselectedGray

local MainViewScriptProfiler = Roact.PureComponent:extend("MainViewScriptProfiler")

local defineFastFlag = game:DefineFastFlag("ScriptProfilerShowPlugins2", false)

local defineFastInt = game:DefineFastInt("ScriptProfilerLiveUpdateIntervalMS", 1000)

local dropDownList = { "Callgraph", "Functions" }

local function annotateSearchFilterNodes(data, result, dict, key: number, nodeId: number, flag: boolean) -- 1 equivalent call inferred from this helper
	local node = data.Nodes[nodeId]

	if not node.Children then
		dict[nodeId] = key > 0 and result[key] or flag
		return key > 0 and result[key]
	end

	local children = node.Children

	local v = false

	if key > 0 and result[key] then
		v = true

		dict[nodeId] = true

		for k, child in pairs(children) do
			dict[child] = true

			annotateSearchFilterNodes(data, result, dict, k, child, true)
		end
	else
		for k, child in pairs(children) do
			local result2 = annotateSearchFilterNodes(data, result, dict, k, child, flag)

			v = v or result2
		end

		if v or flag then
			dict[nodeId] = true
		end
	end

	return v
end

local function generateSearchFilters(p, pattern: string)
	if pattern == "" then
		return nil, nil
	end

	local data = p.data
	if not data then
		return nil, nil
	end

	local result = table.create(#data.Functions, false)

	for k, v in data.Functions do
		local name = ProfilerUtil.getName(data, v)

		if name and string.find(name, pattern, 1, true) then
			result[k] = true
		end
	end

	local list = table.create(#data.Nodes, false)

	for _, category in data.Categories do
		annotateSearchFilterNodes(data, result, list, 0, category.NodeId, false) -- inferred equivalent call
	end

	for k, v in data.Functions do
		if result[k] == true then
			continue
		end
		if not ProfilerUtil.getName(data, v) then
			local sourceName = ProfilerUtil.getSourceName(data, v)
			if sourceName and string.find(sourceName, pattern, 1, true) then
				result[k] = true
			end
		end
	end

	return result, list
end

local function generatePluginDurationOffsets(gcNodeOffsets, data)
	if data then
		assert(data.Version == 2)

		local sums = table.create(#data.Categories, 0)
		local sums2 = table.create(#data.Categories, 0)

		local total = 0
		local sum = 0
		for k, category in data.Categories do
			local node = data.Nodes[category.NodeId]

			local sum2 = 0
			local sum3 = 0

			local children = node.Children
			if children then
				for k2, child in pairs(children) do
					local _ = data.Functions[k2]

					if getPluginFlag(data, data.Functions[k2]) then
						sum2 += getDurations(data, child)

						if #gcNodeOffsets > 0 then
							sum3 += gcNodeOffsets[child]
						end
					end
				end
			end

			sums[k] = sum2
			sums2[k] = sum3
			total += sum2
			sum += sum3
		end

		sums.Total = total
		sums2.Total = total
		return sums, sums2
	end

	return {}, {}
end

local function getGCOverhead(dict, gcOverheadsByNodeId, data, nodeId, gcFuncId)
	local node = data.Nodes[nodeId]
	local gcOverhead = 0

	if node.Children then
		for k, child in pairs(node.Children) do
			local gcOverhead2
			if k == gcFuncId then
				gcOverhead2 = data.Nodes[child].TotalDuration
			else
				gcOverhead2 = getGCOverhead(dict, gcOverheadsByNodeId, data, child, gcFuncId)
			end

			dict[k] += gcOverhead2
			gcOverheadsByNodeId[child] = gcOverhead2
			gcOverhead += gcOverhead2
		end
	end

	return gcOverhead
end

local function generateGCOverheadOffsets(data)
	if data and data.GCFuncId then
		local gcFuncId = data.GCFuncId

		local list = table.create(#data.Functions, 0)
		local gcOverheadsByNodeId = table.create(#data.Nodes, 0)

		local total = 0

		for _, category in data.Categories do
			local nodeId = category.NodeId

			local gcOverhead = getGCOverhead(list, gcOverheadsByNodeId, data, nodeId, gcFuncId)
			total += gcOverhead

			gcOverheadsByNodeId[nodeId] = gcOverhead
		end

		gcOverheadsByNodeId.Total = total

		return list, gcOverheadsByNodeId
	end

	return {}, {}
end

function MainViewScriptProfiler:getActiveState()
	return self.props.isClientView, if self.props.isClientView then self.props.client else self.props.server
end

function MainViewScriptProfiler:getState(flag)
	return if flag then self.props.client else self.props.server
end

function MainViewScriptProfiler:UpdateState(flag, p)
	if flag then
		self.props.dispatchSetScriptProfilerState(nil, nil, p, nil)
	else
		self.props.dispatchSetScriptProfilerState(nil, nil, nil, p)
	end
end

local function OnNewProfilingData(state, state2, serializedData: string?)
	state.serializedData = serializedData
	state.data = ScriptProfilerService:DeserializeJSON(serializedData)

	state.gcFunctionOffsets, state.gcNodeOffsets = generateGCOverheadOffsets(state.data)

	if defineFastFlag then
		state.pluginOffsets, state.pluginGCOffsets = generatePluginDurationOffsets(state.gcNodeOffsets, state.data)
	end

	local count = if state.data then #state.data.Nodes else 0
	local len = if state2.data then #state2.data.Nodes else 0
	local expandedNodes = table.create(count, false)
	local stateExpandedNodes = state2.expandedNodes
	table.move(stateExpandedNodes, 1, len, 1, expandedNodes)
	state.expandedNodes = expandedNodes
end

function MainViewScriptProfiler:init()
	local function StartScriptProfiling(activeState, p) -- 1 equivalent call inferred from this helper
		if activeState then
			ScriptProfilerService:ClientStart(Players.LocalPlayer, p.frequency)
		else
			ScriptProfilerService:ServerStart(p.frequency)
		end
	end

	local function StopScriptProfiling(activeState) -- 2 equivalent calls inferred from this helper
		if activeState then
			ScriptProfilerService:ClientStop(Players.LocalPlayer)
		else
			ScriptProfilerService:ServerStop()
		end
		return nil
	end

	local function RequestNewData(flag) -- 3 equivalent calls inferred from this helper
		if flag then
			ScriptProfilerService:ClientRequestData(Players.LocalPlayer)
		else
			ScriptProfilerService:ServerRequestData()
		end
	end

	local function StopTimedProfiling(activeState) -- 1 equivalent call inferred from this helper
		local state = self:getState(activeState)

		if state.isProfiling then
			StopScriptProfiling(activeState) -- inferred equivalent call

			self.props.dispatchSetIsProfiling(activeState, false)
			RequestNewData(activeState) -- inferred equivalent call
		end
	end

	function self.onUtilTabHeightChanged(utilTabHeight)
		self:setState({ utilTabHeight = utilTabHeight })
	end

	local function UpdateTimedProfilingTimer(activeState)
		while task.wait(0.5) do
			local state = self:getState(activeState)
			local timedProfilingCountdown = state.timedProfilingCountdown

			if timedProfilingCountdown <= 0 then
				break
			end

			self.props.dispatchSetTimer(activeState, { timedProfilingCountdown = timedProfilingCountdown - 0.5 })
		end
	end

	local function LiveUpdate(p)
		while task.wait(defineFastInt / 1000) do
			local state = self:getState(p)

			if state.liveUpdate then
				RequestNewData(p) -- inferred equivalent call
			end
		end
	end

	function self.onBeginProfile()
		local activeState, v = self:getActiveState()
		StartScriptProfiling(activeState, v) -- inferred equivalent call

		self.props.dispatchSetIsProfiling(activeState, true)
		self.props.dispatchClearStateForNewSession(activeState)

		local v2 = {}

		if v.timedProfilingDuration > 0 then
			self.props.dispatchSetTimer(activeState, { timedProfilingCountdown = v.timedProfilingDuration })

			v2.timedProfilingThread = task.delay(v.timedProfilingDuration, function()
				StopTimedProfiling(activeState) -- inferred equivalent call
			end)

			v2.timedProfilingTimerThread = task.spawn(function()
				UpdateTimedProfilingTimer(activeState)
			end)
		end

		v2.liveUpdateThread = task.spawn(LiveUpdate, activeState)

		self.props.dispatchSetThreads(activeState, v2)
	end

	function self.onEndProfile()
		local activeState, v = self:getActiveState()
		StopScriptProfiling(activeState) -- inferred equivalent call

		local v2 = {}

		if v.timedProfilingThread then
			task.cancel(v.timedProfilingThread)
			v2.timedProfilingThread = nil
		end

		if v.timedProfilingTimerThread then
			task.cancel(v.timedProfilingTimerThread)
			v2.timedProfilingTimerThread = nil
		end

		if v.liveUpdateThread then
			task.cancel(v.liveUpdateThread)
			v2.liveUpdateThread = nil
		end

		self.props.dispatchSetThreads(activeState, {})
		self.props.dispatchSetIsProfiling(activeState, false)
		RequestNewData(activeState) -- inferred equivalent call
	end

	function self.toggleTimedProfiling()
		local activeState, v = self:getActiveState()

		local timedProfilingDuration = v.timedProfilingDuration

		local timedProfilingDuration2
		if timedProfilingDuration == 0 then
			timedProfilingDuration2 = 60
		elseif timedProfilingDuration == 60 then
			timedProfilingDuration2 = 300
		elseif timedProfilingDuration == 300 then
			timedProfilingDuration2 = 600
		else
			timedProfilingDuration2 = 0
		end

		self.props.dispatchSetTimer(activeState, { timedProfilingDuration = timedProfilingDuration2 })
	end

	function self.toggleAverage()
		local activeState, v = self:getActiveState()

		local average = v.average

		local v2
		if average == 0 then
			v2 = 1
		elseif average == 1 then
			v2 = 60
		elseif average == 60 then
			v2 = 300
		elseif average == 300 then
			v2 = 600
		else
			v2 = 0
		end

		self.props.dispatchSetAverage(activeState, v2)
	end

	function self.toggleUnits()
		self.props.dispatchSetScriptProfilerState(nil, not self.props.usePercentages, nil, nil)
	end

	function self.toggleFrequency()
		local activeState, v = self:getActiveState()

		local v2 = if v.frequency == 1000 then 10000 else 1000

		self.props.dispatchSetFrequency(activeState, v2)
	end

	function self.onClientButton()
		self.props.dispatchSetScriptProfilerState(true)
	end

	function self.onServerButton()
		self.props.dispatchSetScriptProfilerState(false)
	end

	function self.dataViewDropDownCallback(p)
		local activeState, v = self:getActiveState()

		local isFunctionsView = v.isFunctionsView

		if p == 1 then
			isFunctionsView = false
		elseif p == 2 then
			isFunctionsView = true
		end

		self.props.dispatchSetDataView(activeState, isFunctionsView)
	end

	function self.onCheckboxChanged(kind: string, p)
		local isClientView = self.props.isClientView

		if kind == "Live" then
			self.props.dispatchSetLiveUpdate(isClientView, p)
		elseif kind == "Plugins" then
			self.props.dispatchSetShowPlugins(isClientView, p)
		elseif kind == "GC" then
			self.props.dispatchSetShowGC(isClientView, p)
		end
	end

	function self.onSearchTermChanged(searchTerm)
		local activeState, v = self:getActiveState()

		local searchFilterFlat, searchFilterGraph = generateSearchFilters(v, searchTerm)

		self.props.dispatchSetSearchData(activeState, {
			searchTerm = searchTerm,
			searchFilterFlat = searchFilterFlat or {},
			searchFilterGraph = searchFilterGraph or {},
		})
	end

	self.utilRef = Roact.createRef()

	self.state = { utilTabHeight = 0 }
end

function MainViewScriptProfiler:didMount()
	local size = self.utilRef.current.Size
	self:setState({ utilTabHeight = size.Y.Offset })

	self.scriptProfilerConnection = ScriptProfilerService.OnNewData:Connect(function(p, serializedData)
		local flag = p ~= nil

		local state = self:getState(flag)
		local state2 = {}

		OnNewProfilingData(state2, state, serializedData)

		self.props.dispatchSetData(flag, state2)
	end)
end

function MainViewScriptProfiler:willUnmount()
	self.scriptProfilerConnection:Disconnect()
	self.scriptProfilerConnection = nil
end

function MainViewScriptProfiler:didUpdate()
	local size = self.utilRef.current.Size
	if size.Y.Offset ~= self.state.utilTabHeight then
		self:setState({ utilTabHeight = size.Y.Offset })
	end
end

local function formatTimer(p: number?) -- 2 equivalent calls inferred from this helper
	local formattedTimer = ProfilerUtil.formatTimer(p)

	if formattedTimer ~= "" then
		return ": " .. formattedTimer
	end

	return formattedTimer
end

function MainViewScriptProfiler:renderUtilButtons(data, isSmall, isSmall2)
	local isProfiling = data.isProfiling

	local children = {}

	table.insert(
		children,
		Roact.createElement(BoxButton, {
			text = isProfiling and "Stop" or "Start",
			onClicked = isProfiling and self.onEndProfile or self.onBeginProfile,
		})
	)

	if not isSmall2 then
		table.insert(
			children,
			Roact.createElement(BoxButton, {
				text = self.props.usePercentages and "Unit: %" or "Unit: ms",
				onClicked = self.toggleUnits,
			})
		)
	end

	if not isSmall2 then
		table.insert(
			children,
			Roact.createElement("TextButton", {
				Text = "Freq: " .. formatFrequency(data.frequency),
				TextSize = mainWindowHeader,
				TextColor3 = Text,
				Font = MainWindowHeader,
				AutoButtonColor = true,
				BackgroundColor3 = if isProfiling then Constants.Color.InactiveBox else UnselectedGray,
				BackgroundTransparency = 0,

				[Roact.Event.Activated] = function()
					if not isProfiling then
						self.toggleFrequency()
					end
				end,
			})
		)
	end

	if not isSmall2 then
		table.insert(
			children,
			Roact.createElement("TextButton", {
				Text = "Time"
					.. formatTimer(if isProfiling then data.timedProfilingCountdown else data.timedProfilingDuration), -- inferred equivalent call
				TextSize = mainWindowHeader,
				TextColor3 = Text,
				Font = MainWindowHeader,
				AutoButtonColor = true,
				BackgroundColor3 = if isProfiling then Constants.Color.InactiveBox else UnselectedGray,
				BackgroundTransparency = 0,

				[Roact.Event.Activated] = function()
					if not isProfiling then
						self.toggleTimedProfiling()
					end
				end,
			})
		)
	end

	if not isSmall2 then
		table.insert(
			children,
			Roact.createElement("TextButton", {
				Text = "Average" .. formatTimer(data.average), -- inferred equivalent call
				TextSize = mainWindowHeader,
				TextColor3 = Text,
				Font = MainWindowHeader,
				AutoButtonColor = true,
				BackgroundColor3 = if isProfiling then Constants.Color.InactiveBox else UnselectedGray,
				BackgroundTransparency = 0,

				[Roact.Event.Activated] = function()
					if not isProfiling then
						self.toggleAverage()
					end
				end,
			})
		)
	end

	if not isSmall2 then
		table.insert(
			children,
			Roact.createElement(BoxButton, {
				text = "Export",
				onClicked = self.props.dispatchStartExport,
			})
		)
	end

	if not isSmall2 then
		table.insert(
			children,
			Roact.createElement(DropDown, {
				buttonSize = UDim2.new(0, 100, 0, SmallFrameHeight),
				dropDownList = dropDownList,
				selectedIndex = if data.isFunctionsView then 2 else 1,
				onSelection = self.dataViewDropDownCallback,
			})
		)
	end

	if isSmall then
		table.insert(
			children,
			Roact.createElement(BoxButton, {
				text = "More...",
				onClicked = function()
					self.props.dispatchShowMobileSettings()
				end,
			})
		)
	end

	return children
end

function MainViewScriptProfiler:renderUtilAndTab(p, children)
	local size = self.props.size
	local formFactor = self.props.formFactor
	local tabList = self.props.tabList

	return Roact.createElement(
		UtilAndTab,
		Immutable.JoinDictionaries({
			windowWidth = size.X.Offset,
			formFactor = formFactor,
			tabList = tabList,
			layoutOrder = 1,

			refForParent = self.utilRef,
			onHeightChanged = self.onUtilTabHeightChanged,
		}, p),
		children
	)
end

function MainViewScriptProfiler:renderExportView()
	local size = self.props.size
	local utilTabHeight = self.state.utilTabHeight

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundColor3 = Constants.Color.BaseGray,
		BackgroundTransparency = 1,
		LayoutOrder = 3,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			Padding = UDim.new(0, MainRowPadding),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		UtilAndTab = self:renderUtilAndTab({}, {
			Roact.createElement(BoxButton, {
				text = "Exit",
				onClicked = self.props.dispatchFinishedExporting,
			}),
		}),

		ExportView = Roact.createElement(ProfilerExportView, {
			size = UDim2.new(1, 0, 1, -utilTabHeight),
		}),
	})
end

function MainViewScriptProfiler:renderMobileSettingsUI()
	local size = self.props.size
	local utilTabHeight = self.state.utilTabHeight

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundColor3 = Constants.Color.BaseGray,
		BackgroundTransparency = 1,
		LayoutOrder = 3,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			Padding = UDim.new(0, MainRowPadding),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		UtilAndTab = self:renderUtilAndTab({}, {
			Roact.createElement(BoxButton, {
				text = "Export",
				onClicked = self.props.dispatchStartExport,
			}),

			Roact.createElement(BoxButton, {
				text = "Exit",
				onClicked = self.props.dispatchHideMobileSettings,
			}),
		}),

		MobileSettingsView = Roact.createElement(MobileSettingsView, {
			size = UDim2.new(1, 0, 1, -utilTabHeight),
		}),
	})
end

function MainViewScriptProfiler:renderProfilerView(isClientView, object, utilButtons, orderedCheckboxState)
	local isProfiling = object.isProfiling
	local data = object.data
	local usePercentages = self.props.usePercentages
	local isFunctionsView = object.isFunctionsView
	local rootNode = object.rootNode
	local rootNodeName = object.rootNodeName
	local rootFunc = object.rootFunc

	local size = self.props.size
	local utilTabHeight = self.state.utilTabHeight

	local sessionLength
	if data and data.SessionStartTime and data.SessionEndTime then
		sessionLength = data.SessionEndTime - data.SessionStartTime
	end

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundColor3 = Constants.Color.BaseGray,
		BackgroundTransparency = 1,
		LayoutOrder = 3,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			Padding = UDim.new(0, MainRowPadding),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		UtilAndTab = self:renderUtilAndTab({
			isClientView = isClientView,
			onClientButton = self.onClientButton,
			onServerButton = self.onServerButton,

			orderedCheckboxState = orderedCheckboxState,
			onCheckboxChanged = self.onCheckboxChanged,

			onSearchTermChanged = self.onSearchTermChanged,
			searchTerm = object.searchTerm,
		}, utilButtons),
		ProfilerView = Roact.createElement(if isFunctionsView then ProfilerFunctionsView else ProfilerView, {
			size = UDim2.new(1, 0, 1, -utilTabHeight),
			searchFilter = if isFunctionsView then object.searchFilterFlat else object.searchFilterGraph,
			layoutOrder = 2,
			data = data,
			profiling = isProfiling,
			showAsPercentages = usePercentages,
			sessionLength = sessionLength,
			rootNode = rootNode,
			rootFunc = rootFunc,
			rootNodeName = rootNodeName,
			average = object.average,
			showPlugins = object.showPlugins or not defineFastFlag,
			pluginOffsets = object.pluginOffsets,
			showGC = object.showGC,
			gcFunctionOffsets = object.gcFunctionOffsets,
			gcNodeOffsets = object.gcNodeOffsets,
			pluginGCOffsets = object.pluginGCOffsets,
			expandedNodes = if isFunctionsView then nil else object.expandedNodes,
		}),
	})
end

function MainViewScriptProfiler:render()
	if self.props.isExporting then
		return self:renderExportView()
	end

	if self.props.isShowingMobileSettings then
		return self:renderMobileSettingsUI()
	end

	local formFactor = self.props.formFactor

	local activeState, v = self:getActiveState()

	local orderedCheckboxState = {}
	local i = 1

	local isSmall = formFactor == Constants.FormFactor.Small

	if not isSmall then
		orderedCheckboxState[1] = { name = "Live", state = v.liveUpdate }

		if defineFastFlag then
			i += 1
			orderedCheckboxState[i] = { name = "Plugins", state = v.showPlugins }
		end

		i += 1
		orderedCheckboxState[i] = { name = "GC", state = v.showGC }
	end

	local utilButtons = self:renderUtilButtons(v, isSmall, isSmall)

	return self:renderProfilerView(activeState, v, utilButtons, orderedCheckboxState)
end

local function mapStateToProps(props, _)
	return {
		isClientView = props.ScriptProfiler.isClientView,
		usePercentages = props.ScriptProfiler.usePercentages,
		isExporting = props.ScriptProfiler.isExporting,
		isShowingMobileSettings = props.ScriptProfiler.isShowingMobileSettings,

		client = props.ScriptProfiler.client,
		server = props.ScriptProfiler.server,
	}
end

local function mapDispatchToProps(callback)
	return {
		dispatchSetScriptProfilerState = function(p, p2, value, p3)
			callback(SetScriptProfilerState(p, p2, value, p3))
		end,

		dispatchSetIsProfiling = function(activeState, p)
			callback(SetIsProfiling(activeState, p))
		end,

		dispatchSetData = function(p, state)
			callback(SetData(p, state))
		end,

		dispatchSetThreads = function(activeState, p)
			callback(SetThreads(activeState, p))
		end,

		dispatchSetTimer = function(activeState, p)
			callback(SetTimerState(activeState, p))
		end,

		dispatchClearStateForNewSession = function(activeState)
			callback(ClearStateForNewProfilingSession(activeState))
		end,

		dispatchSetAverage = function(activeState, p)
			callback(SetAverage(activeState, p))
		end,

		dispatchSetFrequency = function(activeState, p)
			callback(SetFrequency(activeState, p))
		end,

		dispatchSetDataView = function(activeState, isFunctionsView)
			callback(SetDataView(activeState, isFunctionsView))
		end,

		dispatchSetLiveUpdate = function(isClientView, p)
			callback(SetLiveUpdate(isClientView, p))
		end,

		dispatchSetShowPlugins = function(isClientView, p)
			callback(SetShowPlugins(isClientView, p))
		end,

		dispatchSetShowGC = function(isClientView, p)
			callback(SetShowGC(isClientView, p))
		end,

		dispatchSetSearchData = function(activeState, p)
			callback(SetSearchData(activeState, p))
		end,

		dispatchStartExport = function()
			callback(SetScriptProfilerState(nil, nil, nil, nil, true))
		end,

		dispatchFinishedExporting = function()
			callback(SetScriptProfilerState(nil, nil, nil, nil, false))
		end,

		dispatchShowMobileSettings = function()
			callback(SetScriptProfilerState(nil, nil, nil, nil, nil, true))
		end,

		dispatchHideMobileSettings = function()
			callback(SetScriptProfilerState(nil, nil, nil, nil, nil, false))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(MainViewScriptProfiler)