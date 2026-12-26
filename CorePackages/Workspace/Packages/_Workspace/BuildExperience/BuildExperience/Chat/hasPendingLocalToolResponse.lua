local BuildExperience = script:FindFirstAncestor("BuildExperience")

local FFlagBuildExperienceManageDevProduct = require(BuildExperience.Flags.FFlagBuildExperienceManageDevProduct)

local chatTypes = require(script.Parent.chatTypes)

local function hasPendingLocalToolResponse(data): boolean
	for k in data.askUserByToolCallId do
		if not data.submittedToolCallIds[k] then
			return true
		end
	end
	for k in data.planByToolCallId do
		if not data.submittedToolCallIds[k] then
			return true
		end
	end
	if FFlagBuildExperienceManageDevProduct then
		for k in data.devProductByToolCallId do
			if not data.submittedToolCallIds[k] then
				return true
			end
		end
	end
	return false
end

return hasPendingLocalToolResponse