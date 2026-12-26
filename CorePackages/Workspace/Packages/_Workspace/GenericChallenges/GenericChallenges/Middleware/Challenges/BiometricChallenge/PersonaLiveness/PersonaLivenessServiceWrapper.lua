local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local parent = GenericChallenges.Parent

local Promise = require(parent.Promise)

local facialAgeEstimationServiceAvailable = game:GetEngineFeature("FacialAgeEstimationServiceAvailable")

local FacialAgeEstimationService =
	if facialAgeEstimationServiceAvailable then game:GetService("FacialAgeEstimationService") else nil

local PersonaLivenessServiceWrapper = {}

function PersonaLivenessServiceWrapper.isAvailable()
	return facialAgeEstimationServiceAvailable and FacialAgeEstimationService:IsAvailable()
end
function PersonaLivenessServiceWrapper.startFlow(inquiryId: string, sessionToken: string?)
	return Promise.new(function(resolve, reject)
		local success, result = pcall(function()
			return FacialAgeEstimationService:InquiryAsync({
				inquiryId = inquiryId,
				sessionToken = sessionToken,
			})
		end)

		if not success then
			reject(result)
			return
		end

		local resultType = result.resultType

		if resultType == Enum.FacialAgeEstimationResultType.Complete then
			resolve(inquiryId)
		elseif
			resultType == Enum.FacialAgeEstimationResultType.Cancel
			or resultType == Enum.FacialAgeEstimationResultType.Error
		then
			reject({ resultType = resultType })
		end
	end)
end

return PersonaLivenessServiceWrapper