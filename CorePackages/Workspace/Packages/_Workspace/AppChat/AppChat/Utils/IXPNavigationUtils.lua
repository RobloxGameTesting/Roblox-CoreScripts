local IXPService = game:GetService("IXPService")
local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local Navigation = require(parent.Navigation)
local useNavigation = Navigation.useNavigation

local IXPNavigationUtils = {}

IXPNavigationUtils.ExposureKind = {
	FlagLinked = "FlagLinked",
	BrowserTracker = "BrowserTracker",
	UserLayer = "UserLayer",
	Creator = "Creator",
}

local functions = {
	remove = function() end,
}

local keys = {
	[IXPNavigationUtils.ExposureKind.FlagLinked] = "LogFlagLinkedUserLayerExposure",
	[IXPNavigationUtils.ExposureKind.BrowserTracker] = "LogBrowserTrackerLayerExposure",
	[IXPNavigationUtils.ExposureKind.UserLayer] = "LogUserLayerExposure",
	[IXPNavigationUtils.ExposureKind.Creator] = "LogCreatorLayerExposure",
}

local v = IXPService

local function normalizeLayers(value) -- 1 equivalent call inferred from this helper
	if type(value) == "string" then
		return { value }
	end
	return value
end

local function isAnyFlagEnabled(flags) -- 3 equivalent calls inferred from this helper
	if flags == nil then
		return true
	end

	if type(flags) == "boolean" then
		return flags
	end

	for _, flag in flags do
		if flag then
			return true
		end
	end

	return false
end

local function logExposure(layers, kind)
	local key = kind or IXPNavigationUtils.ExposureKind.FlagLinked

	for _, layer in layers do
		local key2 = keys[key]
		local fn = if key2 then v[key2] else nil
		if fn then
			fn(v, layer)
		end
	end
end

function IXPNavigationUtils.createExposureHandler(value, p)
	local layers = normalizeLayers(value) -- inferred equivalent call
	local flags = if p then p.flags else nil
	local kind = if p then p.kind else nil

	return function()
		if isAnyFlagEnabled(flags) then -- inferred equivalent call
			logExposure(layers, kind)
		end
	end
end

function IXPNavigationUtils.useExposureOnFocus(value, p)
	local navigation = useNavigation()
	local flags = if p then p.flags else nil
	local kind = if p then p.kind else nil

	React.useEffect(function()
		if not navigation or not isAnyFlagEnabled(flags) then -- inferred equivalent call
			return nil
		end

		local exposureHandler = IXPNavigationUtils.createExposureHandler(value, {
			flags = flags,
			kind = kind,
		})
		local listener = navigation.addListener(RoactNavigation.Events.WillFocus, exposureHandler)

		if navigation.isFocused and navigation.isFocused() then
			exposureHandler()
		end

		return function()
			listener.remove()
		end
	end, { navigation, value, flags, kind })
end

function IXPNavigationUtils.registerExposureOnFocus(p, value, p2)
	if not p then
		return functions
	end

	if not isAnyFlagEnabled(if p2 then p2.flags else nil) then -- inferred equivalent call
		return functions
	end

	return p.addListener(
		RoactNavigation.Events.WillFocus,
		IXPNavigationUtils.createExposureHandler(value, p2)
	)
end

function IXPNavigationUtils.setMocksForTesting(mocksForTesting)
	v = mocksForTesting or v
end

function IXPNavigationUtils.restoreDefaultsAfterTesting()
	v = IXPService
end

return IXPNavigationUtils