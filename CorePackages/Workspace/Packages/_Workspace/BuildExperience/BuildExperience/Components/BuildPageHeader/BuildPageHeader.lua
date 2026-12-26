local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Display = require(parent.Display)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local UIBlox = require(parent.UIBlox)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildUpdatedSearchUXForGA = require(BuildExperience.Flags.FFlagBuildUpdatedSearchUXForGA)
local useThemeBackground = require(parent.ThemeBackground).useThemeBackground

local HeaderBar = UIBlox.App.Bar.HeaderBar
local Button = Foundation.Button
local IconButton = Foundation.IconButton
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local useScaledValue = Foundation.Hooks.useScaledValue
local useTokens = Foundation.Hooks.useTokens

local FlyoutSidePanelIXP = require(parent.SharedExperimentDefinition).FlyoutSidePanelIXP
local flyoutLeftHeader = require(parent.FlyoutSidePanel).Components.FlyoutLeftHeader
local SearchBarContainer = require(BuildExperience.Components.SearchBar.SearchBarContainer)
local useBuildPageHeaderSearch = require(script.Parent.useBuildPageHeaderSearch)
local GetSearchQueryStore = require(BuildExperience.Stores.GetSearchQueryStore)
local createSearchQueryStore = require(BuildExperience.Stores.GetSearchQueryStore.createSearchQueryStore)

local defineFastInt = game:DefineFastInt("BuildSearchBarWidth", 400)

local function renderFlyoutLeftHeader(titleText: string?)
	return React.createElement(flyoutLeftHeader, {
		titleText = titleText,
		isRobloxLogoEnabled = false,
		isFlyoutEntrypointEnabled = FlyoutSidePanelIXP.isFlyoutSidePanelEnabled(),
		isAlternateEntryPointEnabled = FlyoutSidePanelIXP.isAlternateEntryPointEnabled(),
	})
end

local function renderEmptyRight()
	return nil
end

local function HeaderSearch(props)
	local scaledValue = useScaledValue(defineFastInt)
	local size_2200 = useTokens().Size.Size_2200
	local searchQueryStore = props.searchQueryStore
	local isSearchActive = searchQueryStore.useIsSearchActive()
	local query = SignalsReact.useSignalBinding(searchQueryStore.getDraftQuery)
	local localization = useLocalization({
		searchbarPlaceholder = "Feature.Build.Label.SearchGames",
		cancelText = "Feature.Build.Action.Cancel",
	})

	if not FFlagBuildUpdatedSearchUXForGA then
		React.useEffect(function()
			return function()
				searchQueryStore.setIsSearchActive(false)
			end
		end, { searchQueryStore })
	end

	return React.createElement(
		View,
		{ tag = "row align-y-center gap-small size-full", testId = "BuildPageHeader.CenterSearchContainer" },
		{
			LeftSpacer = React.createElement(View, {
				LayoutOrder = 1,
				tag = "fill size-0-full",
			}),
			SearchBarContainer = React.createElement(View, {
				LayoutOrder = 2,
				Size = UDim2.new(0, scaledValue, 1, 0),
				tag = "row align-y-center shrink",
			}, {
				SearchBar = React.createElement(SearchBarContainer, {
					clear = searchQueryStore.clear,

					onDismiss = searchQueryStore.endSearch,
					onFocusGained = searchQueryStore.beginSearch,
					onFocusLost = searchQueryStore.endSearchIfEmpty,
					placeholder = localization.searchbarPlaceholder,
					query = query,
					setQuery = searchQueryStore.setQuery,
				}),
			}),
			RightContainer = React.createElement(
				View,
				{ LayoutOrder = 3, tag = "row align-y-center fill size-0-full" },
				{
					Cancel = if isSearchActive
						then React.createElement(Button, {
							width = UDim.new(0, size_2200),
							text = localization.cancelText,
							variant = ButtonVariant.Utility,
							size = InputSize.Medium,
							onActivated = searchQueryStore.endSearch,
							testId = "BuildPageHeader.SearchCancelButton",
						})
						else nil,
				}
			),
		}
	)
end

local function HeaderCenter(props)
	local displayStore = Display.GetDisplayStore(false)
	local signalState = SignalsReact.useSignalState(displayStore.getDisplaySize)

	if signalState == Enum.DisplaySize.Small then
		return nil
	end

	return React.createElement(HeaderSearch, {
		searchQueryStore = props.searchQueryStore or GetSearchQueryStore(),
	})
end

local function CompactHeaderSearch(props)
	local searchQueryStore = props.searchQueryStore
	local query = SignalsReact.useSignalBinding(searchQueryStore.getDraftQuery)
	local localization = useLocalization({
		searchbarPlaceholder = LocalizationStrings.BUILD_SEARCH_PLACEHOLDER,
	})

	return React.createElement(React.Fragment, nil, {
		Back = React.createElement(IconButton, {
			LayoutOrder = 1,
			icon = IconName.ChevronLargeLeft,
			isCircular = true,
			onActivated = searchQueryStore.endSearch,
			size = InputSize.Medium,
			testId = "BuildPageHeader.SearchBackButton",
			variant = ButtonVariant.Utility,
		}),
		SearchBarContainer = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "fill auto-y" },
			{
				SearchBar = React.createElement(SearchBarContainer, {
					clear = searchQueryStore.clear,
					onFocusGained = searchQueryStore.beginSearch,
					placeholder = localization.searchbarPlaceholder,
					query = query,
					setQuery = searchQueryStore.setQuery,
					shouldFocus = props.shouldFocus,
				}),
			}
		),
	})
end

local function BuildPageHeader(props)
	local localization = useLocalization({ title = LocalizationStrings.BUILD_HEADER_TITLE })
	local title = localization.title
	local hasThemeBackground = useThemeBackground() ~= nil
	local flyoutSidePanelEnabled = FlyoutSidePanelIXP.isFlyoutSidePanelEnabled()
	local searchQueryStore = props.searchQueryStore or GetSearchQueryStore()
	local displayStore = Display.GetDisplayStore(false)
	local signalState = SignalsReact.useSignalState(displayStore.getDisplaySize)
	local isSmall = signalState == Enum.DisplaySize.Small

	local hasOnOpenSearch = isSmall and props.onOpenSearch ~= nil

	local v = FFlagBuildUpdatedSearchUXForGA and isSmall

	local buildPageHeaderSearch
	if FFlagBuildUpdatedSearchUXForGA then
		buildPageHeaderSearch = useBuildPageHeaderSearch({ searchQueryStore = searchQueryStore, isCompact = isSmall })
	end

	local renderCenter = if not isSmall
		then function()
			return React.createElement(HeaderCenter, { searchQueryStore = searchQueryStore })
		end
		else nil

	local renderRight = if hasOnOpenSearch
		then function()
			return React.createElement(
				View,
				{ tag = "row align-y-center gap-medium auto-xy", testId = "BuildPageHeader.RightActions" },
				{
					Search = if hasOnOpenSearch
						then React.createElement(IconButton, {
							LayoutOrder = 1,
							icon = IconName.MagnifyingGlass,
							isCircular = true,
							onActivated = props.onOpenSearch,
							size = InputSize.Medium,
							testId = "BuildPageHeader.SearchButton",
							variant = ButtonVariant.Utility,
						})
						else nil,
				}
			)
		end
		else renderEmptyRight

	local headerBar = React.createElement(HeaderBar, {
		barHeight = props.height,
		isTitleCentered = false,
		paddingLeft = UDim.new(0, 0),
		paddingRight = UDim.new(0, 0),
		renderLeft = if flyoutSidePanelEnabled
			then function()
				return renderFlyoutLeftHeader(title)
			end
			else nil,

		title = if flyoutSidePanelEnabled then nil else title,
		renderCenter = renderCenter,
		renderRight = renderRight,
		backgroundTransparency = if v or hasThemeBackground then 1 else nil,
	})

	local createElement = React.createElement

	local tag

	if FFlagBuildUpdatedSearchUXForGA then
		tag = {
			["size-full-0 auto-y"] = true,

			["composition-content-header"] = not v,
			["bg-surface-0"] = v and not hasThemeBackground,
		}
	else
		tag = "composition-content-header size-full-0 auto-y"
	end

	local props2 = {
		LayoutOrder = props.LayoutOrder,
		ZIndex = 3,
		ref = if FFlagBuildUpdatedSearchUXForGA then buildPageHeaderSearch.headerRef else nil,

		tag = tag,
		Size = UDim2.new(1, 0, 0, props.height),
		testId = "BuildPageHeader",
	}
	local children

	if v then
		children = {
			DefaultBar = React.createElement(
				View,
				{
					GroupTransparency = buildPageHeaderSearch.fadeProgress,
					Visible = buildPageHeaderSearch.fadeProgress:map(function(value: number)
						return value < 1
					end),
					tag = "composition-content-header size-full",
					testId = "BuildPageHeader.DefaultBar",
				},
				{ HeaderBar = headerBar }
			),
			CompactSearch = React.createElement(
				View,
				{
					GroupTransparency = buildPageHeaderSearch.fadeProgress:map(function(value: number)
						return 1 - value
					end),

					Visible = if buildPageHeaderSearch.isCompactSearchOpen
						then true
						else buildPageHeaderSearch.fadeProgress:map(function(value: number)
							return value > 0
						end),
					ZIndex = 2,
					tag = "composition-content-header row align-y-center gap-small size-full",
					testId = "BuildPageHeader.CompactSearchContainer",
				},
				{
					Content = React.createElement(CompactHeaderSearch, {
						searchQueryStore = searchQueryStore,
						shouldFocus = buildPageHeaderSearch.isCompactSearchOpen and props.isFocused,
					}),
				}
			),
		}
	else
		children = { HeaderBar = headerBar }
	end

	return createElement(View, props2, children)
end

return BuildPageHeader