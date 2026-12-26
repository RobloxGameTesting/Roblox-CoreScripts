local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local UserProfiles = require(parent.UserProfiles)

local function useUserNameFromUserId(p: number?)
	local v = p and p ~= 0

	local namesByUserIds = React.useMemo(function()
		if not v or not p then
			return nil
		end
		return UserProfiles.Stores.UserProfileStore.get().fetchNamesByUserIds({ tostring(p) })
	end, { v, p })

	local result = React.useMemo(function()
		if not namesByUserIds then
			return function(_)
				return nil
			end
		end
		return (Signals.createComputed(function(p)
			local result = namesByUserIds(p)
			if not result or result.status ~= "success" or not result.data or #result.data == 0 then
				return nil
			end
			local entry = result.data[1]
			local names = entry and entry.names
			if not names then
				return nil
			end
			return names.getDisplayName(false) or names.getUsername(false) or ""
		end))
	end, { namesByUserIds })

	return SignalsReact.useSignalState(result)
end

return useUserNameFromUserId