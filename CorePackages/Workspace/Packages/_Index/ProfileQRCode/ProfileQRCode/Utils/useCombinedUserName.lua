local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local UserProfiles = require(parent.UserProfiles)

local userProfileStore = UserProfiles.Stores.UserProfileStore.get()

return function(kind: string)
	local result = React.useMemo(function()
		if kind == "" then
			return function(): string
				return ""
			end
		end

		return Signals.createComputed(function(p)
			local result = userProfileStore.fetchNamesByUserIds({ kind })(p)
			local v = result and result.data and result.data[1]
			local names = v and v.names
			return names and names.getCombinedName(p) or ""
		end)
	end, { kind })

	return SignalsReact.useSignalState(result) or ""
end