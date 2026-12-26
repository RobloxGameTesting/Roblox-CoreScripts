local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useSignalBinding = SignalsReact.useSignalBinding
local UserProfiles = require(parent.UserProfiles)
local React = require(parent.React)
local types = require(AppChat.types)
local useFoundationPresence = require(script.Parent.useFoundationPresence)

local function createUserProfileNameGetter(namesByUserIds, computed, callback) -- 3 equivalent calls inferred from this helper
	return Signals.createComputed(function(p)
		if computed(p) then
			return ""
		end
		local result = namesByUserIds(p)
		if not result.data or #result.data == 0 then
			return ""
		end
		local names = result.data[1].names
		return callback(names) or ""
	end)
end

local function useUserData(kind: string)
	local userProfileStore = UserProfiles.Stores.UserProfileStore.get()
	local namesByUserIds = if kind and kind ~= "" then userProfileStore.fetchNamesByUserIds({ kind }) else nil
	local computed = Signals.createComputed(function(p): boolean
		if not namesByUserIds then
			return true
		end
		local result = namesByUserIds(p)
		return result.status ~= "success"
	end)
	local isLoading = useSignalBinding(computed)

	local userProfileNameGetter = createUserProfileNameGetter(namesByUserIds, computed, function(p) -- inferred equivalent call
		local displayName = p.getDisplayName(false)
		local username = p.getUsername(false)
		return displayName or username
	end)
	local displayName = useSignalBinding(userProfileNameGetter)

	local userProfileNameGetter2 = createUserProfileNameGetter(namesByUserIds, computed, function(p) -- inferred equivalent call
		return p.getUsername(false)
	end)
	local username = useSignalBinding(userProfileNameGetter2)

	local userProfileNameGetter3 = createUserProfileNameGetter(namesByUserIds, computed, function(p) -- inferred equivalent call
		return p.getCombinedName(false)
	end)
	local combinedName = useSignalBinding(userProfileNameGetter3)

	local foundationPresence = useFoundationPresence(kind)

	return React.useMemo(
		function()
			return {
				isLoading = isLoading,
				id = tonumber(kind) or -1,
				displayName = displayName,
				combinedName = combinedName,
				username = username,
				presenceText = foundationPresence.presenceText,
				presence = foundationPresence.presence,
			}
		end,
		{
			kind,
			foundationPresence,
		}
	)
end

return useUserData