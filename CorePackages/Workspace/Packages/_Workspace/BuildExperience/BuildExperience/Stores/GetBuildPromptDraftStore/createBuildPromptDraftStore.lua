local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local chatTypes = require(BuildExperience.Chat.chatTypes)

local function targetsMatch(p, universeId: number?, sessionId: string?): boolean -- 1 equivalent call inferred from this helper
	if p.universeId ~= universeId then
		return false
	end
	return p.sessionId == nil or p.sessionId == sessionId
end

local function createBuildPromptDraftStore()
	local signal, fn = Signals.createSignal(nil)

	local function queueDraft(p)
		fn(p)
	end

	local function consumeDraft(universeId: number?, sessionId: string?)
		local result = signal()
		if result == nil or not targetsMatch(result, universeId, sessionId) then -- inferred equivalent call
			return nil
		end
		fn(nil)
		return result.text
	end

	local function reset()
		fn(nil)
	end

	return {
		getPendingDraft = signal,
		queueDraft = queueDraft,
		consumeDraft = consumeDraft,
		reset = reset,
	}
end

return createBuildPromptDraftStore