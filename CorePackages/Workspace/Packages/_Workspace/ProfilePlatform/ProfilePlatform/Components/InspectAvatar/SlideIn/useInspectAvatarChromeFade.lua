local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local useSignalState = require(parent.SignalsReact).useSignalState
local GetInspectAvatarHeroStore = require(ProfilePlatform.Stores.GetInspectAvatarHeroStore)

local function useInspectAvatarChromeFade(key: string)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return GetInspectAvatarHeroStore(p).getChromeFades(p)[key]
		end)
	end, { key })
	return useSignalState(computed)
end

return useInspectAvatarChromeFade