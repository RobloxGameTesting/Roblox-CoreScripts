local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local formatNumber = require(parent.Utility.formatNumber)
local LocalizationService = game:GetService("LocalizationService")
local Foundation = require(parent2.Foundation)
local Enums = Foundation.Enums
local getIconRichText = Foundation.Utility.getIconRichText

function useRobuxText(value: number?)
	local text = React.useMemo(function(): string
		local formattedNumber = formatNumber(LocalizationService.RobloxLocaleId, value or 0)
		return `{getIconRichText(Enums.IconName.Robux)} {formattedNumber}`
	end, { value, LocalizationService.RobloxLocaleId })
	return text
end

return useRobuxText