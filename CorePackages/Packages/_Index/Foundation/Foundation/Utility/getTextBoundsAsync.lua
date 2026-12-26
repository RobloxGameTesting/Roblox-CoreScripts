local Foundation = script:FindFirstAncestor("Foundation")

local Types = require(Foundation.Components.Types)
local normalizeFontFace = require(Foundation.Utility.normalizeFontFace)
local TextService = require(Foundation.Utility.Wrappers.Services).TextService

local function getTextBoundsAsync(text: string, value, size: number, width: number?)
	local fontFace = normalizeFontFace(value)
	if typeof(fontFace) ~= "Font" then
		return nil
	end

	local getTextBoundsParams = Instance.new("GetTextBoundsParams")
	getTextBoundsParams.Text = text
	getTextBoundsParams.Font = fontFace
	getTextBoundsParams.Size = size
	getTextBoundsParams.Width = width or math.huge

	local success, result = pcall(function()
		return TextService:GetTextBoundsAsync(getTextBoundsParams)
	end)
	getTextBoundsParams:Destroy()

	return if success then result else nil
end

return getTextBoundsAsync