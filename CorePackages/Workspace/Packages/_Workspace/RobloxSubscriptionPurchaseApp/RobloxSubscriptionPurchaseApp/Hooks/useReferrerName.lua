local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local UserProfiles = require(parent.UserProfiles)

local function useReferrerName(p: number?)
	local flag = p ~= nil and p ~= 0

	local namesByUserIds = React.useMemo(function()
		if not flag or not p then
			return nil
		end
		return UserProfiles.Stores.UserProfileStore.get().fetchNamesByUserIds({ tostring(p) })
	end, { flag, p })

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
			return names.getDisplayName(p) or names.getUsername(p) or ""
		end))
	end, { namesByUserIds })

	return SignalsReact.useSignalState(result)
end

return useReferrerName