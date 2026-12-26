local CollectionService = game:GetService("CollectionService")

local Package = script.Parent.Parent
local Analytics = require(Package.Analytics)

local Types = require(Package.util.Types)

local function validateTags(descendant, p)
	local descendants = descendant:GetDescendants()
	table.insert(descendants, descendant)

	local descendants2 = {}
	for _, descendant2 in ipairs(descendants) do
		if #CollectionService:GetTags(descendant2) > 0 then
			table.insert(descendants2, descendant2)
		end
	end

	if #descendants2 > 0 then
		Analytics.reportFailure(Analytics.ErrorType.validateTags, nil, p)

		return false, {}
	end

	return true
end

return validateTags