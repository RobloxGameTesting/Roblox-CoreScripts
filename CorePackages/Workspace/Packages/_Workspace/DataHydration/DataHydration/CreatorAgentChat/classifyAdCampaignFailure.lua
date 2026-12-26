local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local ErrorCodes = require(script.Parent.Acp.AcpProtocol).ErrorCodes
local store = require(script.Parent.Types.store)
local FFlagBuildAdsFundedNotCreatedError = require(parent.SharedFlags).FFlagBuildAdsFundedNotCreatedError

local dict = {
	[ErrorCodes.InsufficientFunds] = "payment_required",
	[ErrorCodes.Forbidden] = "ineligible",
	[ErrorCodes.MissingThumbnail] = "missing_thumbnail",
}
if FFlagBuildAdsFundedNotCreatedError then
	dict[ErrorCodes.AdCreditFundedNotCreated] = "funded_not_created"
end

local function classifyAdCampaignFailure(p)
	local responseCode = if type(p) == "table" and type(p.responseCode) == "number" then p.responseCode else nil
	local message
	if type(p) == "table" and type(p.errorMessage) == "string" then
		message = p.errorMessage
	else
		message = tostring(p)
	end

	local kind = responseCode ~= nil and dict[responseCode] or "unknown"
	return { kind = kind, code = responseCode, message = message }
end

return classifyAdCampaignFailure