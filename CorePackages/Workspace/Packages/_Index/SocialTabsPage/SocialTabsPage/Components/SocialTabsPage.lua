local socialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = socialTabsPage.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local FullscreenPageWithSafeArea = require(parent.AppBlox).FullscreenPageWithSafeArea
local useNavigation = require(parent.Navigation).useNavigation
local Display = require(parent.Display)
local useSignalState = require(parent.SignalsReact).useSignalState
local FFlagSocialTabsPageDockedPanelSafeArea = require(parent.SharedFlags).FFlagSocialTabsPageDockedPanelSafeArea
local FFlagSocialTabsPageSplitPaneLayout = require(parent.SharedFlags).FFlagSocialTabsPageSplitPaneLayout

local SocialTabsHeader = require(socialTabsPage.Components.SocialTabsHeader)
local SocialTabBar = require(socialTabsPage.Components.SocialTabBar)
local SocialTabsContext = require(socialTabsPage.Contexts.SocialTabsContext)
local useLocalizedTabs = require(socialTabsPage.Hooks.useLocalizedTabs)

local Types = require(socialTabsPage.Common.Types)

local function SocialTabsPageComponent(props)
	local renderNavigator = props.renderNavigator
	local renderHeader = props.renderHeader
	local tabConfig = props.tabConfig
	local profileId = props.profileId
	local title = props.title
	local initialTabId = props.initialTabId
	local pageWidth = props.pageWidth
	local fillContainer = if FFlagSocialTabsPageSplitPaneLayout then props.fillContainer else nil
	local topInset = if FFlagSocialTabsPageSplitPaneLayout then props.topInset else nil
	local hideBackButton = if FFlagSocialTabsPageSplitPaneLayout then props.hideBackButton else nil

	local value = React.useMemo(function()
		return {
			profileId = profileId,
			title = title,
		}
	end, { profileId, title })

	local tabs = useLocalizedTabs(tabConfig)
	local tokens = useTokens()
	local navigation = useNavigation()

	local signalState
	if FFlagSocialTabsPageDockedPanelSafeArea then
		signalState = useSignalState(Display.GetDisplayStore().getDeviceSafePadding)
	end

	local ref = React.useRef(false)

	local onActivated = React.useCallback(function()
		navigation.goBack()
	end, { navigation })

	React.useEffect(function()
		if ref.current then
			return
		end

		if not initialTabId or #tabConfig == 0 then
			return
		end

		local found = false
		for _, value in tabConfig do
			if value.id == initialTabId then
				found = true
				break
			end
		end

		local id = if found then initialTabId else tabConfig[1].id
		local routeName = navigation.state.routes[navigation.state.index].routeName

		if routeName ~= id then
			navigation.navigate(id)
		end

		ref.current = true
	end, { initialTabId, tabConfig, navigation })

	local element = React.createElement(View, {
		tag = "col size-full",
		padding = if topInset then { top = UDim.new(0, topInset) } else nil,
	}, {
		HeaderSection = React.createElement(
			View,
			{ tag = "col size-full-0 auto-y bg-surface-0", LayoutOrder = 1 },
			{
				Header = if renderHeader
					then renderHeader()
					else React.createElement(SocialTabsHeader, {
						layoutOrder = 1,
						hideBackButton = hideBackButton,
					}),
				TabBar = React.createElement(SocialTabBar, {
					layoutOrder = 2,
					tabs = tabs,
				}),
			}
		),

		TabContent = React.createElement(
			View,
			{ tag = "fill size-full-0", LayoutOrder = 2 },
			{ Navigator = renderNavigator() }
		),
	})
	local color3, transparency, children

	if pageWidth ~= nil then
		local stateLayer = { affordance = StateLayerAffordance.None }

		color3 = tokens.Color.Surface.Surface_0.Color3
		transparency = 1
		children = {
			ScrimClickHandler = React.createElement(View, {
				tag = "size-full",
				stateLayer = stateLayer,
				onActivated = onActivated,
			}, {
				Panel = React.createElement(View, {
					tag = {
						["col anchor-top-right bg-surface-0"] = true,
						["position-top-right padding-top-xxlarge"] = not FFlagSocialTabsPageDockedPanelSafeArea,
					},
					Position = if FFlagSocialTabsPageDockedPanelSafeArea
						then UDim2.new(1, signalState.right, 0, -signalState.top)
						else nil,

					Size = if FFlagSocialTabsPageDockedPanelSafeArea
						then UDim2.new(0, pageWidth, 1, signalState.top + signalState.bottom)
						else UDim2.new(0, pageWidth, 1, 0),
					padding = if FFlagSocialTabsPageDockedPanelSafeArea
						then {
							top = UDim.new(0, signalState.top + tokens.Padding.XXLarge),
							right = UDim.new(0, signalState.right),
							bottom = UDim.new(0, signalState.bottom),
						}
						else nil,

					stateLayer = stateLayer,
					onActivated = function() end,
				}, { Content = element }),
			}),
		}
	else
		color3 = tokens.Color.Surface.Surface_0.Color3
		transparency = tokens.Color.Surface.Surface_0.Transparency
		children = { SocialTabsPageContent = element }
	end

	return React.createElement(SocialTabsContext.Provider, { value = value }, {
		Page = React.createElement(FullscreenPageWithSafeArea, {
			includeStatusBar = true,
			useFullScalePage = fillContainer,
			BackgroundColor3 = color3,
			BackgroundTransparency = transparency,
		}, children),
	})
end

return SocialTabsPageComponent