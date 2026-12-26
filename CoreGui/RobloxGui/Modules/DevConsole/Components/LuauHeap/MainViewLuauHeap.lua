local CorePackages = game:GetService("CorePackages")
local ScriptContext = game:GetService("ScriptContext")
local HttpService = game:GetService("HttpService")
local HeapProfilerService = game:GetService("HeapProfilerService")
local Players = game:GetService("Players")

local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)
local Roact = require(CorePackages.Packages.Roact)
local React = require(CorePackages.Packages.React)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local memoize = AppCommonLib.memoize

local Components = script.Parent.Parent.Parent.Components
local DataConsumer = require(Components.DataConsumer)
local UtilAndTab = require(Components.UtilAndTab)
local BoxButton = require(Components.BoxButton)
local LuauHeapView = require(script.Parent.LuauHeapView)
local LuauHeapTypes = require(script.Parent.LuauHeapTypes)
local getLuauHeapSnapshot = require(script.Parent.getLuauHeapSnapshot)
local Foundation = require(CorePackages.Packages.Foundation)
local ReactFocusNavigation = require(CorePackages.Packages.ReactFocusNavigation)
local FocusNavigationUtils = require(CorePackages.Workspace.Packages.FocusNavigationUtils)
local FFlagLuauHeapProfilerFoundationUI = require(script.Parent.FFlagLuauHeapProfilerFoundationUI)

local Actions = script.Parent.Parent.Parent.Actions
local SetLuauHeapState = require(Actions.SetLuauHeapState)
local SetLuauHeapProfileTarget = require(Actions.SetLuauHeapProfileTarget)

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainRowPadding = Constants.GeneralFormatting.MainRowPadding

local MainViewLuauHeap = Roact.PureComponent:extend("MainViewLuauHeap")

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local function filterNode(p, text: string?)
	if text == nil then
		return false
	end

	local clone = table.clone(p)
	local v = false

	if clone.Name ~= nil then
		v = string.find(string.lower(clone.Name), string.lower(text), 1, true) ~= nil
	end

	if clone.Source ~= nil then
		local hasStart = string.find(string.lower(clone.Source), string.lower(text), 1, true) ~= nil
		v = v or hasStart
	end

	if clone.Paths ~= nil then
		for _, path in clone.Paths do
			for _, text2 in path do
				local hasStart = string.find(string.lower(text2), string.lower(text), 1, true) ~= nil
				v = v or hasStart
			end
		end
	end

	if clone.Roots ~= nil then
		local roots = {}
		for _, root in clone.Roots do
			local clone2 = table.clone(root)
			local filteredNode = filterNode(clone2, text)
			if filteredNode then
				table.insert(roots, clone2)
			end
			v = v or filteredNode
		end
		clone.Roots = roots
	end

	if clone.Children ~= nil then
		local children = {}
		for _, child in clone.Children do
			local clone2 = table.clone(child)
			local filteredNode = filterNode(clone2, text)
			if filteredNode then
				table.insert(children, child)
			end
			v = v or filteredNode
		end
		clone.Children = children
	end

	if v then
		return clone
	end
	return nil
end

local function filterHeapReportsStatEntryList(breakdown, text: string?)
	if text == nil then
		return breakdown
	end

	local clones = {}
	for _, item in breakdown do
		if string.find(string.lower(item.Name), string.lower(text), 1, true) ~= nil then
			local clone = table.clone(item)
			table.insert(clones, clone)
		end
	end

	return clones
end

local function filterHeapReportGraph(graph, text: string?, depth: number)
	if text == nil then
		return graph
	end
	graph = table.clone(graph)
	local children = {}
	for _, child in graph.Children do
		local child2 = filterHeapReportGraph(child, text, depth + 1)
		if child2 then
			table.insert(children, child2)
		end
	end
	graph.Children = children

	if depth == 0 then
		return graph
	end

	local flag = #children > 0

	if string.find(string.lower(graph.Name), string.lower(text), 1, true) ~= nil then
		flag = true
	end

	if flag then
		return graph
	end
	return nil
end

local function filterUniqueRefEntryPath(texts, text: string?)
	if text == nil then
		return texts
	end

	local texts2 = {}
	for _, text2 in texts do
		if string.find(string.lower(text2), string.lower(text), 1, true) ~= nil then
			table.insert(texts2, text2)
		end
	end
	if #texts2 > 0 then
		return texts2
	end
	return nil
end

local function filterUniqueRefEntryPathList(paths, text: string?)
	if text == nil then
		return paths
	end

	local result = {}
	for _, path in paths do
		local filtered = filterUniqueRefEntryPath(path, text)
		if filtered then
			table.insert(result, filtered)
		end
	end

	return result
end

local function filterUniqueRefEntry(p, text: string?)
	if text == nil then
		return p
	end
	if FFlagLuauHeapProfilerFoundationUI then
		local pattern = string.lower(text)
		if string.find(string.lower(p.Name), pattern, 1, true) ~= nil then
			return p
		end

		local paths = {}
		for _, path in p.Paths do
			for _, text2 in path do
				if string.find(string.lower(text2), pattern, 1, true) ~= nil then
					table.insert(paths, path)
					break
				end
			end
		end
		if #paths == 0 then
			return nil
		end

		local clone = table.clone(p)
		clone.Paths = paths
		return clone
	end
	local clone = table.clone(p)

	local flag = false
	if string.find(string.lower(clone.Name), string.lower(text), 1, true) ~= nil then
		flag = true
	end

	local paths = filterUniqueRefEntryPathList(clone.Paths, text)

	clone.Paths = paths

	if #paths > 0 then
		flag = true
	end

	if flag then
		return clone
	end
	return nil
end

local function filterUniqueRefReport(refs, text: string?)
	if text == nil or refs == nil then
		return refs
	end
	refs = table.clone(refs)
	local roots = {}
	for _, root in refs.Roots do
		local root2 = filterUniqueRefEntry(root, text)
		if root2 then
			table.insert(roots, root2)
		end
	end
	refs.Roots = roots

	if FFlagLuauHeapProfilerFoundationUI and refs.UnparentedReferences then
		local unparentedReferences = {}
		for _, unparentedReference in refs.UnparentedReferences do
			local unparentedReference2 = filterUniqueRefEntry(unparentedReference, text)
			if unparentedReference2 then
				table.insert(unparentedReferences, unparentedReference2)
			end
		end
		refs.UnparentedReferences = unparentedReferences
	end
	return refs
end

local function filterSnapshots(items, text: string?, _: number)
	if text == nil then
		return items
	end

	local clones = {}
	for _, item in items do
		local clone = table.clone(item)

		clone.TagBreakdown = filterHeapReportsStatEntryList(clone.TagBreakdown, text)

		clone.MemcatBreakdown = filterHeapReportsStatEntryList(clone.MemcatBreakdown, text)

		clone.UserdataBreakdown = filterHeapReportsStatEntryList(clone.UserdataBreakdown, text)

		clone.Graph = filterHeapReportGraph(clone.Graph, text, 0)

		if clone.Refs then
			clone.Refs = filterUniqueRefReport(clone.Refs, text)
		end

		table.insert(clones, clone)
	end
	return clones
end

function MainViewLuauHeap:getState(isClientView: boolean)
	return if isClientView then self.props.client else self.props.server
end

function MainViewLuauHeap:getActiveState()
	return self.props.isClientView, self:getState(self.props.isClientView)
end

function MainViewLuauHeap:captureSnapshot()
	local isClientView = self.props.isClientView
	local text = isClientView and "Client" or "Server"
	local key = isClientView and "clientCapture" or "serverCapture"

	if self.captureRequests[text] then
		return
	end

	local captureRequests = {}
	self.captureRequests[text] = captureRequests
	self:setState({ [key] = { isLoading = true } })

	task.defer(function()
		if self.captureRequests[text] ~= captureRequests then
			return
		end
		local success, result = pcall(getLuauHeapSnapshot, isClientView)
		if self.captureRequests[text] ~= captureRequests then
			return
		end
		self.captureRequests[text] = nil
		if not success then
			self:setState({
				[key] = {
					isLoading = false,
					error = `Could not capture the {text} snapshot: {tostring(result)}. Try again.`,
				},
			})
			return
		end

		local clone = table.clone(self:getState(isClientView))
		clone.snapshots = table.clone(clone.snapshots)
		table.insert(clone.snapshots, result)
		clone.active = #clone.snapshots
		self.dispatchSetLuauHeapState(isClientView, clone)
		self:setState({ [key] = { isLoading = false } })
	end)
end

function MainViewLuauHeap:init()
	function self.onUtilTabHeightChanged(utilTabHeight)
		self:setState({ utilTabHeight = utilTabHeight })
	end

	self.version = 0

	function self.dispatchSetLuauHeapState(flag: boolean, p)
		self.version += 1
		self.props.dispatchSetLuauHeapState(flag, p)
	end
	function self.onClientButton()
		self.props.dispatchSetLuauHeapProfileTarget(true)
	end

	function self.onServerButton()
		self.props.dispatchSetLuauHeapProfileTarget(false)
	end

	self.filterSnapshots = memoize(filterSnapshots)

	function self.onCreateSnapshot()
		if FFlagLuauHeapProfilerFoundationUI then
			self:captureSnapshot()
			return
		end
		local activeState, v = self:getActiveState()
		local success, result

		if activeState then
			success, result = pcall(
				HeapProfilerService.ClientRequestDataAsync,
				HeapProfilerService,
				Players.LocalPlayer
			)
		else
			success, result = pcall(HeapProfilerService.ServerRequestDataAsync, HeapProfilerService)
		end

		if not success then
			warn(result)
			return
		end

		local decoded = HttpService:JSONDecode(result)
		local report = decoded.Report
		local refs = decoded.Refs
		report.Refs = refs

		local clone = table.clone(v)

		table.insert(clone.snapshots, report)

		clone.active = #clone.snapshots

		self.dispatchSetLuauHeapState(activeState, clone)
	end

	function self.onClearSnapshots()
		local activeState, v = self:getActiveState()

		local clone = table.clone(v)

		if FFlagLuauHeapProfilerFoundationUI then
			clone.snapshots = {}
			clone.compare = 0
		else
			table.clear(clone.snapshots)
		end
		clone.active = 0

		self.dispatchSetLuauHeapState(activeState, clone)
	end

	self.utilRef = Roact.createRef()

	self.state = {
		searchTerm = nil,
		utilTabHeight = 0,
	}
	if FFlagLuauHeapProfilerFoundationUI then
		self.foundationRootRef = Roact.createRef()
		self.captureRequests = {}
		self.state.clientCapture = { isLoading = false }
		self.state.serverCapture = { isLoading = false }
	end
	function self.onSearchTermChanged(searchTerm: string?)
		if searchTerm == nil or searchTerm == "" then
			self:setState({ searchTerm = Roact.None })
		else
			self:setState({ searchTerm = searchTerm })
		end
	end
end

function MainViewLuauHeap:didMount()
	if FFlagLuauHeapProfilerFoundationUI then
		local screenGui = self.foundationRootRef.current:FindFirstAncestorWhichIsA("ScreenGui")
		if screenGui then
			self.screenGui = screenGui
			self.previousZIndexBehavior = screenGui.ZIndexBehavior
			screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			self:setState({ overlayGui = screenGui })
		end

		self.utilSizeConnection = self.utilRef.current:GetPropertyChangedSignal("Size"):Connect(function()
			self.onUtilTabHeightChanged(self.utilRef.current.Size.Y.Offset)
		end)
	end
	local size = self.utilRef.current.Size
	self:setState({ utilTabHeight = size.Y.Offset })
end

function MainViewLuauHeap:willUnmount()
	if FFlagLuauHeapProfilerFoundationUI then
		table.clear(self.captureRequests)
		if self.screenGui then
			self.screenGui.ZIndexBehavior = self.previousZIndexBehavior
		end
		if self.utilSizeConnection then
			self.utilSizeConnection:Disconnect()
		end
	end
end

function MainViewLuauHeap:didUpdate()
	local size = self.utilRef.current.Size
	if size.Y.Offset ~= self.state.utilTabHeight then
		self:setState({ utilTabHeight = size.Y.Offset })
	end
end

function MainViewLuauHeap:render()
	if FFlagLuauHeapProfilerFoundationUI then
		local activeState, v = self:getActiveState()
		local capture = if activeState then self.state.clientCapture else self.state.serverCapture
		return Roact.createElement(Foundation.OverlayProvider, { gui = self.state.overlayGui }, {
			OverlayStyle = if self.state.overlayGui
				then Roact.createElement(Roact.Portal, { target = self.state.overlayGui }, {
					Style = Roact.createElement("StyleLink", {
						Name = "LuauHeapOverlayStyle",
						StyleSheet = self.props.styleSheet,
					}),
				})
				else nil,

			Content = Roact.createElement(Foundation.View, {
				Size = self.props.size,
				ref = self.foundationRootRef,
				tag = "col gap-small padding-small bg-surface-100",
				LayoutOrder = 3,
				testId = "--luau-heap-profiler",
			}, {
				UtilAndTab = Roact.createElement(UtilAndTab, {
					windowWidth = self.props.size.X.Offset - self.props.tokens.Gap.Small * 2,
					formFactor = self.props.formFactor,
					tabList = self.props.tabList,
					layoutOrder = 1,
					isClientView = activeState,
					onClientButton = self.onClientButton,
					onServerButton = self.onServerButton,
					onSearchTermChanged = self.onSearchTermChanged,
					searchTerm = self.state.searchTerm,
					refForParent = self.utilRef,
					onHeightChanged = self.onUtilTabHeightChanged,
				}),
				LuauHeapView = Roact.createElement(LuauHeapView, {
					size = UDim2.fromScale(1, 0),
					layoutOrder = 2,
					data = self.filterSnapshots(v.snapshots, self.state.searchTerm, self.version),
					activeSnapshot = v.active,
					compareSnapshot = v.compare,
					onCreateSnapshot = self.onCreateSnapshot,
					onClearSnapshots = self.onClearSnapshots,
					captureTarget = if capture.isLoading then activeState and "Client" or "Server" else nil,
					captureError = capture.error,
					searchTerm = self.state.searchTerm,
					tokens = self.props.tokens,
				}),
			}),
		})
	end

	local size = self.props.size
	local formFactor = self.props.formFactor
	local tabList = self.props.tabList

	local utilTabHeight = self.state.utilTabHeight

	local activeState, v = self:getActiveState()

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

		UtilAndTab = Roact.createElement(UtilAndTab, {
			windowWidth = size.X.Offset,
			formFactor = formFactor,
			tabList = tabList,
			layoutOrder = 1,
			isClientView = activeState,
			onClientButton = self.onClientButton,
			onServerButton = self.onServerButton,

			refForParent = self.utilRef,
			onHeightChanged = self.onUtilTabHeightChanged,

			onSearchTermChanged = self.onSearchTermChanged,
		}, {
			Roact.createElement(BoxButton, {
				text = "Create Snapshot",
				onClicked = self.onCreateSnapshot,
			}),

			Roact.createElement(BoxButton, {
				text = "Clear Snapshots",
				onClicked = self.onClearSnapshots,
			}),
		}),

		LuauHeapView = Roact.createElement(LuauHeapView, {
			size = UDim2.new(1, 0, 1, -utilTabHeight),
			layoutOrder = 2,
			data = self.filterSnapshots(v.snapshots, self.state.searchTerm, self.version),
			activeSnapshot = v.active,
			compareSnapshot = v.compare,
		}),
	})
end

local function mapStateToProps(props, _)
	return {
		isClientView = props.LuauHeap.isClientView,

		client = props.LuauHeap.client,
		server = props.LuauHeap.server,
	}
end

local function mapDispatchToProps(callback)
	return {
		dispatchSetLuauHeapState = function(flag: boolean, p)
			callback(SetLuauHeapState(flag, p))
		end,
		dispatchSetLuauHeapProfileTarget = function(flag: boolean)
			callback(SetLuauHeapProfileTarget(flag))
		end,
	}
end

local result = RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(
	if FFlagLuauHeapProfilerFoundationUI then MainViewLuauHeap else DataConsumer(MainViewLuauHeap, "LuauHeapData")
)

local function ThemedMainView(props)
	local tokens = Foundation.Hooks.useTokens()
	local styleSheet = Foundation.Hooks.useStyleSheet()
	return Roact.createElement(result, {
		size = props.size,
		formFactor = props.formFactor,
		tabList = props.tabList,
		tokens = tokens,
		styleSheet = styleSheet,
	})
end

local function FoundationMainView(props)
	local state, setState = React.useState(nil)
	React.useEffect(function()
		local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
		setState(focusNavigationService)
		return function()
			focusNavigationService:teardown()
		end
	end, {})
	return Roact.createElement(Foundation.FoundationProvider, {
		colorMode = Foundation.Enums.ColorMode.Dark,
	}, {
		FocusNavigation = Roact.createElement(ReactFocusNavigation.FocusNavigationContext.Provider, {
			value = state,
		}, {
			Registry = Roact.createElement(FocusNavigationUtils.FocusNavigableSurfaceRegistry.Provider, nil, {
				View = Roact.createElement(ThemedMainView, props),
			}),
		}),
	})
end

return if FFlagLuauHeapProfilerFoundationUI then FoundationMainView else result