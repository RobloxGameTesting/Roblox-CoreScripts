local VPCModalType = require(script.VPCModalType)
local VPCModalPrompt = require(script.Features.VPCModalPrompt.VPCModalPrompt)

return {
	VerifiedParentalConsentDialog = VPCModalPrompt,
	VPCModalType = VPCModalType,
	["jest.config"] = script["jest.config"],
}