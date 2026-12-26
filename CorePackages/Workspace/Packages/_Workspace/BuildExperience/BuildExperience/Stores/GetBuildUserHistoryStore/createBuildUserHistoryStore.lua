local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local HttpClient = require(parent.HttpClient)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

local asPromise = HttpClient.asPromise
local getCurrentUserId = LocalUserIdStore.getCurrentUserId

local function isBuildSession(session): boolean -- 1 equivalent call inferred from this helper
	local roblox = session._meta and session._meta._roblox
	return roblox ~= nil and roblox.pinForBuild == true and roblox.universeId ~= nil
end

local function createBuildUserHistoryStore(p)
	local fn = if p ~= nil and p.sessionList ~= nil
		then p.sessionList
		else function(p)
			return CreatorAgentChat.getCreatorAgentChatStore().sessionList(p)
		end

	local sessionScopedSignal, fn2 = createSessionScopedSignal(nil)

	local lastUserId

	local function refresh()
		local currentUserId = getCurrentUserId(false)
		if sessionScopedSignal(false) == false or lastUserId == currentUserId then
			return
		end

		lastUserId = currentUserId

		local function finish(flag: boolean?) -- 3 equivalent calls inferred from this helper
			if lastUserId == currentUserId then
				lastUserId = nil
			end

			if getCurrentUserId(false) == currentUserId then
				fn2(flag)
			end
		end

		asPromise(fn())
			:andThen(function(p)
				local sessions = p.sessions or {}
				for _, session in sessions do
					if isBuildSession(session) then -- inferred equivalent call
						finish(false) -- inferred equivalent call
						return
					end
				end
				finish(true) -- inferred equivalent call
			end)
			:catch(function()
				finish(nil) -- inferred equivalent call
			end)
	end

	return {
		getIsNewBuildUser = sessionScopedSignal,
		refresh = refresh,
	}
end

return createBuildUserHistoryStore