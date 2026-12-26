local CorePackages = game:GetService("CorePackages")
local UserProfiles = require(CorePackages.Workspace.Packages.UserProfiles)
local UserProfileStore = UserProfiles.Stores.UserProfileStore
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local function usePlayerCombinedName(p: string, p2: string)
	local namesByUserIds = UserProfileStore.get().fetchNamesByUserIds({ p })
	local entry = namesByUserIds(false).data[1]
	return SignalsReact.useSignalBinding(entry.names.getInExperienceCombinedName):map(function(text)
		return if string.len(text) == 0 then p2 else text
	end)
end

return usePlayerCombinedName