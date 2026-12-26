local parent = script.Parent.Parent
local parent2 = parent.Parent
local config = require(parent2.LuaSocialLibrariesDeps).SocialLibraries.config({})
local getDeepValue = config.Dictionary.getDeepValue

return function(p)
	local keyPath = p.keyPath
	return function(p)
		local deepValue = getDeepValue(p, keyPath .. ".byContactId") or {}
		local result = {}
		for contactId, v in pairs(deepValue) do
			table.insert(result, {
				contactId = contactId,
				contactName = v.contactName,
				headshotThumbnailUrl = v.headshotThumbnailUrl,
				avatarThumbnailUrl = v.avatarThumbnailUrl,
			})
		end

		table.sort(result, function(a, b): boolean
			if a.contactName and b.contactName and a.contactName ~= b.contactName then
				return a.contactName < b.contactName
			end
			return a.contactId < b.contactId
		end)

		return result
	end
end