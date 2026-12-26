local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local parent = GenericChallenges.Parent

local HttpService = game:GetService("HttpService")

local base64 = require(parent.AuthCommon).Utils.Base64

local ChallengeMetadata = require(GenericChallenges.Types.ChallengeMetadata)

local function decodeChallengeMetadata(path: string?)
	if path == nil or path == "" then
		return nil
	end

	local success, result = pcall(function()
		return HttpService:JSONDecode(base64.Decode(path))
	end)
	if not success or typeof(result) ~= "table" then
		return nil
	end
	return result
end

return decodeChallengeMetadata