local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)

local chatTypes = require(BuildExperience.Chat.chatTypes)

local function resolveUniverseIdFromSessionLoad(result) -- 1 equivalent call inferred from this helper
	if result == nil then
		return nil
	end
	local meta = result._meta
	local roblox = if meta ~= nil then meta._roblox else nil
	local universeId = if roblox ~= nil then roblox.universeId else nil
	if typeof(universeId) == "number" and universeId ~= 0 then
		return universeId
	end
	return nil
end

local function gameIconForUniverseId(universeId: number): string -- 1 equivalent call inferred from this helper
	return string.format("rbxthumb://type=GameIcon&id=%d&w=150&h=150", universeId)
end

local function makeTarget(value: number?, sessionId: string?, data, fallbackExperienceName: string) -- 1 equivalent call inferred from this helper
	local universeId = value or 0
	return {
		universeId = universeId,
		placeId = if data ~= nil then data.rootPlaceId else nil,
		sessionId = sessionId,
		experienceName = if data ~= nil and data.name ~= "" then data.name else fallbackExperienceName,
		gameIcon = if universeId ~= 0 then gameIconForUniverseId(universeId) else nil, -- inferred equivalent call
	}
end

local function resumeBuildChat(data)
	local sessionId = data.sessionId
	local flag = typeof(sessionId) == "string" and sessionId ~= ""
	local flag2 = data.universeId ~= nil and data.universeId ~= 0
	if not flag2 and not flag then
		return nil
	end
	local fallbackExperienceName = data.fallbackExperienceName

	local sessionLoad
	if not flag2 and flag then
		sessionLoad = (data.creatorAgentChatStore or CreatorAgentChat.getCreatorAgentChatStore()).sessionLoad(sessionId)
	end

	local configurationStore = data.configurationStore
	local function getConfigurationStore() -- 1 equivalent call inferred from this helper
		local configurationStore2 = configurationStore or UniverseConfiguration.getUniverseConfigurationStore()
		configurationStore = configurationStore2
		return configurationStore2
	end

	local done = false

	return Signals.createEffect(function(p)
		if done then
			return
		end

		local v

		if flag2 then
			v = data.universeId
		elseif sessionLoad ~= nil then
			local state = sessionLoad.state(p)
			if state.status == "pending" then
				return
			end
			v = if state.status == "succeeded" then resolveUniverseIdFromSessionLoad(state.result) else nil -- inferred equivalent call
		else
			v = nil
		end

		if v == nil then
			done = true
			data.onOpenChat(makeTarget(nil, sessionId, nil, fallbackExperienceName)) -- inferred equivalent call
			return
		end

		local fetchSummary = getConfigurationStore().getAndFetchSummary(v) -- inferred equivalent call
		if fetchSummary.status(p) == "NotReady" then
			return
		end
		done = true
		data.onOpenChat(makeTarget(v, sessionId, fetchSummary.data(p), fallbackExperienceName))
	end)
end

return resumeBuildChat