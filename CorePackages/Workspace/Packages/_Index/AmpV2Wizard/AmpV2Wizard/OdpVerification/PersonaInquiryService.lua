local facialAgeEstimationServiceAvailable = game:GetEngineFeature("FacialAgeEstimationServiceAvailable")

local FacialAgeEstimationService =
	if facialAgeEstimationServiceAvailable then game:GetService("FacialAgeEstimationService") else nil

local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local Promise = require(parent.Promise)
local FFlagAmpV2WizardVerificationDiagnostics = require(AmpV2Wizard.FFlagAmpV2WizardVerificationDiagnostics)

local PersonaInquiryService = {}

function PersonaInquiryService.isAvailable()
	return facialAgeEstimationServiceAvailable and FacialAgeEstimationService:IsAvailable()
end

function PersonaInquiryService.startInquiry(inquiryId: string)
	return Promise.new(function(resolve, reject)
		local success, result = pcall(function()
			return FacialAgeEstimationService:InquiryAsync({ inquiryId = inquiryId })
		end)

		if not success then
			reject(result)
			return
		end

		if FFlagAmpV2WizardVerificationDiagnostics then
			resolve({ resultType = result.resultType, debugMessage = result.debugMessage })
		else
			resolve(result.resultType)
		end
	end)
end

return PersonaInquiryService