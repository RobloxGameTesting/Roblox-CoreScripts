local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local ProfileCtaService = require(parent.ProfileCtaService)
local Types = require(UserList.Common.Types)

local ProfileCTAService = ProfileCtaService.ProfileCTAService
local useSignalState = SignalsReact.useSignalState

local function useProfileCta(p: string)
	local profileCTA = React.useMemo(function()
		return ProfileCTAService.getProfileCTA(p)
	end, { p })

	local signalState = useSignalState(profileCTA.data)
	local signalState2 = useSignalState(profileCTA.status)

	return signalState, signalState2
end

return useProfileCta