local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local RobloxAppLocales = require(parent.RobloxAppLocales)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildExperienceUpdateVerbiage = require(BuildExperience.Flags.FFlagBuildExperienceUpdateVerbiage)

local FIntBuildExperienceVersionHistoryLoadMoreViewportPercent = require(BuildExperience.Flags.FIntBuildExperienceVersionHistoryLoadMoreViewportPercent)
local LatestVersionCardView = require(script.Parent.LatestVersionCard.LatestVersionCardView)
local LiveVersionCardView = require(script.Parent.LiveVersionCard.LiveVersionCardView)
local RestoreVersionDialog = require(script.Parent.RestoreVersionDialog)
local VersionHistoryCard = require(script.Parent.VersionHistoryCard)
local VersionHistorySection = require(script.Parent.VersionHistorySection)
local useScrollEndReached = require(script.Parent.useScrollEndReached)
local VersionHistoryUtils = require(script.Parent.VersionHistoryUtils)
local useScrollPerformanceTracker = require(BuildExperience.Telemetry.useScrollPerformanceTracker)

local Checkbox = Foundation.Checkbox
local Sheet = Foundation.Sheet
local Text = Foundation.Text
local View = Foundation.View
local useLocalization = Localization.Hooks.useLocalization
local useScaledValue = Foundation.Hooks.useScaledValue

local VERSION_HISTORY_VERSIONS_TITLE = LocalizationStrings.VERSION_HISTORY_VERSIONS_TITLE

local function VersionHistoryContent(props)
	useScrollPerformanceTracker("LuaApp_Build_VersionHistory_Scroll", props.scrollingFrameRef)
	useScrollEndReached(
		props.scrollingFrameRef,
		FIntBuildExperienceVersionHistoryLoadMoreViewportPercent / 100,
		props.onEndReached
	)

	return React.createElement(Sheet.Content, { scrollingFrameRef = props.scrollingFrameRef }, props.children)
end

local function VersionHistoryBottomSheet(props)
	local testId = props.testId or "version-history-bottom-sheet"
	local ref = React.useRef(nil)
	local scrollingFrameRef = props.scrollingFrameRef or ref
	local state, setState = React.useState(nil)
	local isLoading, setIsLoading = React.useState(false)
	local isChecked, setIsChecked = React.useState(true)
	local localization = useLocalization({
		allVersions = LocalizationStrings.VERSION_HISTORY_ALL_VERSIONS,
		hideAutosaved = LocalizationStrings.VERSION_HISTORY_HIDE_AUTOSAVED,
		published = LocalizationStrings.VERSION_HISTORY_PUBLISHED,
		title = VERSION_HISTORY_VERSIONS_TITLE,
	})
	local localizationRoact
	if FFlagBuildExperienceUpdateVerbiage then
		localizationRoact = React.useContext(Localization.LocalizationRoactContext)
	end

	local hideAutosaved = localization.hideAutosaved
	local title = localization.title
	local onClose = React.useCallback(function()
		setState(nil)
		props.onClose()
	end, { props.onClose })

	local callback = React.useCallback(function(p)
		setState(p)
	end, {})

	local onCancel = React.useCallback(function()
		if isLoading then
			return
		end
		setState(nil)
	end, { isLoading })

	local onRestore = React.useCallback(
		function()
			if state == nil then
				return
			end
			if props.isRestoreDisabled or isLoading then
				return
			end
			setIsLoading(true)
			local result = props.onRestore(state)
			if result == nil then
				setIsLoading(false)
				return
			end

			result:andThen(function()
				setIsLoading(false)
				setState(nil)
				if props.onRestoreStarted ~= nil then
					props.onRestoreStarted()
				end
			end)
				:catch(function()
					setIsLoading(false)
				end)
		end,
		{
			state,
			props.isRestoreDisabled,
			props.onRestore,
			props.onRestoreStarted,
			isLoading,
		}
	)

	local children = React.useMemo(
		function()
			local children = {}

			local hasLatestVersion = props.latestVersion ~= nil
			if hasLatestVersion then
				children.LatestVersionCard = React.createElement(LatestVersionCardView, props.latestVersion)
			end
			for layoutOrder, entry in props.entries do
				if hasLatestVersion and layoutOrder == 1 then
					continue
				end
				if not isChecked or not entry.isAutosaved then
					local testId2 = `{testId}-card-{entry.id}`
					children[entry.id] = React.createElement(VersionHistoryCard, {
						layoutOrder = layoutOrder,
						versionLabel = entry.versionLabel,
						title = entry.title,
						description = entry.description,
						badgeText = entry.badgeText,
						isRestoreDisabled = props.isRestoreDisabled,
						onRestore = function()
							callback(entry)
						end,
						testId = testId2,
					})
				end
			end
			return children
		end,
		{
			props.entries,
			props.isRestoreDisabled,
			props.latestVersion,
			isChecked,
			callback,
			testId,
		}
	)
	local autosaveFilter = React.createElement(
		View,
		{ LayoutOrder = 1, tag = "row size-full-0 auto-y" },
		{
			Checkbox = React.createElement(Checkbox, {
				label = hideAutosaved,
				isChecked = isChecked,
				onActivated = setIsChecked,
				testId = `{testId}-autosave-filter`,
			}),
		}
	)
	local status
	if props.statusText then
		status = React.createElement(Text, {
			LayoutOrder = 2,
			Text = props.statusText,
			tag = "size-full-0 auto-y padding-bottom-medium text-body-medium text-wrap text-align-x-left content-default",
		})
	end

	local cards = React.createElement(
		View,
		{ LayoutOrder = 3, tag = "col gap-medium size-full-0 auto-y padding-bottom-large" },
		children
	)
	local children2 = {
		AutosaveFilter = autosaveFilter,
		Status = status,
		Cards = cards,
	}

	local allVersions = localization.allVersions
	local published = localization.published
	local scaledValue = useScaledValue(32)
	local children3 = {
		Sections = React.createElement(View, {
			layout = {
				FillDirection = Enum.FillDirection.Vertical,
				Padding = UDim.new(0, scaledValue),
			},
			tag = "col size-full-0 auto-y",
			testId = `{testId}-sections`,
		}, {
			Published = if props.liveVersion
				then React.createElement(VersionHistorySection, {
					layoutOrder = 1,
					title = published,
					testId = `{testId}-published`,
				}, {
					LiveVersionCard = React.createElement(LiveVersionCardView, props.liveVersion),
				})
				else nil,

			AllVersions = React.createElement(VersionHistorySection, {
				layoutOrder = 2,
				title = allVersions,
				testId = `{testId}-all-versions`,
			}, children2),
		}),
	}

	return React.createElement(React.Fragment, nil, {
		Sheet = React.createElement(Sheet.Root, {
			isOpen = props.isOpen == nil or props.isOpen,
			snapPoints = { 0.5, 1 },
			defaultSnapPointIndex = 2,
			onClose = onClose,
			testId = testId,
		}, {
			Header = React.createElement(
				Sheet.Header,
				{ hasCloseAffordance = true },
				{
					Title = React.createElement(Text, {
						LayoutOrder = 1,
						Text = title,
						tag = {
							["shrink auto-xy text-wrap text-align-x-left content-emphasis"] = true,
							["text-heading-medium"] = true,
						},
					}),
				}
			),
			Content = React.createElement(VersionHistoryContent, {
				scrollingFrameRef = scrollingFrameRef,
				onEndReached = props.onEndReached,
			}, children3),
		}),
		RestoreDialog = if state
			then React.createElement(RestoreVersionDialog, {
				isOpen = true,
				title = if FFlagBuildExperienceUpdateVerbiage and localizationRoact
					then localizationRoact:Format(LocalizationStrings.VERSION_HISTORY_RESTORE_DIALOG_TITLE, {
						VERSION = VersionHistoryUtils.formatVersionNumber(
							state.versionNumber,
							localizationRoact
						),
					})
					else state.versionLabel,
				description = if FFlagBuildExperienceUpdateVerbiage and localizationRoact
					then localizationRoact:Format(LocalizationStrings.VERSION_HISTORY_RESTORE_DIALOG_DESCRIPTION, {
						VERSION = VersionHistoryUtils.formatVersionNumber(
							state.versionNumber,
							localizationRoact
						),
						CREATED_DATE = VersionHistoryUtils.formatDate(
							state.createdTime,
							localization[Localization.RobloxLocaleIdKey]
						),
					})
					else state.description,
				isLoading = isLoading,
				onRestore = onRestore,
				onCancel = onCancel,
			})
			else nil,
	})
end

return VersionHistoryBottomSheet