local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local EditProfileBackground = require(parent.EditProfileBackground)
local GetInspectAvatarHeroStore = require(ProfilePlatform.Stores.GetInspectAvatarHeroStore)

local function useInspectAvatarHeroRegistration(p: string)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(p)
	ref2.current = p

	local callback = React.useCallback(function(scene)
		if ref2.current ~= p then
			return
		end
		ref.current = { userId = p, scene = scene }
		GetInspectAvatarHeroStore(false).setScene(p, scene)
	end, { p })

	React.useEffect(function()
		return function()
			local current = ref.current
			if current and current.userId == p then
				GetInspectAvatarHeroStore(false).clearScene(p, current.scene)
				ref.current = nil
			end
		end
	end, { p })

	return callback
end

return useInspectAvatarHeroRegistration