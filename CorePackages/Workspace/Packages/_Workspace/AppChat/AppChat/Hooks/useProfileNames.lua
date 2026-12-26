local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local DataStatus = DataHydration.DataStatus
local getAndFetchUserNames = DataHydration.UserProfile.getAndFetchUserNames
local getAndFetchUserNamesByUserIds = DataHydration.UserProfile.getAndFetchUserNamesByUserIds
local useSignalState = SignalsReact.useSignalState

local FFlagHomeFriendNamesUseUserProfileHydration = require(parent.SharedFlags).FFlagHomeFriendNamesUseUserProfileHydration

local v = {
	status = DataStatus.Ready,
	namesByUserId = {},
}

local function nonEmpty(kind: string?): string? -- 2 equivalent calls inferred from this helper
	return if kind ~= "" then kind else nil
end

local function useProfileNames(p)
	local text = table.concat(
		Cryo.List.filter(p, function(p)
			return tonumber(p) ~= nil
		end),
		","
	)

	local result = React.useMemo(function()
		if FFlagHomeFriendNamesUseUserProfileHydration then
			return getAndFetchUserNamesByUserIds(string.split(text, ","))
		end

		if text == "" then
			return Signals.createComputed(function()
				return v
			end)
		end

		local fetchUserNames = {}
		for _, v2 in string.split(text, ",") do
			fetchUserNames[v2] = getAndFetchUserNames(v2)
		end

		return Signals.createComputed(function(p)
			local status = DataStatus.Ready
			local namesByUserId = {}
			for k, fetchUserName in fetchUserNames do
				local status2 = fetchUserName.status(p)
				if status2 == DataStatus.NotReady then
					status = DataStatus.NotReady
				elseif status2 == DataStatus.Failed and status == DataStatus.Ready then
					status = DataStatus.Failed
				end

				local names = fetchUserName.names(p)
				if names then
					namesByUserId[k] = {
						combinedName = nonEmpty(names.combinedName), -- inferred equivalent call
						username = nonEmpty(names.username), -- inferred equivalent call
					}
				end
			end
			return {
				status = status,
				namesByUserId = namesByUserId,
			}
		end)
	end, { text })

	return useSignalState(result)
end

return useProfileNames