local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useSetDrawerVisible = require(parent.Drawer).Hooks.useSetDrawerVisible
local getDrawerVisibleStore = require(parent.Drawer).Stores.GetDrawerVisibleStore
local SharedFlags = require(parent.SharedFlags)
local FFlagUseSignalsForAppTopBanner = SharedFlags.FFlagUseSignalsForAppTopBanner

local useSignalState = if FFlagUseSignalsForAppTopBanner then require(parent.SignalsReact).useSignalState else nil

local getAppTopBannerStore =
	if FFlagUseSignalsForAppTopBanner then require(parent.AppTopBanner).GetAppTopBannerStore else nil

local function useDismissFlyoutOnPartyTopBanner()
	local setDrawerVisible = useSetDrawerVisible()

	local current = if FFlagUseSignalsForAppTopBanner
		then useSignalState(getAppTopBannerStore(false).getExpanded)
		else useSelector(function(p)
			return if p.AppTopBanner then p.AppTopBanner.expanded else false
		end)

	local ref = React.useRef(current)

	React.useEffect(function()
		local getDrawerVisible = getDrawerVisibleStore(false).getDrawerVisible
		local drawerVisible = getDrawerVisible()
		if drawerVisible and ref.current and not current then
			setDrawerVisible(false)
		end
		ref.current = current
	end, { current, setDrawerVisible })
end

return useDismissFlyoutOnPartyTopBanner