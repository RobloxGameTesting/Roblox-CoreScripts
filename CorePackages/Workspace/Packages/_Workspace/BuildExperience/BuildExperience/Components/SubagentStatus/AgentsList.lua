local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local LoadingIndicator = require(script.Parent.LoadingIndicator)

local Icon = Foundation.Icon
local ScrollView = Foundation.ScrollView
local Text = Foundation.Text
local View = Foundation.View

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local useScaledValue = Foundation.Hooks.useScaledValue
local useTokens = Foundation.Hooks.useTokens

local SubagentTaskCategory = CreatorAgentChat.SubagentTaskCategory
local names = {
	SubagentTaskCategory.Gameplay,
	SubagentTaskCategory.Art,
	SubagentTaskCategory.Audio,
	SubagentTaskCategory.Marketing,
}

local names2 = {
	Art = IconName.TwoMakeupBrushes,
	Audio = IconName.FiveVerticalLinesWave,
	Gameplay = IconName.Controller,
	Marketing = IconName.Wallet,
}

local function getDisplayGroups(groups)
	local groupsByName = {}
	for _, group in groups do
		groupsByName[group.name] = group
	end

	local displayGroups = {}
	for _, name in names do
		local group = groupsByName[name]
		table.insert(displayGroups, group or {
			name = name,
			tasks = {},
			isComplete = false,
			isLoading = false,
		})
		groupsByName[name] = nil
	end

	for _, group in groups do
		if groupsByName[group.name] ~= nil then
			table.insert(displayGroups, group)
			groupsByName[group.name] = nil
		end
	end

	return displayGroups
end

local function AgentTaskList(props)
	local state, setState = React.useBinding(0)
	local size = state:map(function(yOffset)
		return UDim2.new(1, 0, 0, yOffset)
	end)
	local onAbsoluteCanvasSizeChanged = React.useCallback(function(scrollingFrame)
		setState(scrollingFrame.AbsoluteCanvasSize.Y)
	end, { setState })

	return React.createElement(ScrollView, {
		LayoutOrder = props.LayoutOrder,
		Size = size,
		onAbsoluteCanvasSizeChanged = onAbsoluteCanvasSizeChanged,
		scroll = {
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(1, 0, 0, 0),
			scrollBarVisibility = ScrollBarVisibility.None,
			ScrollingDirection = Enum.ScrollingDirection.Y,
		},
		tag = "shrink",
		testId = props.testId,
	}, {
		Content = React.createElement(View, {
			onActivated = props.onActivated,
			layout = {
				FillDirection = Enum.FillDirection.Vertical,
				Padding = UDim.new(0, props.taskGap),
			},
			stateLayer = { affordance = StateLayerAffordance.None },
			tag = "col size-full-0 auto-y",
			testId = `{props.testId}-content`,
		}, props.children),
	})
end

local function AgentCard(props)
	local group = props.group
	local localization = useLocalization({
		building = LocalizationStrings.SUBAGENT_STATUS_BUILDING,
		completedTasks = {
			LocalizationStrings.SUBAGENT_STATUS_COMPLETED_TASKS,
			COUNT = #group.tasks,
		},
		notStarted = LocalizationStrings.SUBAGENT_STATUS_NOT_STARTED,
	})

	local text
	if #group.tasks == 0 then
		text = localization.notStarted
	elseif group.isComplete then
		text = localization.completedTasks
	else
		text = localization.building
	end

	local name = names2[group.name]
	local onActivated = React.useCallback(function()
		props.onAgentActivated(group)
	end, { props.onAgentActivated, group })
	local children = {}

	for layoutOrder, task in group.tasks do
		children[`Task{layoutOrder}`] = React.createElement(View, {
			LayoutOrder = layoutOrder,
			tag = "row align-y-center gap-small size-full-0 auto-y",
			testId = `{props.testId}-card-{props.index}-task-{layoutOrder}`,
		}, {
			Label = React.createElement(Text, {
				LayoutOrder = 1,
				Text = task.text,
				tag = "fill auto-y text-body-small text-align-x-left text-truncate-end content-emphasis",
			}),
			Status = React.createElement(LoadingIndicator, {
				layoutOrder = 2,
				status = task.status,
				testId = `{props.testId}-card-{props.index}-task-{layoutOrder}`,
			}),
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.index,
		onActivated = if #group.tasks > 0 then onActivated else nil,
		sizeConstraint = {
			MaxSize = Vector2.new(math.huge, props.maxHeight),
		},
		tag = "col gap-large size-full-0 auto-y padding-large stroke-standard stroke-emphasis radius-large",
		testId = `{props.testId}-card-{props.index}-container`,
	}, {
		Header = React.createElement(View, {
			LayoutOrder = 1,
			tag = "row align-y-center gap-small size-full-0 auto-y",
			testId = `{props.testId}-card-{props.index}`,
		}, {
			Icon = if name ~= nil
				then React.createElement(Icon, {
					LayoutOrder = 1,
					name = name,
					size = IconSize.Small,
					tag = "auto-xy content-emphasis",
					testId = `{props.testId}-card-{props.index}-category-icon`,
				})
				else nil,

			Title = React.createElement(Text, {
				LayoutOrder = 2,
				Text = group.name,
				tag = "fill auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
			}),
			Status = React.createElement(Text, {
				LayoutOrder = 3,
				Text = text,
				tag = "auto-xy padding-left-large text-body-small text-align-x-right content-emphasis",
			}),
		}),
		Tasks = if #group.tasks > 0
			then React.createElement(AgentTaskList, {
				LayoutOrder = 2,
				onActivated = onActivated,
				taskGap = props.taskGap,
				testId = `{props.testId}-card-{props.index}-tasks`,
			}, children)
			else nil,
	})
end

local function AgentsList(props)
	local tokens = useTokens()
	local maxHeight = useScaledValue(156)
	local testId = props.testId or "build-agent-list"
	local children = {}

	for index, group in getDisplayGroups(props.groups) do
		children[`Card{index}`] = React.createElement(AgentCard, {
			group = group,
			index = index,
			maxHeight = maxHeight,
			onAgentActivated = props.onAgentActivated,
			taskGap = tokens.Gap.Small,
			testId = testId,
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-medium size-full-0 auto-y padding-y-medium",
		testId = testId,
	}, children)
end

return React.memo(AgentsList)