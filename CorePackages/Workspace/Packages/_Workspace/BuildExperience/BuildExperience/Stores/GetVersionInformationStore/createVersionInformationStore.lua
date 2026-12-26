local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

local function createVersionInformationStore()
	local sessionScopedSignal, fn = createSessionScopedSignal(
		function()
			return nil
		end
	)

	local function saveDraft(placeId: number, title: string, description: string)
		fn({
			placeId = placeId,
			title = title,
			description = description,
		})
	end

	local function clearDraft(placeId: number)
		local result = sessionScopedSignal()
		if result ~= nil and result.placeId == placeId then
			fn(nil)
		end
	end

	local function reset()
		fn(nil)
	end

	return {
		getDraft = sessionScopedSignal,
		setDraft = saveDraft,
		clearDraft = clearDraft,
		reset = reset,
	}
end

return createVersionInformationStore