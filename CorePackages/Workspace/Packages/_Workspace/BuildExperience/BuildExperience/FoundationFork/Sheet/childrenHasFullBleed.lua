local foundation = game:GetService("CorePackages").Packages._Index.Foundation.Foundation
local parent = foundation.Parent

local React = require(parent.React)

local FullBleed = require(script.Parent.FullBleed)

local function getElementType(element) -- 1 equivalent call inferred from this helper
	if type(element) ~= "table" then
		return nil
	end
	return element.type
end

local function childrenHasFullBleed(p)
	local flag = false
	React.Children.forEach(p, function(p)
		if getElementType(p) == FullBleed then -- inferred equivalent call
			flag = true
		end
	end)
	return flag
end

return childrenHasFullBleed