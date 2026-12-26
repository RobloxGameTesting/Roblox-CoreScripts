local ContactImporter = script:FindFirstAncestor("ContactImporter")
local dependencies = require(ContactImporter.dependencies)
local Dash = dependencies.Dash
local LocalTypes = require(ContactImporter.Common.LocalTypes)
local SocialLibraries = dependencies.SocialLibraries
local getDeepValue = SocialLibraries.Dictionary.getDeepValue

return function(a, b)
	local deepValue = getDeepValue(b or {}, "hasSentRequest") or {}

	return Dash.map(a or {}, function(p)
		return Dash.join(p, {
			hasSentRequest = deepValue[p.contactId],
			isMatchedContact = true,
		})
	end)
end