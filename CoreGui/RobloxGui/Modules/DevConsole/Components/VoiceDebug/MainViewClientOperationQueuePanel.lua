local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Components = script.Parent.Parent.Parent.Components
local FilterChip = require(Components.FilterChip)
local InfoBanner = require(Components.InfoBanner)
local MergeObservedNames = require(Components.MergeObservedNames)
local OperationRow = require(Components.OperationRow)
local VirtualList = require(Components.VirtualList)

local CollapsibleSection = require(script.Parent.CollapsibleSection)
local VoiceDebugOperationLabels = require(script.Parent.VoiceDebugOperationLabels)

local function filterOperations(operations, excludedNames, showCullingExclusively: boolean)
	local operations2 = {}
	for _, operation in operations do
		if showCullingExclusively then
			if operation.operationType == "ClientCullingOperation" then
				operations2[#operations2 + 1] = operation
			end
		elseif operation.operationType ~= "ClientCullingOperation" and not excludedNames[operation.operationType] then
			operations2[#operations2 + 1] = operation
		end
	end
	return operations2
end

local function isChipOn(key: string, excludedNames, showCullingExclusively: boolean): boolean -- 1 equivalent call inferred from this helper
	if key == "ClientCullingOperation" then
		return showCullingExclusively
	end
	return not showCullingExclusively and not excludedNames[key]
end

local function nextChipState(key: string, p)
	if key == "ClientCullingOperation" then
		return { excludedNames = p.excludedNames, showCullingExclusively = not p.showCullingExclusively }
	end

	local clone = table.clone(p.excludedNames)
	if p.showCullingExclusively then
		clone[key] = nil
	else
		clone[key] = not clone[key] or nil
	end
	return { excludedNames = clone, showCullingExclusively = false }
end

local MainViewClientOperationQueuePanel = Roact.Component:extend("ClientOperationQueuePanel")

function MainViewClientOperationQueuePanel:init()
	local observedNames = {}
	MergeObservedNames((self.props.remoteOperations or {}).operations or {}, observedNames, "operationType")

	self.state = {
		observedNames = observedNames,
		excludedNames = {},
		showCullingExclusively = false,
	}

	function self.onChipActivated(p)
		self:setState(function(p2)
			return nextChipState(p, p2)
		end)
	end
end

function MainViewClientOperationQueuePanel:didUpdate(p)
	if p.remoteOperations == self.props.remoteOperations then
		return
	end
	local operations = (self.props.remoteOperations or {}).operations or {}
	local clone = table.clone(self.state.observedNames)
	if MergeObservedNames(operations, clone, "operationType") then
		self:setState({ observedNames = clone })
	end
end

function MainViewClientOperationQueuePanel:render()
	local remoteOperations = self.props.remoteOperations or {}
	local layoutOrder = self.props.layoutOrder
	local excludedNames = self.state.excludedNames
	local showCullingExclusively = self.state.showCullingExclusively

	local items = filterOperations(remoteOperations.operations or {}, excludedNames, showCullingExclusively)
	table.sort(items, function(a, b)
		return a.timestampSeconds > b.timestampSeconds
	end)

	local children = {}
	local layoutOrder2 = 0
	for k in self.state.observedNames do
		layoutOrder2 += 1
		children["chip" .. k] = Roact.createElement(FilterChip, {
			name = VoiceDebugOperationLabels.labelForOperationType(k),
			isOn = isChipOn(k, excludedNames, showCullingExclusively), -- inferred equivalent call
			layoutOrder = layoutOrder2,
			onActivated = function()
				self.onChipActivated(k)
			end,
		})
	end

	local hasOperations = remoteOperations.operations ~= nil
	local opQueueCaptureEnabled = remoteOperations.opQueueCaptureEnabled == true

	return Roact.createElement(CollapsibleSection, {
		title = "Client Activity",
		layoutOrder = layoutOrder,
	}, {
		CaptureNotice = hasOperations and not opQueueCaptureEnabled and Roact.createElement(InfoBanner, {
			layoutOrder = 1,
			text = "Operation capture is off. Executed operations appear here once it is on.",
		}) or nil,

		Filters = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			BackgroundTransparency = 1,
		}, {
			UIListLayout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Wraps = true,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
			}),
			Chips = Roact.createFragment(children),
		}),

		List = Roact.createElement(VirtualList, {
			items = items,
			rowHeight = 22,
			renderItem = function(props, layoutOrder)
				local match = props.name:match("::(.+)$") or props.name
				local name = VoiceDebugOperationLabels.labelForOperationType(props.operationType) .. ": "
					.. VoiceDebugOperationLabels.humanizeName(match)
				return Roact.createElement(OperationRow, {
					timestampText = props.timestampText,
					tag = "op",
					name = name,
					layoutOrder = layoutOrder,
				})
			end,
			size = UDim2.new(1, 0, 0, #items > 0 and math.min(#items * 22, 320) or 44),
			layoutOrder = 3,
			emptyText = "No activity observed yet.",
		}),
	})
end

MainViewClientOperationQueuePanel._filterOperations = filterOperations
MainViewClientOperationQueuePanel._isChipOn = isChipOn
MainViewClientOperationQueuePanel._nextChipState = nextChipState

return MainViewClientOperationQueuePanel