local TextService = game:GetService("TextService")

local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local Foundation = require(parent2.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local Logger = require(parent.Logger)
local GetLegacyFont = require(script.Parent.GetLegacyFont)

local vector2 = Vector2.new(2, 2)

local function getTextSize(text: string, size: number, p, vector: Vector2, richText: boolean?)
	local success, result, v = pcall(function()
		if not richText then
			local legacyFont, v = GetLegacyFont(p)
			if legacyFont == nil then
				return nil, v
			end
			local isCartoon = v and legacyFont == Enum.Font.Cartoon

			local x = vector.X
			if not (x > 0 and x < math.huge) then
				x = math.huge
			elseif isCartoon then
				x /= 1.01
			end

			local vector2 = Vector2.new(x, math.huge)
			return TextService:GetTextSize(text, size, legacyFont, vector2), isCartoon
		end

		local getTextBoundsParams = Instance.new("GetTextBoundsParams")
		getTextBoundsParams.Font = normalizeFontFace(p)
		getTextBoundsParams.Size = size
		getTextBoundsParams.Text = text
		getTextBoundsParams.Width = vector.X
		getTextBoundsParams.RichText = richText or false

		return TextService:GetTextBoundsAsync(getTextBoundsParams), false
	end)
	if success and result then
		local vector2_2 = Vector2.new(result.X, math.min(result.Y, vector.Y))
		if v then
			local x = math.ceil(vector2_2.X * 1.01)
			if vector.X > 0 and vector.X < math.huge then
				x = math.min(x, vector.X)
			end
			vector2_2 = Vector2.new(x, vector2_2.Y)
		end

		return vector2_2 + vector2
	elseif success then
		Logger:warning("Font cannot be measured, falling back to frame size")
		return vector
	end
	Logger:warning(`Text measurement failed, falling back to frame size. Error: {result}`)
	return vector
end

return getTextSize