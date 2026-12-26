local parent = script.Parent
local Foundation = script:FindFirstAncestor("Foundation")
local foundationParent = Foundation.Parent

local React = require(foundationParent.React)
local TagsContext = require(parent.TagsContext)
local getFormattedTags = require(Foundation.Utility.getFormattedTags)

local Types = require(Foundation.Components.Types)

local function useStyleTags(p)
	local formattedTags = getFormattedTags(p)

	local tags = React.useContext(TagsContext)
	React.useLayoutEffect(function()
		if formattedTags ~= nil then
			tags(string.split(formattedTags, " "))
		end
	end, { formattedTags, tags })
	return formattedTags
end

return useStyleTags