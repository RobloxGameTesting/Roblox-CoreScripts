local CorePackages = game:GetService("CorePackages")
local RunService = game:GetService("RunService")

local Roact = require(CorePackages.Packages.Roact)

local Package = script.Parent.Parent
local UtilAndTab = require(Package.UtilAndTab)
local DropDown = require(Package.DropDown)

local OrchestratorRow = require(script.Parent.OrchestratorRow)
local RequestOrchestratorData = require(script.Parent.RequestOrchestratorData)

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainRowPadding = Constants.GeneralFormatting.MainRowPadding
local Mono = Constants.Font.Mono

local color = Color3.fromRGB(220, 220, 220)

local v = {
	BatchCreated = { RequestOrchestratorData.registerBatch, RequestOrchestratorData.trackQueueOnCreated },
	BatchSent = { RequestOrchestratorData.openSendAttempt, RequestOrchestratorData.drainQueueOnSent },
	BatchResponseReceived = { RequestOrchestratorData.settleBatch },
	BatchRetrying = { RequestOrchestratorData.reclassifyOnRetry, RequestOrchestratorData.requeueRetryOps },
	BatchExhausted = { RequestOrchestratorData.markExhausted, RequestOrchestratorData.clearQueueOnExhausted },
	OperationEnqueued = { RequestOrchestratorData.enqueueOperation },
	CacheItemAdded = { RequestOrchestratorData.recordCacheItemAdded },
	CacheHit = { RequestOrchestratorData.recordCacheHit },
}

local function makeLabel(text, layoutOrder)
	return Roact.createElement("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 0, 22),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = color,
		TextSize = 11,
		Font = Mono,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = layoutOrder,
	})
end

local function cloneSet(selectedTypes) -- 3 equivalent calls inferred from this helper
	local selectedTypes2 = {}
	for k, selectedType in pairs(selectedTypes) do
		selectedTypes2[k] = selectedType
	end
	return selectedTypes2
end

local MainViewRequestOrchestrator = Roact.Component:extend("MainViewRequestOrchestrator")

function MainViewRequestOrchestrator:init()
	self.model = RequestOrchestratorData.new()
	self.connections = {}
	self.utilRef = Roact.createRef()

	function self.onUtilTabHeightChanged(utilTabHeight)
		self:setState({ utilTabHeight = utilTabHeight })
	end

	function self.onTypeToggle(key)
		local set = cloneSet(self.state.selectedTypes) -- inferred equivalent call
		set[key] = not set[key] or nil
		self:setState({ selectedTypes = set })
	end

	self.state = {
		utilTabHeight = 0,
		selectedTypes = {},
	}
end

function MainViewRequestOrchestrator:observeType(orchestratorType)
	local key = RequestOrchestratorData.observeType(self.model, orchestratorType)
	if key then
		local set = cloneSet(self.state.selectedTypes) -- inferred equivalent call
		set[key] = true
		self:setState({ selectedTypes = set })
	end
end

function MainViewRequestOrchestrator:didMount()
	self:setState({ utilTabHeight = self.utilRef.current.Size.Y.Offset })

	local RequestOrchestratorService = game:GetService("RequestOrchestratorService")

	local success, result = pcall(function()
		return RequestOrchestratorService:GetRegisteredOrchestrators()
	end)
	if success and result then
		local list = RequestOrchestratorData.observeTypes(self.model, result)
		if #list > 0 then
			local set = cloneSet(self.state.selectedTypes) -- inferred equivalent call
			for _, item in ipairs(list) do
				set[item] = true
			end
			self:setState({ selectedTypes = set })
		end
	end

	for k, list in pairs(v) do
		self.connections[k] = RequestOrchestratorService[k]:Connect(function(p)
			local orchestratorType = p.orchestratorType or "Unknown"
			self:observeType(orchestratorType)
			for _, item in ipairs(list) do
				item(self.model, orchestratorType, p)
			end
			self:setState({})
		end)
	end

	self.connections.heartbeat = RunService.Heartbeat:Connect(function()
		RequestOrchestratorData.advanceTime(self.model)
		self:setState({})
	end)
end

function MainViewRequestOrchestrator:willUnmount()
	for _, connection in pairs(self.connections) do
		connection:Disconnect()
	end
	self.connections = {}
end

function MainViewRequestOrchestrator:didUpdate()
	local offset = self.utilRef.current.Size.Y.Offset
	if offset ~= self.state.utilTabHeight then
		self:setState({ utilTabHeight = offset })
	end
end

function MainViewRequestOrchestrator:render()
	local size = self.props.size
	local formFactor = self.props.formFactor
	local tabList = self.props.tabList
	local utilTabHeight = self.state.utilTabHeight
	local selectedTypes = self.state.selectedTypes
	local allTypes = self.model.allTypes

	local children = {}

	children.UIListLayout = Roact.createElement("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, MainRowPadding),
	})

	children.UtilAndTab = Roact.createElement(UtilAndTab, {
		windowWidth = size.X.Offset,
		formFactor = formFactor,
		tabList = tabList,
		layoutOrder = 1,
		refForParent = self.utilRef,
		onHeightChanged = self.onUtilTabHeightChanged,
	})

	if utilTabHeight > 0 then
		local count = 0
		local foundAllType
		for i, allType in ipairs(allTypes) do
			if selectedTypes[i] then
				count += 1
				foundAllType = allType
			end
		end

		local summaryText
		if #allTypes == 0 then
			summaryText = "(waiting for traffic)"
		elseif count == 0 then
			summaryText = "(none)"
		elseif count == 1 then
			summaryText = foundAllType
		elseif count == #allTypes then
			summaryText = string.format("All (%d)", count)
		else
			summaryText = string.format("%d selected", count)
		end

		children.Controls = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 24),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
		}, {
			Layout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			ShowLabel = makeLabel("Show", 1),
			TypeDropDown = Roact.createElement(DropDown, {
				buttonSize = UDim2.new(0, 220, 0, 22),
				dropDownList = allTypes,
				selectedSet = selectedTypes,
				onToggle = self.onTypeToggle,
				summaryText = summaryText,
				layoutOrder = 2,
			}),
		})

		for i, orchestratorType in ipairs(allTypes) do
			if selectedTypes[i] then
				children["Row_" .. orchestratorType] = Roact.createElement(OrchestratorRow, {
					orchestratorType = orchestratorType,
					batches = self.model.batchesByType[orchestratorType] or {},
					queue = self.model.queues[orchestratorType],
					cache = self.model.cacheByType[orchestratorType],
					observedMaxBatchSize = self.model.observedMaxByType[orchestratorType],
					panelWidth = size.X.Offset,
					now = self.model.now,
					size = UDim2.new(1, 0, 0, 52),
					layoutOrder = 2 + i,
				})
			end
		end
	end

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundColor3 = Constants.Color.BaseGray,
		BackgroundTransparency = 1,
		LayoutOrder = 4,
	}, children)
end

return MainViewRequestOrchestrator