local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local getPageMargin = UIBlox.App.Container.getPageMargin
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)
local useIsMeTab = require(ProfilePlatform.Hooks.useIsMeTab)
local Enums = require(ProfilePlatform.Common.Enums)
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab

return function()
	local tokens = if FFlagAXEnableProfileTab then useTokens() else nil
	local isMeTab = if FFlagAXEnableProfileTab then useIsMeTab() else nil

	local isWide
	if FFlagAXEnableProfileTab then
		isWide = useProfileFormFactor().formFactor == Enums.ProfileFormFactor.Wide
	end

	local state, setState = React.useState(24)

	local callback = React.useCallback(function(guiObject)
		local pageMargin = getPageMargin(guiObject.AbsoluteSize.X)
		setState(pageMargin)
	end, {})

	local large
	if FFlagAXEnableProfileTab then
		large = if isWide then tokens.Margin.Large else tokens.Padding.Large
	end

	return if FFlagAXEnableProfileTab and isMeTab then large else state, callback
end