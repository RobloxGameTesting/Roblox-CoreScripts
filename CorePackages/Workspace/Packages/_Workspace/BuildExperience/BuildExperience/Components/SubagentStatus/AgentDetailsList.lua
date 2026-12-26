local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local TodoList = require(script.Parent.TodoList)
local matchesSearchQuery = require(BuildExperience.utils.matchesSearchQuery)

local Chip = Foundation.Chip
local Menu = Foundation.Menu
local SearchInput = Foundation.SearchInput
local View = Foundation.View
local useScaledValue = Foundation.Hooks.useScaledValue
local ChipSize = Foundation.Enums.ChipSize
local ChipVariant = Foundation.Enums.ChipVariant
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide

local SubagentTaskStatus = CreatorAgentChat.SubagentTaskStatus

local defineFastInt = game:DefineFastInt("BuildAgentDetailsStatusMenuWidth", 172)

local function getStatusFilterText(items, status) -- 1 equivalent call inferred from this helper
	for _, item in items do
		if item.status == status then
			return item.text
		end
	end
	return status or "All"
end

local function taskMatchesSearch(task, searchQuery: string) -- 1 equivalent call inferred from this helper
	return matchesSearchQuery(task.text, searchQuery) or matchesSearchQuery(task.description, searchQuery)
end

local function taskMatchesStatus(task, status): boolean -- 1 equivalent call inferred from this helper
	if status == nil then
		return true
	end
	return task.status == status
end

local function shouldIncludeTask(task, p) -- 1 equivalent call inferred from this helper
	return taskMatchesSearch(task, p.searchQuery) and taskMatchesStatus(task, p.status) -- inferred equivalent call
end

local function AgentDetailsList(props)
	local state, onChanged = React.useState("")
	local status, setStatus = React.useState(nil)
	local isOpen, setIsOpen = React.useState(false)
	local scaledValue = useScaledValue(defineFastInt)
	local localization = useLocalization({
		all = LocalizationStrings.SUBAGENT_STATUS_ALL,
		deleted = LocalizationStrings.SUBAGENT_STATUS_DELETED,
		done = LocalizationStrings.SUBAGENT_STATUS_DONE,
		error = LocalizationStrings.SUBAGENT_STATUS_ERROR,
		inProgress = LocalizationStrings.SUBAGENT_STATUS_IN_PROGRESS,
		pending = LocalizationStrings.SUBAGENT_STATUS_PENDING,
		searchTasks = LocalizationStrings.SUBAGENT_STATUS_SEARCH_TASKS,
		version = LocalizationStrings.SUBAGENT_STATUS_VERSION,
	})
	local searchTasks = localization.searchTasks
	local _version = localization.version
	local items = {
		{ id = "All", status = nil, text = localization.all },
		{
			id = SubagentTaskStatus.InProgress,
			status = SubagentTaskStatus.InProgress,
			text = localization.inProgress,
		},
		{ id = SubagentTaskStatus.Done, status = SubagentTaskStatus.Done, text = localization.done },
		{ id = SubagentTaskStatus.Pending, status = SubagentTaskStatus.Pending, text = localization.pending },
		{ id = SubagentTaskStatus.Error, status = SubagentTaskStatus.Error, text = localization.error },
		{ id = SubagentTaskStatus.Deleted, status = SubagentTaskStatus.Deleted, text = localization.deleted },
	}
	local v = {
		searchQuery = state,
		status = status,
	}
	local items2 = {}
	for k, task in props.group.tasks do
		if shouldIncludeTask(task, v) then -- inferred equivalent call
			table.insert(items2, {
				title = task.text,
				description = task.description,
				status = task.status,
				testId = `{props.testId or "build-agent-details-list"}-item-{k}`,
			})
		end
	end

	local function buildStatusMenuItems()
		local statusMenuItems = {}
		for _, item in items do
			table.insert(statusMenuItems, {
				id = item.id,
				text = item.text,
				isChecked = status == item.status,
				isDisabled = false,
			})
		end
		return statusMenuItems
	end
	local statusMenuItems = buildStatusMenuItems()

	local onActivated = React.useCallback(function()
		setIsOpen(function(flag)
			return not flag
		end)
	end, {})

	local onPressedOutside = React.useCallback(function()
		setIsOpen(false)
	end, {})

	local onActivated2 = React.useCallback(function(kind)
		setStatus(if kind ~= "All" then kind else nil)
		setIsOpen(false)
	end, {})

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-xxlarge size-full-0 auto-y padding-y-small",
		testId = props.testId or "build-agent-details-list",
	}, {
		Filters = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "col gap-small size-full-0 auto-y" },
			{
				Search = React.createElement(SearchInput, {
					LayoutOrder = 1,
					text = state,
					placeholder = searchTasks,
					onChanged = onChanged,
					width = UDim.new(1, 0),
					testId = `{props.testId or "build-agent-details-list"}-search-input`,
				}),
				Chips = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "row align-y-center gap-small size-full-0 auto-y" },
					{
						VersionChip = nil,

						StatusMenu = React.createElement(Menu, {
							LayoutOrder = 2,
							align = PopoverAlign.Start,
							isOpen = isOpen,
							items = statusMenuItems,
							onActivated = onActivated2,
							onPressedOutside = onPressedOutside,
							side = PopoverSide.Bottom,
							size = InputSize.Medium,
							width = UDim.new(0, scaledValue),
						}, {
							StatusChip = React.createElement(Chip, {
								LayoutOrder = 1,
								text = getStatusFilterText(items, status), -- inferred equivalent call
								trailing = IconName.ChevronLargeDown,
								variant = ChipVariant.Standard,
								size = ChipSize.Medium,
								onActivated = onActivated,
								testId = `{props.testId or "build-agent-details-list"}-status-filter-chip`,
							}),
						}),
					}
				),
			}
		),
		List = React.createElement(TodoList, {
			layoutOrder = 2,
			items = items2,
		}),
	})
end

-- Functions the bytecode holds but nothing creates:
do
	local function onActivated() end
end

return React.memo(AgentDetailsList)