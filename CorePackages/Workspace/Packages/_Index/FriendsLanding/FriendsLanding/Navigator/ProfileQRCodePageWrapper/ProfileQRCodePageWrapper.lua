local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)
local Roact = dependencies.Roact
local React = dependencies.React
local llama = dependencies.llama
local ProfileQRCode = dependencies.ProfileQRCode
local SocialLuaAnalytics = dependencies.SocialLuaAnalytics
local Contexts = SocialLuaAnalytics.Analytics.Enums.Contexts
local FriendsLandingContext = require(FriendsLanding.FriendsLandingContext)

local FFlagProfileQRCodeGamepadBackFix = ProfileQRCode.FFlagProfileQRCodeGamepadBackFix

return function(p)
	local context = FriendsLandingContext.useContext()

	local v = if FFlagProfileQRCodeGamepadBackFix
		then React.useCallback(function()
			p.navigation.goBack()
		end, { p.navigation })
		else nil

	return Roact.createElement(
		ProfileQRCode.ProfileQRCodeEntryPoint,
		llama.Dictionary.join(p, {
			onClose = if FFlagProfileQRCodeGamepadBackFix
				then v
				else function()
					p.navigation.goBack()
				end,
			source = Contexts.AddFriends,
			robloxEventReceiver = context.robloxEventReceiver,
		})
	)
end