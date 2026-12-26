local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local React = require(parent.React)
local useDrawerVisible = require(parent.Drawer).Hooks.useDrawerVisible
local appStorageJsonCacheUtils = require(parent.AppCommonLib).Utils.AppStorageJsonCacheUtils

local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")

local defineFastInt = game:DefineFastInt("FlyoutAccountSwitcherTooltipMaxShows", 1)

local function readShowCount(object, flag: boolean?, object2) -- 2 equivalent calls inferred from this helper
	local cachedJson = object:getCachedJsonForKey("FlyoutSidePanelAccountSwitcherTooltipSeen", flag)
	if typeof(cachedJson) == "number" then
		return cachedJson
	end
	local success, result = pcall(function()
		return object2:GetItem("FlyoutSidePanelAccountSwitcherTooltipSeen")
	end)
	if success and result == "" then
		return 0
	end
	return nil
end

local function writeShowCount(object, object2, value: number) -- 2 equivalent calls inferred from this helper
	local success = pcall(function()
		object:SetItem("FlyoutSidePanelAccountSwitcherTooltipSeen", HttpService:JSONEncode(value))
		object:Flush()
	end)
	if success then
		object2:getCachedJsonForKey("FlyoutSidePanelAccountSwitcherTooltipSeen", true)
	end
end

local function useAccountSwitcherTooltip(p, flag: boolean, p2, p3)
	local object = if p2 == nil then AppStorageService else p2
	local object2 = React.useMemo(function()
		if p2 == nil then
			return appStorageJsonCacheUtils.default
		end
		return appStorageJsonCacheUtils.new(object)
	end, { p2, object })
	local drawerVisible = useDrawerVisible()
	local state, setState = React.useState(function()
		return readShowCount(object2, nil, object) -- inferred equivalent call
	end)
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(false)

	React.useEffect(function()
		setState3(p.current ~= nil)
	end, { p, drawerVisible, flag })

	local v = flag and drawerVisible and state3 and not state2 and state ~= nil and state < defineFastInt

	React.useEffect(function()
		if v and state ~= nil then
			writeShowCount(object, object2, state + 1) -- inferred equivalent call
		end
	end, { v, state, object, object2 })

	React.useEffect(function()
		if not drawerVisible then
			setState2(false)
			setState(readShowCount(object2, true, object)) -- inferred equivalent call
		end
	end, { drawerVisible, object2, object })

	local callback = React.useCallback(function()
		setState2(true)
	end, {})

	local current = React.useCallback(function()
		setState2(true)
		writeShowCount(object, object2, defineFastInt) -- inferred equivalent call
	end, { object, object2 })

	if p3 ~= nil then
		p3.current = current
	end

	return v, current, callback
end

return useAccountSwitcherTooltip