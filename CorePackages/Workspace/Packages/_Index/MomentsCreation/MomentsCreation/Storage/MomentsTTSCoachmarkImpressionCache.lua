local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local createCoachmarkImpressionCache = require(parent.MomentsCommon.createCoachmarkImpressionCache)

return createCoachmarkImpressionCache({ coachmarkId = "tts", dismissedValue = -1 })