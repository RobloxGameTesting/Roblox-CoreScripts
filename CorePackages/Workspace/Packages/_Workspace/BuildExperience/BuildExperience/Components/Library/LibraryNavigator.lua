local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Motion = require(parent.Motion)
local RoactNavigation = require(parent.RoactNavigation)
local LibraryBrowserContainer = require(script.Parent.LibraryBrowser.LibraryBrowserContainer)
local LibraryCategoryContainer = require(script.Parent.LibraryCategory.LibraryCategoryContainer)
local LibraryDetailContainer = require(script.Parent.LibraryDetail.LibraryDetailContainer)
local createBuildLibraryStore = require(BuildExperience.Stores.BuildLibrary.createBuildLibraryStore)
local LibraryCategories = require(script.Parent.LibraryCategories)
local LibraryTypes = require(script.Parent.LibraryTypes)
local LibraryWorldCutoutView = require(script.Parent.LibraryWorldCutout.LibraryWorldCutoutView)
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local function getTransitionConfig(p, p2)
	local routeName = if p2 ~= nil then p2.scene.route.routeName else nil
	local routeName2 = p.scene.route.routeName

	local isDetail = routeName2 == "Detail" or routeName == "Detail"
	if (routeName2 == "Search" or routeName == "Search") and not isDetail then
		local clone = table.clone(RoactNavigation.StackViewTransitionConfigs.FadeInPlace)
		function clone.screenInterpolator(p3)
			return {
				initialPosition = UDim2.fromScale(0, 0),
				forceHidden = p3.scene.index ~= p.index and (p2 == nil or p3.scene.index ~= p2.index),
			}
		end
		return clone
	end
	if UserGameSettings.ReducedMotion then
		return RoactNavigation.StackViewTransitionConfigs.FadeInPlace
	end
	return RoactNavigation.StackViewTransitionConfigs.SlideFromRight
end

local function BrowserScreen(props)
	local screenProps = props.screenProps
	return React.createElement(LibraryBrowserContainer, {
		onOpenItem = screenProps.onOpenItem,
		onOpenCategory = screenProps.onOpenCategory,
		library = screenProps.library,
		isReady = screenProps.isReady,
		isOpen = screenProps.isOpen,
		query = "",
		worldCutout = screenProps.worldCutout,
	})
end

local function CategoryScreen(props)
	local screenProps = props.screenProps
	local params = props.navigation.state.params
	local ref = React.useRef(screenProps.query)
	if screenProps.query ~= "" then
		ref.current = screenProps.query
	end
	return React.createElement(LibraryCategoryContainer, {
		itemKind = params.itemKind,
		categoryKey = params.categoryKey,
		folderId = params.folderId,
		query = if props.navigation.state.routeName == "Search" then ref.current else "",
		onOpenItem = screenProps.onOpenItem,
		onOpenCategory = screenProps.onOpenCategory,
		library = screenProps.library,
		isReady = screenProps.isReady,
		isOpen = screenProps.isOpen,
	})
end

local function SearchScreen(props)
	local reducedMotion = Foundation.Hooks.usePreferences().reducedMotion or UserGameSettings.ReducedMotion
	local flag = props.screenProps.query ~= ""
	local motion, fn = Motion.useMotion({ transparency = if reducedMotion then 0 else 1 })
	React.useEffect(function()
		fn(Motion.createState({ transparency = if flag then 0 else 1 }, {
			default = Motion.transition({ duration = if reducedMotion then 0 else 0.15 }),
		}))
	end, { flag, reducedMotion, fn })
	return React.createElement(Foundation.View, {
		GroupTransparency = motion.transparency,
		tag = "size-full bg-surface-0",
		testId = "Library.Search.Results",
	}, {
		Grid = React.createElement(CategoryScreen, props),
	})
end

local function DetailScreen(props)
	local screenProps = props.screenProps
	local state = props.navigation.state
	local flag = screenProps.activeRouteKey == state.key
	return React.createElement(LibraryDetailContainer, {
		isActive = screenProps.isOpen and flag,
		itemId = state.params.itemId,
		itemKind = state.params.itemKind,
		library = screenProps.library,
		isReady = screenProps.isReady,
		onBack = function()
			if flag then
				screenProps.onBack()
			end
		end,
		chatActions = screenProps.chatActions,
		resourceActions = screenProps.resourceActions,
		unavailableText = screenProps.unavailableText,
	})
end

return RoactNavigation.createAppContainer(RoactNavigation.createRobloxStackNavigator(
	{
		{ Browser = { screen = BrowserScreen } },
		{ Category = { screen = CategoryScreen } },
		{ Search = { screen = SearchScreen, navigationOptions = { transparent = true } } },
		{ Detail = { screen = DetailScreen } },
	},
	{
		initialRouteName = "Browser",
		transitionConfig = getTransitionConfig,
		defaultNavigationOptions = { absorbInputSelectable = false },
	}
))