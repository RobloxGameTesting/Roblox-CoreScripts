local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local SharedFlags = require(parent.SharedFlags)
local GetFFlagEdpPlayerFeedbackEnabled = SharedFlags.GetFFlagEdpPlayerFeedbackEnabled

local UserVoteFeedbackMetadataStoreTypes = require(script.Parent.UserVoteFeedbackMetadataStoreTypes)

local function calculateDerivedField(kind: string, p, _): boolean?
	if kind == "isHidden" then
		if GetFFlagEdpPlayerFeedbackEnabled() and p and p.canSubmitReview then
			return false
		end
		return true
	end

	return nil
end

return { calculateDerivedField = calculateDerivedField }