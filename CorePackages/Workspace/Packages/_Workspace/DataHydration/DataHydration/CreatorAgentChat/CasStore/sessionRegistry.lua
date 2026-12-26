local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local SignalsUtils = require(parent.SignalsUtils)
local FFlagDataHydrationAccountReset = require(parent.SharedFlags).FFlagDataHydrationAccountReset
local FFlagBuildExperienceGameListLiveHeader = require(script.Parent.Parent.FFlagBuildExperienceGameListLiveHeader)

local createChatSession = require(script.Parent.Parent.createChatSession)

local enabled = FFlagDataHydrationAccountReset and require(script.Parent.Parent.experimentOverride).isEnabled()
local sessionDeps = require(script.Parent.Parent.ChatSession.sessionDeps)
local types = require(script.Parent.Parent.types)

local function createAccountRegistry(data)
	local dict = {}
	local dict2 = {}
	local dict3 = {}

	local function registerCasSession(key, value: string?)
		if typeof(value) ~= "string" or value == "" then
			return
		end
		local entry = dict3[key]
		if entry ~= nil and entry ~= value and dict2[entry] == key then
			dict2[entry] = nil
		end
		local entry2 = dict2[value]
		if entry2 ~= nil and entry2 ~= key then
			dict3[entry2] = nil
		end
		dict2[value] = key
		dict3[key] = value
		if FFlagBuildExperienceGameListLiveHeader and data.onCasSessionRegistered ~= nil then
			data.onCasSessionRegistered()
		end
	end

	local function projectKey(universeId: number?, placeId: number?, value: string?): string -- 3 equivalent calls inferred from this helper
		if typeof(value) == "string" and value ~= "" and (enabled or universeId == nil or placeId == nil) then
			return `session:{value}`
		end
		if universeId == nil or placeId == nil then
			return "anonymous"
		end
		return `{universeId}:{placeId}`
	end

	local function getSessionForProject(universeId: number?, placeId: number?, casSessionId: string?)
		local key = projectKey(universeId, placeId, casSessionId) -- inferred equivalent call
		if typeof(casSessionId) == "string" and casSessionId ~= "" then
			local entry = dict2[casSessionId]
			if entry ~= nil and entry.getCasSessionId() == casSessionId then
				entry.universeId = universeId or entry.universeId
				entry.placeId = placeId or entry.placeId
				dict[key] = entry
				if enabled and universeId ~= nil and placeId ~= nil then
					dict[projectKey(universeId, placeId)] = entry -- inferred equivalent call
				end
				return entry
			end
		end

		local entry = dict[key]
		if entry ~= nil then
			if typeof(casSessionId) ~= "string" or casSessionId == "" then
				return entry
			end
			entry.setCasSessionId(casSessionId)
			registerCasSession(entry, casSessionId)
			return entry
		end
		local v
		local chatSession = createChatSession({
			initialize = data.initialize,
			sessionNew = data.sessionNew,
			sessionLoad = data.sessionLoad,
			sessionPrompt = data.sessionPrompt,
			ingestSessionHistory = data.ingestSessionHistory,
			submitToolResult = data.submitToolResult,
			getActiveTurnHandle = data.getActiveTurnHandle,
			onCasSessionIdChanged = function(value)
				if v ~= nil then
					registerCasSession(v, value)
				end
			end,
		}, universeId, placeId, casSessionId)
		v = chatSession
		dict[key] = chatSession
		if enabled and universeId ~= nil and placeId ~= nil then
			dict[projectKey(universeId, placeId)] = chatSession -- inferred equivalent call
		end
		registerCasSession(chatSession, casSessionId)
		return chatSession
	end

	return {
		getSessionForProject = getSessionForProject,
		registerCasSession = registerCasSession,
		getSessionByCasSessionId = function(key: string)
			local entry = dict2[key]
			if entry ~= nil and entry.getCasSessionId() ~= key then
				dict2[key] = nil
				return nil
			end
			return entry
		end,
	}
end

local function createSessionRegistry(data)
	if not FFlagDataHydrationAccountReset then
		return createAccountRegistry(data)
	end
	local sessionScopedSignal = SignalsUtils.createSessionScopedSignal(function()
		return createAccountRegistry(data)
	end)
	return {
		getSessionForProject = function(p, p2, p3)
			return sessionScopedSignal(false).getSessionForProject(p, p2, p3)
		end,
		registerCasSession = function(a, b)
			sessionScopedSignal(false).registerCasSession(a, b)
		end,
		getSessionByCasSessionId = function(p)
			return sessionScopedSignal(false).getSessionByCasSessionId(p)
		end,
	}
end

return { createSessionRegistry = createSessionRegistry }