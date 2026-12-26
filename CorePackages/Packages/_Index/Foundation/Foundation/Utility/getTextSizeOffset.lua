local Foundation = script:FindFirstAncestor("Foundation")
local textService = require(Foundation.Utility.Wrappers).Services.TextService
local noYield = require(Foundation.Utility.noYield)

local function getTextSizeOffset()
	return noYield(function(value, p)
		value = value or 0
		p = p or Font.fromEnum(Enum.Font.BuilderSans)

		local success, result = pcall(function()
			return textService:GetTextSizeOffsetAsync(value, p)
		end)
		if not success then
			return nil
		end
		return result
	end)
end

return getTextSizeOffset