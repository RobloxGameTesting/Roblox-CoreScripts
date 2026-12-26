local faceExpressionAttributes = require(script.Parent.faceExpressionAttributes)

local PREFIX = faceExpressionAttributes.PREFIX
local PROPERTIES = faceExpressionAttributes.PROPERTIES

local function restoreFaceControls(faceControls)
	for _, property in PROPERTIES do
		local attribute = faceControls:GetAttribute(PREFIX .. property)

		if typeof(attribute) == "number" and attribute == attribute and math.abs(attribute) ~= math.huge then
			local clampedAttribute = math.clamp(attribute, 0, 1)

			pcall(function()
				faceControls[property] = clampedAttribute
			end)
		end
	end
end

local function restoreFaceExpressions(instance)
	for _, faceControls in instance:GetDescendants() do
		if faceControls:IsA("FaceControls") then
			restoreFaceControls(faceControls)
		end
	end
end

return restoreFaceExpressions