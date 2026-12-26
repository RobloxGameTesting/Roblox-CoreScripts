local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local IconButton = Foundation.IconButton
local IconName = Foundation.Enums.IconName
local ButtonSize = Foundation.Enums.ButtonSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local useTokens = Foundation.Hooks.useTokens

local useDeviceInsets = require(parent.Responsive).useDeviceInsets
local AppPage = require(parent.RobloxAppEnums).AppPage
local NavigationRodux = require(parent.NavigationRodux)
local Selectors = NavigationRodux.Selectors
local NavigateBack = NavigationRodux.Thunks.NavigateBack
local PeekViewState = require(parent.PeekView).PeekViewState

local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local SharedFlags = require(parent.SharedFlags)
local FFlagUseNavigationSelectors = SharedFlags.FFlagUseNavigationSelectors
local FFlagSignalsNavP3fGameDetails = SharedFlags.FFlagSignalsNavP3fGameDetails
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch
local FFlagFixOverlayTopInsetForDeviceSafeInsets = SharedFlags.FFlagFixOverlayTopInsetForDeviceSafeInsets
local shouldUseDeviceSafeInsets = require(parent.Display).shouldUseDeviceSafeInsets

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local useSignalState = require(parent.SignalsReact).useSignalState
local createComputed = require(parent.Signals).createComputed
local GetLegacyNavigationStore = require(parent.NavigationRodux).GetLegacyNavigationStore

local ExperienceDetailsPageUtils = require(script.Parent.ExperienceDetailsPageUtils)

local function PeekViewTopBar(props)
	local pageProps = props.pageProps
	local onClose = props.onClose

	local dispatch = useDispatch()
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()

	local v = if FFlagSignalsNavP3fGameDetails
		then useSignalState((React.useMemo(function()
			local legacyNavigationStore = GetLegacyNavigationStore(false)
			return createComputed(function(p): boolean
				local currentLegacyRoute = legacyNavigationStore.getCurrentLegacyRoute(p)
				local count = 0
				if currentLegacyRoute then
					for i = 1, #currentLegacyRoute do
						if currentLegacyRoute[i].name == AppPage.GameDetail then
							count += 1
							if count > 1 then
								return true
							end
						end
					end
				end
				return false
			end)
		end, {})))
		else useSelector(function(p): boolean
			local history
			if FFlagUseNavigationSelectors then
				history = Selectors.selectLegacyHistory(p)
			else
				history = p.Navigation.history
			end
			local v = history and history[#history]
			local count = 0
			if v then
				for i = 1, #v do
					if v[i].name == AppPage.GameDetail then
						count += 1
						if count > 1 then
							return true
						end
					end
				end
			end
			return false
		end)

	React.useEffect(function()
		return function()
			if not v then
				dispatch({ type = "SetGameDetailsPeekViewState", viewState = PeekViewState.Closed })
			end
		end
	end, { dispatch, v })

	local result = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(pageProps, "showBackButton")

	local v2 = if result ~= nil then result else v

	local onActivated = React.useCallback(function()
		if v2 then
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.back()
			else
				dispatch(NavigateBack())
			end
		else
			onClose()
		end
	end, { v2, dispatch, onClose })

	return React.createElement(View, {
		tag = "row align-y-center size-full",
		padding = {
			top = UDim.new(
				0,
				if FFlagFixOverlayTopInsetForDeviceSafeInsets and shouldUseDeviceSafeInsets then 0 else deviceInsets.top
			),
			left = UDim.new(0, tokens.Padding.Large),
		},
	}, {
		NavButton = React.createElement(IconButton, {
			icon = if v2 then IconName.ChevronLargeLeft else IconName.X,
			variant = ButtonVariant.Utility,
			size = ButtonSize.Medium,
			isCircular = true,
			onActivated = onActivated,
			testId = "--discovery-edp-iconbutton-peekview-nav",
		}),
	})
end

return React.memo(PeekViewTopBar)