local musicPicker = script:FindFirstAncestor("MusicPicker")
local parent = musicPicker.Parent

local React = require(parent.React)

local MusicPickerContext = require(musicPicker.Context.MusicPickerContext)
local MusicPickerView = require(musicPicker.Components.MusicPickerView)
local useMusicPickerViewModel = require(musicPicker.Hooks.useMusicPickerViewModel)
local useMusicPickerAnalytics = require(musicPicker.Hooks.useMusicPickerAnalytics)
local MusicPickerTypes = require(musicPicker.Types.MusicPickerTypes)

local function MusicPickerBase(props)
	local musicPickerViewModel = useMusicPickerViewModel({
		tabs = props.tabs,
		onQueryChanged = props.onQueryChanged,
		onTabChanged = props.onTabChanged,
		initialQuery = props.initialQuery,
	})

	return React.createElement(MusicPickerView, {
		titleText = props.titleText,
		searchPlaceholder = props.searchPlaceholder,
		searchText = musicPickerViewModel.searchText,
		mode = musicPickerViewModel.mode,
		showTabs = props.showTabs,
		tabs = props.tabs,
		activeTabId = musicPickerViewModel.activeTabId,
		searchContent = props.searchContent,
		onSearchChanged = musicPickerViewModel.onSearchChanged,
		onSubmitSearch = musicPickerViewModel.onSubmitSearch,
		onTabSelected = musicPickerViewModel.onTabSelected,
		onClose = props.onClose,
		onSelect = props.onSelect,
		safeAreaInsets = props.safeAreaInsets,
	})
end

local function MusicPicker(props)
	local itemsById = React.useMemo(function()
		local result = {}
		for _, tab in props.tabs do
			for _, item in tab.content.items do
				result[item.id] = item
			end
		end
		for _, item in props.searchContent.items do
			result[item.id] = item
		end
		return result
	end, { props.tabs, props.searchContent })

	local musicPicker = React.useContext(MusicPickerContext)
	local musicPickerAnalytics = useMusicPickerAnalytics({
		source = props.source,
		previewingId = musicPicker.previewingId,
		savedIds = musicPicker.savedIds,
		itemsById = itemsById,
	})

	local value = React.useMemo(function()
		return {
			previewingId = musicPicker.previewingId,
			togglePreview = function(previewingId: number)
				if musicPicker.previewingId == previewingId then
					musicPickerAnalytics(previewingId)
				end
				musicPicker.togglePreview(previewingId)
			end,
			savedIds = musicPicker.savedIds,
			toggleSaved = musicPicker.toggleSaved,
			showSaveButton = musicPicker.showSaveButton,
		}
	end, { musicPicker, musicPickerAnalytics })

	return React.createElement(MusicPickerContext.Provider, { value = value }, {
		Picker = React.createElement(MusicPickerBase, props),
	})
end

return MusicPicker