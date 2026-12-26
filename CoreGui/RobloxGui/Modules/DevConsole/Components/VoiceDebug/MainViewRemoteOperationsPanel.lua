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

local function mergeChronologically(sent, received)
	local result = table.create(#sent + #received)
	local i, i2 = 1, 1
	while i <= #sent or i2 <= #received do
		if i <= #sent and (i2 > #received or sent[i].timestampSeconds <= received[i2].timestampSeconds) then
			local entry = sent[i]
			result[#result + 1] = {
				name = entry.name,
				timestampSeconds = entry.timestampSeconds,
				timestampText = entry.timestampText,
				tag = "snt",
			}
			i += 1
		else
			local entry = received[i2]
			result[#result + 1] = {
				name = entry.name,
				timestampSeconds = entry.timestampSeconds,
				timestampText = entry.timestampText,
				tag = "srv",
			}
			i2 += 1
		end
	end
	return result
end

local MainViewRemoteOperationsPanel = Roact.Component:extend("RemoteOperationsPanel")

function MainViewRemoteOperationsPanel:init()
	local observedNames = {}
	local remoteOperations = self.props.remoteOperations or {}
	MergeObservedNames(remoteOperations.sent or {}, observedNames, "name")
	MergeObservedNames(remoteOperations.received or {}, observedNames, "name")

	self.state = {
		observedNames = observedNames,
		excludedNames = {},
	}

	function self.onChipActivated(key)
		self:setState(function(p)
			local clone = table.clone(p.excludedNames)
			clone[key] = not clone[key] or nil
			return { excludedNames = clone }
		end)
	end
end

function MainViewRemoteOperationsPanel:didUpdate(p)
	if p.remoteOperations == self.props.remoteOperations then
		return
	end
	local remoteOperations = self.props.remoteOperations or {}
	local clone = table.clone(self.state.observedNames)
	local mergedObservedNames = MergeObservedNames(remoteOperations.sent or {}, clone, "name")
	local mergedObservedNames2 = MergeObservedNames(remoteOperations.received or {}, clone, "name")
	if mergedObservedNames or mergedObservedNames2 then
		self:setState({ observedNames = clone })
	end
end

function MainViewRemoteOperationsPanel:render()
	local remoteOperations = self.props.remoteOperations or {}
	local layoutOrder = self.props.layoutOrder
	local excludedNames = self.state.excludedNames

	local mergedChronologically = mergeChronologically(remoteOperations.sent or {}, remoteOperations.received or {})
	local items = {}
	for i = #mergedChronologically, 1, -1 do
		local item = mergedChronologically[i]
		if not excludedNames[item.name] then
			items[#items + 1] = item
		end
	end

	local children = {}
	local layoutOrder2 = 0
	for k in self.state.observedNames do
		layoutOrder2 += 1
		children["chip" .. k] = Roact.createElement(FilterChip, {
			name = VoiceDebugOperationLabels.labelForEventName(k),
			isOn = not excludedNames[k],
			layoutOrder = layoutOrder2,
			onActivated = function()
				self.onChipActivated(k)
			end,
		})
	end

	local hasSent = remoteOperations.sent ~= nil
	local receivedCaptureEnabled = remoteOperations.receivedCaptureEnabled == true
	local sentCaptureEnabled = remoteOperations.sentCaptureEnabled == true

	return Roact.createElement(CollapsibleSection, {
		title = "Message Log",
		layoutOrder = layoutOrder,
	}, {
		Banner = hasSent and not receivedCaptureEnabled and Roact.createElement(InfoBanner, {
			layoutOrder = 1,
			text = "Remote operation capture is off. Sent and received events appear here once it is on.",
		}) or hasSent and not sentCaptureEnabled and Roact.createElement(InfoBanner, {
			layoutOrder = 1,
			text = "Sent-event capture is off (FFlag::VoiceChatEventReplicatorWrapperEnabled). Received events are still shown below.",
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
				return Roact.createElement(OperationRow, {
					timestampText = props.timestampText,
					tag = props.tag,
					name = VoiceDebugOperationLabels.labelForEventName(props.name),
					layoutOrder = layoutOrder,
				})
			end,
			size = UDim2.new(1, 0, 0, #items > 0 and math.min(#items * 22, 280) or 44),
			layoutOrder = 3,
			emptyText = #mergedChronologically > 0 and "No messages match filter." or "No messages observed yet.",
		}),
	})
end

MainViewRemoteOperationsPanel._mergeChronologically = mergeChronologically

return MainViewRemoteOperationsPanel