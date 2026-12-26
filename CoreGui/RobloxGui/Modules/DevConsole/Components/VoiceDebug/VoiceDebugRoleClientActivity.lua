local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local ShouldShowVoiceDebugRoleViews = require(script.Parent.Parent.ShouldShowVoiceDebugRoleViews)

local Components = script.Parent.Parent.Parent.Components
local CellLabel = require(Components.CellLabel)
local InfoBanner = require(Components.InfoBanner)
local VirtualList = require(Components.VirtualList)

local Constants = require(script.Parent.Parent.Parent.Constants)

local CollapsibleSection = require(script.Parent.CollapsibleSection)
local VoiceDebugOperationLabels = require(script.Parent.VoiceDebugOperationLabels)
local VoiceDebugViewerRole = require(script.Parent.VoiceDebugViewerRole)
local VoiceDebugRoleAccess = require(script.Parent.VoiceDebugRoleAccess)
local VoiceDebugRoleDerived = require(script.Parent.VoiceDebugRoleDerived)
local VoiceDebugRoleLabels = require(script.Parent.VoiceDebugRoleLabels)
local VoiceDebugRoleLogRow = require(script.Parent.VoiceDebugRoleLogRow)
local VoiceDebugRoleConstants = require(script.Parent.VoiceDebugRoleConstants)

local function visibleOperations(operations, viewerRole: string)
	local operations2 = {}

	for _, operation in operations do
		if
			VoiceDebugRoleAccess.canSeeOperation(viewerRole, operation.operationType)
			and not VoiceDebugRoleAccess.canSeeOperationSummary(viewerRole, operation.operationType)
		then
			operations2[#operations2 + 1] = operation
		end
	end
	table.sort(operations2, function(a, b)
		return a.timestampSeconds > b.timestampSeconds
	end)
	return operations2
end

local function labelRows(items, viewerRole: string)
	local labelForOperations = {}
	local lastLabelForOperation
	for _, item in items do
		local labelForOperation = VoiceDebugRoleLabels.labelForOperation(viewerRole, item.operationType, item.name)
		if viewerRole ~= VoiceDebugViewerRole.Player or labelForOperation ~= lastLabelForOperation then
			labelForOperations[#labelForOperations + 1] = labelForOperation
		end
		lastLabelForOperation = labelForOperation
	end
	return labelForOperations
end

local function SummaryRow(props)
	local sum = VoiceDebugRoleConstants.SUMMARY_VALUE_WIDTH + VoiceDebugRoleConstants.SUMMARY_RATE_WIDTH
		+ VoiceDebugRoleConstants.SUMMARY_COLUMN_GAP

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, VoiceDebugRoleConstants.ROW_HEIGHT),
		LayoutOrder = props.layoutOrder,
		BackgroundTransparency = 1,
	}, {
		Label = Roact.createElement(CellLabel, {
			text = props.label,
			size = UDim2.new(1, -sum, 1, 0),
			pos = UDim2.new(0, 0, 0, 0),
			textTruncate = Enum.TextTruncate.AtEnd,
		}),
		Count = Roact.createElement("TextLabel", {
			Text = string.format(VoiceDebugRoleConstants.Text.CountFormat, props.summary.count),
			Size = UDim2.new(0, VoiceDebugRoleConstants.SUMMARY_VALUE_WIDTH, 1, 0),
			Position = UDim2.new(1, -sum, 0, 0),
			Font = Constants.Font.MainWindowBold,
			TextSize = Constants.DefaultFontSize.MainWindow,
			TextColor3 = Constants.Color.Text,
			TextXAlignment = Enum.TextXAlignment.Right,
			BackgroundTransparency = 1,
		}),
		Rate = Roact.createElement("TextLabel", {
			Text = string.format(VoiceDebugRoleConstants.Text.RateFormat, props.summary.perMinute),
			Size = UDim2.new(0, VoiceDebugRoleConstants.SUMMARY_RATE_WIDTH, 1, 0),
			Position = UDim2.new(1, -VoiceDebugRoleConstants.SUMMARY_RATE_WIDTH, 0, 0),
			Font = Constants.Font.MainWindow,
			TextSize = Constants.DefaultFontSize.MainWindow,
			TextColor3 = Constants.Color.BorderGray,
			TextXAlignment = Enum.TextXAlignment.Right,
			BackgroundTransparency = 1,
		}),
	})
end

local function VoiceDebugRoleClientActivity(props)
	if not ShouldShowVoiceDebugRoleViews() then
		return nil
	end
	local remoteOperations = props.remoteOperations or {}
	local operations = remoteOperations.operations or {}
	local viewerRole = props.viewerRole

	local children = {}
	for layoutOrder, v in VoiceDebugRoleAccess.getSummarizedOperationOrder() do
		if VoiceDebugRoleAccess.canSeeOperationSummary(viewerRole, v) then
			children[v] = Roact.createElement(SummaryRow, {
				label = VoiceDebugOperationLabels.labelForOperationType(v),
				summary = VoiceDebugRoleDerived.summarizeOperations(
					operations,
					v,
					remoteOperations.nativeNowSeconds
				),
				layoutOrder = layoutOrder,
			})
		end
	end

	local flag = remoteOperations.operations ~= nil and remoteOperations.opQueueCaptureEnabled ~= true

	local items = labelRows(visibleOperations(operations, viewerRole), viewerRole)
	local LOG_ROW_HEIGHT = VoiceDebugRoleConstants.LOG_ROW_HEIGHT
	local yOffset
	if #items > 0 then
		yOffset = math.min(#items * LOG_ROW_HEIGHT, VoiceDebugRoleConstants.MAX_ACTIVITY_LIST_HEIGHT)
	else
		yOffset = LOG_ROW_HEIGHT * VoiceDebugRoleConstants.EMPTY_LIST_ROW_COUNT
	end

	return Roact.createElement(CollapsibleSection, {
		title = VoiceDebugRoleConstants.Text.ClientActivityTitle,
		layoutOrder = props.layoutOrder,
	}, {
		CaptureNotice = if flag
			then Roact.createElement(InfoBanner, {
				layoutOrder = 0,
				text = VoiceDebugRoleConstants.Text.ActivityCaptureOffBanner,
			})
			else nil,

		Summary = if next(children) ~= nil
			then Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 1,
				BackgroundTransparency = 1,
			}, {
				UIListLayout = Roact.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				Rows = Roact.createFragment(children),
			})
			else nil,

		List = Roact.createElement(VirtualList, {
			items = items,
			rowHeight = LOG_ROW_HEIGHT,
			renderItem = function(text, layoutOrder)
				return Roact.createElement(VoiceDebugRoleLogRow, {
					text = text,
					layoutOrder = layoutOrder,
				})
			end,
			size = UDim2.new(1, 0, 0, yOffset),
			layoutOrder = 2,
			emptyText = VoiceDebugRoleConstants.Text.NoActivityYet,
		}),
	})
end

return VoiceDebugRoleClientActivity