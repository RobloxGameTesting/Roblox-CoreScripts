local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local WidgetListBreakPointEnum = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListBreakPointEnum)
local WidgetListBreakPointThresholds = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListBreakPointThresholds)

local function getBreakpointFromRowWidth(p: number?, value: number?)
	local v = value or 1

	if not p then
		return WidgetListBreakPointEnum.Default
	elseif p <= WidgetListBreakPointThresholds.XSmall * v then
		return WidgetListBreakPointEnum.XSmall
	elseif p <= WidgetListBreakPointThresholds.Small * v then
		return WidgetListBreakPointEnum.Small
	elseif p <= WidgetListBreakPointThresholds.Medium * v then
		return WidgetListBreakPointEnum.Medium
	elseif p <= WidgetListBreakPointThresholds.Large * v then
		return WidgetListBreakPointEnum.Large
	elseif p <= WidgetListBreakPointThresholds.XLarge * v then
		return WidgetListBreakPointEnum.XLarge
	end
	return WidgetListBreakPointEnum.X2Large
end

return getBreakpointFromRowWidth