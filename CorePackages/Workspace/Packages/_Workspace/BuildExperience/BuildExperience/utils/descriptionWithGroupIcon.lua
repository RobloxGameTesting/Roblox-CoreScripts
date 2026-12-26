local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)

local escapeRichText = require(BuildExperience.utils.escapeRichText)

local IconName = Foundation.Enums.IconName
local getIconRichText = Foundation.Utility.getIconRichText

local iconRichText = getIconRichText(IconName.TwoPeople)

local function descriptionWithGroupIcon(p: string?, flag: boolean?, p2: string?)
	if not flag then
		return p
	end

	local v = p or (if p2 ~= nil then escapeRichText(p2) else nil)
	if v ~= nil then
		return `{iconRichText} {v}`
	end
	return iconRichText
end

return descriptionWithGroupIcon