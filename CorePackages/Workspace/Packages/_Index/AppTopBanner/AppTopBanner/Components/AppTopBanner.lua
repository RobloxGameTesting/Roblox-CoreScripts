local appTopBanner = script:FindFirstAncestor("AppTopBanner")
local parent = appTopBanner.Parent

local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local SharedFlags = require(parent.SharedFlags)
local FFlagUseSignalsForAppTopBanner = SharedFlags.FFlagUseSignalsForAppTopBanner

local useSignalState = if FFlagUseSignalsForAppTopBanner then require(parent.SignalsReact).useSignalState else nil

local GetAppTopBannerStore =
	if FFlagUseSignalsForAppTopBanner then require(appTopBanner.Stores.GetAppTopBannerStore) else nil

local useTokens = Foundation.Hooks.useTokens

local AppTopBannerType = require(appTopBanner.Enums.AppTopBannerType)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local v = {
	contentMaps = {},
	deviceStatusBarHeight = 0,
}

local function AppTopBanner(props)
	props = Cryo.Dictionary.join(v, props)

	local tokens = useTokens()

	local state, setState = React.useState(0)

	local appTopBannerStore = if FFlagUseSignalsForAppTopBanner then GetAppTopBannerStore(false) else nil
	local v2, props2, onActivated, v3, v4

	if FFlagUseSignalsForAppTopBanner then
		v2 = useSignalState(appTopBannerStore.getExpanded)
		props2 = useSignalState(appTopBannerStore.getAppTopBannerContentProps)
		onActivated = useSignalState(appTopBannerStore.getOnAppTopBannerClick).callback
		v3 = useSignalState(appTopBannerStore.getAppTopBannerContentHeight)
		v4 = useSignalState(appTopBannerStore.getIsDisabled)
	else
		local callback = React.useCallback(function(p)
			return if p.AppTopBanner then p.AppTopBanner.expanded else false
		end, {})
		v2 = useSelector(callback)
		local callback2 = React.useCallback(function(p)
			return p.AppTopBanner and p.AppTopBanner.appTopBannerContentProps
		end, {})
		props2 = useSelector(callback2)
		local callback3 = React.useCallback(function(p)
			return p.AppTopBanner and p.AppTopBanner.onAppTopBannerClick
		end, {})
		onActivated = useSelector(callback3)
		local callback4 = React.useCallback(function(p)
			return p.AppTopBanner and p.AppTopBanner.appTopBannerContentHeight
		end, {})
		v3 = useSelector(callback4)
		local callback5 = React.useCallback(function(p)
			return if p.AppTopBanner then p.AppTopBanner.isDisabled else false
		end, {})
		v4 = useSelector(callback5)
	end

	React.useEffect(
		function()
			if v2 and not v4 then
				setState(v3 + props.deviceStatusBarHeight)
			else
				setState(0)
			end
		end,
		{
			v3,
			v2,
			props.deviceStatusBarHeight,
			v4,
		}
	)

	local key = if FFlagUseSignalsForAppTopBanner
		then useSignalState(appTopBannerStore.getAppTopBannerType)
		else useSelector((React.useCallback(function(p)
			return if p.AppTopBanner then p.AppTopBanner.appTopBannerType else AppTopBannerType.None
		end, {})))

	local contentMap = props.contentMaps[key]

	local children = React.createElement(Foundation.View, {
		Size = UDim2.new(1, 0, 0, state),
		backgroundStyle = tokens.Color.Extended.Green.Green_800,
		onActivated = onActivated,
		padding = {
			left = UDim.new(0, tokens.Padding.XLarge),
			right = UDim.new(0, tokens.Padding.XLarge),
			top = UDim.new(0, props.deviceStatusBarHeight),
		},
	}, {
		content = if contentMap then React.createElement(contentMap, props2) else nil,
	})

	if state > 0 and not v4 then
		return (React.createElement(
			FocusRoot,
			{ surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.Auxiliary },
			children
		))
	end
	return nil
end

return React.memo(AppTopBanner)