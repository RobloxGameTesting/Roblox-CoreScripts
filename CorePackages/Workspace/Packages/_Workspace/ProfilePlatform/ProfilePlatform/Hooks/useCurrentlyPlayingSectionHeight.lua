local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local FFlagJoinabilityCTAContextCopy = require(parent.SharedFlags).FFlagJoinabilityCTAContextCopy

return function(p)
	local tokens = useTokens()
	if p == nil or p.universeId == nil then
		return 0
	end

	local v = tokens.Size.Size_1000 + 2 * tokens.Padding.Large
	if FFlagJoinabilityCTAContextCopy then
		local joinability = p.joinability
		if joinability == "Joinable" or joinability == "NotJoinable" then
			v += tokens.Typography.BodyMedium.FontSize + tokens.Gap.XSmall
		end
	end
	return v
end