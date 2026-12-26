local ProfileShareLinks = script:FindFirstAncestor("ProfileShareLinks")
local parent = ProfileShareLinks.Parent
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local Networking = require(ProfileShareLinks.Networking.Networking)

return function()
	local dispatch = useDispatch()

	local callback = React.useCallback(function()
		return dispatch(Networking.ShareLinksNetworking.GetOrGenerateLink.API({
			linkType = "Profile",
		})):catch(
			function() end
		)
	end, { dispatch })

	return callback
end