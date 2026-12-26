local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)
local SignalsUtils = require(parent.SignalsUtils)

local FFlagBuildExperiencePromptQueue = require(script.Parent.Parent.FFlagBuildExperiencePromptQueue)
local types = require(script.Parent.Parent.types)

local sessionScopedSignal
local v

local function ensureSignal() -- 3 equivalent calls inferred from this helper
	if sessionScopedSignal == nil or v == nil then
		sessionScopedSignal, v = SignalsUtils.createSessionScopedSignal(function()
			return nil
		end)
	end

	return sessionScopedSignal, v
end

local ServerQueueMode = {}

ServerQueueMode.SUPPORTED_VERSION = 1
ServerQueueMode.SUPPORTED_DISPATCH = "server"

function ServerQueueMode.getUnavailableReason(p)
	local signal = ensureSignal() -- inferred equivalent call
	return signal(p)
end

function ServerQueueMode.markUnavailable(p: string)
	if ServerQueueMode.getUnavailableReason(false) == nil then
		local _, fn = ensureSignal() -- inferred equivalent call
		fn(p)
	end
end

function ServerQueueMode.reset()
	local _, fn = ensureSignal() -- inferred equivalent call
	fn(nil)
end

function ServerQueueMode.isActive(p, p2)
	return FFlagBuildExperiencePromptQueue
		and p ~= nil
		and p.v == 1
		and p.dispatch == "server"
		and ServerQueueMode.getUnavailableReason(p2) == nil
end

return ServerQueueMode