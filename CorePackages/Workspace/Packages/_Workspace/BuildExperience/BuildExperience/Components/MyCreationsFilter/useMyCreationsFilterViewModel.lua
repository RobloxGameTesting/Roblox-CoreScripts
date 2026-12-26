local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorGroups = require(parent.DataHydration.CreatorGroups)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Localization = require(parent.Localization)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = Localization.Hooks.useLocalization
local useSignalState = SignalsReact.useSignalState
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local FFlagBuildExperienceFiltersSaveLabel = require(BuildExperience.Flags.FFlagBuildExperienceFiltersSaveLabel)
local FFlagBuildExperiencePreviewsTab = require(BuildExperience.Flags.FFlagBuildExperiencePreviewsTab)
local GamesFilter = require(BuildExperience.Stores.GetMyCreationsFilterStore.GamesFilter)
local GetMyCreationsFilterStore = require(BuildExperience.Stores.GetMyCreationsFilterStore)
local matchesSearchQuery = require(BuildExperience.utils.matchesSearchQuery)
local useClosableFocusRoot = require(BuildExperience.utils.useClosableFocusRoot)
local MyCreationsFilterView = require(script.Parent.MyCreationsFilterView)

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local v = { games = "MyGames" }
local list = { "All", "MyGames", "GroupGames", "SharedGames" }

local function getGroupIcon(id: number): string -- 1 equivalent call inferred from this helper
	return string.format("rbxthumb://type=GroupIcon&id=%d&w=150&h=150", id)
end

local function useMyCreationsFilterViewModel(props)
	local filterStore = props.filterStore or GetMyCreationsFilterStore()
	local filter = filterStore.useFilter()
	local creatorGroupsStore = props.creatorGroupsStore or CreatorGroups.getCreatorGroupsStore()
	local fetchGroups = React.useMemo(function()
		return (creatorGroupsStore.getAndFetchGroups("Build"))
	end, { creatorGroupsStore })
	local signalState = useSignalState(fetchGroups.data)
	local groups = if signalState ~= nil then signalState.groups else nil
	local v2 = v
	local list2 = list
	if FFlagBuildExperiencePreviewsTab then
		groups = props.groups or groups
		v2 = props.defaultFilter or v2
		list2 = props.options or list2
	end
	local v3 = {
		all = LocalizationStrings.MY_CREATIONS_FILTER_ALL,
		allGames = LocalizationStrings.MY_CREATIONS_FILTER_ALL_GAMES,
		apply = if FFlagBuildExperienceFiltersSaveLabel
			then LocalizationStrings.MY_CREATIONS_FILTER_SAVE
			else LocalizationStrings.MY_CREATIONS_FILTER_APPLY,
		games = LocalizationStrings.MY_CREATIONS_FILTER_GAMES,
		groupGames = LocalizationStrings.MY_CREATIONS_FILTER_GROUP_GAMES,
		groups = LocalizationStrings.MY_CREATIONS_FILTER_GROUPS,
		myGames = LocalizationStrings.MY_CREATIONS_FILTER_MY_GAMES,
		reset = LocalizationStrings.MY_CREATIONS_FILTER_RESET,
		searchGroups = LocalizationStrings.MY_CREATIONS_FILTER_SEARCH_GROUPS,
		sharedGames = LocalizationStrings.MY_CREATIONS_FILTER_SHARED_GAMES,
		title = LocalizationStrings.MY_CREATIONS_FILTER_TITLE,
	}
	local localization = useLocalization(v3)
	local all = localization.all
	local allGames = localization.allGames
	local groupGames = localization.groupGames
	local myGames = localization.myGames
	local sharedGames = localization.sharedGames

	local filter2, setFilter = React.useState(filter)
	local groupSearchText, setGroupSearchText = React.useState("")
	local state, setState = React.useState(false)

	local onOpenSheet = React.useCallback(function()
		setFilter(filterStore.getFilter())
		setGroupSearchText("")
		setState(true)
	end, { filterStore })

	local callback = React.useCallback(function()
		setState(false)
	end, {})

	local focusRootRef = useClosableFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isOpen = state,
		onClose = callback,
	})

	local onGamesChanged = React.useCallback(function(games: string)
		if table.find(list2, games) then
			setFilter(function(p)
				return {
					games = games,
					groupId = if games == "GroupGames" then p.groupId else nil,
				}
			end)
		end
	end, { list2 })

	local callback2 = React.useCallback(function(groupId: number)
		setFilter(function(p)
			return {
				games = "GroupGames",
				groupId = if p.groupId ~= groupId then groupId else nil,
			}
		end)
	end, {})

	local onApply = React.useCallback(function()
		filterStore.setFilter(filter2)
		setState(false)
	end, { filter2, filterStore })

	local onReset = React.useCallback(function()
		setFilter(v2)
		setGroupSearchText("")
	end, { v2 })

	local flag = groups == nil or #groups == 0

	local gamesOptions = React.useMemo(function()
		if FFlagBuildExperiencePreviewsTab then
			local labels = {
				[GamesFilter.All] = all,
				[GamesFilter.MyGames] = myGames,
				[GamesFilter.GroupGames] = groupGames,
				[GamesFilter.SharedGames] = sharedGames,
			}
			local result = {}
			for _, value in list2 do
				if not flag or value ~= GamesFilter.GroupGames then
					table.insert(result, { value = value, label = labels[value] })
				end
			end
			return result
		end

		local list = {
			{ value = "All", label = all },
			{ value = "MyGames", label = myGames },
		}
		if not flag then
			table.insert(list, { value = "GroupGames", label = groupGames })
		end
		table.insert(list, { value = "SharedGames", label = sharedGames })
		return list
	end, { all, groupGames, flag, myGames, sharedGames, list2 })

	local groupId = filter2.groupId
	local groups2 = React.useMemo(function()
		local result = {}
		if groups == nil then
			return result
		end
		for _, group in groups do
			if matchesSearchQuery(group.name, groupSearchText) then
				table.insert(result, {
					id = group.id,
					name = group.name,
					icon = getGroupIcon(group.id), -- inferred equivalent call
					isSelected = group.id == groupId,
					onActivated = function()
						callback2(group.id)
					end,
				})
			end
		end
		return result
	end, { groupSearchText, groups, callback2, groupId })

	local name
	if filter.games == "GroupGames" and filter.groupId ~= nil and groups ~= nil then
		for _, group in groups do
			if group.id == filter.groupId then
				name = group.name
				break
			end
		end
	end

	local label
	if name ~= nil then
		label = name
	elseif filter.games == "MyGames" then
		label = myGames
	elseif filter.games == "GroupGames" then
		label = groupGames
	elseif filter.games == "SharedGames" then
		label = sharedGames
	else
		label = allGames
	end

	return {
		LayoutOrder = props.LayoutOrder,
		label = label,
		onOpenSheet = onOpenSheet,
		isSheetOpen = state,
		onSheetClosed = callback,
		focusRootRef = focusRootRef,
		titleText = localization.title,
		gamesLegend = localization.games,
		gamesOptions = gamesOptions,
		selectedGames = filter2.games,
		onGamesChanged = onGamesChanged,
		isGroupsVisible = filter2.games == "GroupGames" and groups ~= nil and #groups > 0,
		groupsLegend = localization.groups,
		groupSearchText = groupSearchText,
		groupSearchPlaceholder = localization.searchGroups,
		onGroupSearchTextChanged = setGroupSearchText,
		groups = groups2,
		applyText = localization.apply,
		resetText = localization.reset,
		onApply = onApply,
		onReset = onReset,
		testId = props.testId,
	}
end

return useMyCreationsFilterViewModel