local PioneerUtils = script:FindFirstAncestor("PioneerUtils")
local parent = PioneerUtils.Parent

local ExperienceService = require(parent.ExperienceService).ExperienceService
local PioneerLeaveReason = require(PioneerUtils.PioneerLeaveReason)

local function leaveExperience(p)
	ExperienceService:LeaveExperienceWithReason(p)
end

return leaveExperience