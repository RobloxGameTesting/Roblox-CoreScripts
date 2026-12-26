local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local LoadingIndicator = require(script.Parent.LoadingIndicator)

local List = Foundation.List
local View = Foundation.View

local InputSize = Foundation.Enums.InputSize

local SubagentTaskStatus = CreatorAgentChat.SubagentTaskStatus

local function createTrailingIndicator(item, testId: string)
	if item.status == nil or item.status == SubagentTaskStatus.Pending then
		return nil
	end

	return React.createElement(
		View,
		{ tag = "auto-xy" },
		{
			Indicator = React.createElement(LoadingIndicator, {
				status = item.status,
				testId = `{testId}-loading-indicator`,
			}),
		}
	)
end

local function TodoList(props)
	local testId = props.testId or "subagent-status-list"
	local children = {}

	for layoutOrder, item in props.items do
		local itemTestId = item.testId or `{testId}-item-{layoutOrder}`

		children[`Item{layoutOrder}`] = React.createElement(List.Item, {
			LayoutOrder = layoutOrder,
			description = item.description,
			testId = itemTestId,
			title = item.title,
			trailing = createTrailingIndicator(item, itemTestId),
		})
	end

	return React.createElement(List.Root, {
		LayoutOrder = props.layoutOrder,
		hasDivider = false,
		isContained = { isContained = false, hasMargin = false },
		size = InputSize.Medium,
		testId = testId,
	}, children)
end

return React.memo(TodoList)