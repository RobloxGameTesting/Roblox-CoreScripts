local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local CorePackages = game:GetService("CorePackages")
local Constants = require(AbuseReportMenu.Components.Constants)

local UIBlox = require(CorePackages.Packages.UIBlox)

local useStyle = UIBlox.Core.Style.useStyle

function getMenuItemSizings()
	local style = useStyle()

	return {
		ItemPadding = style.Tokens.Size.Size_250,
		DropdownTextSize = style.Tokens.FontSize.FontSize_400,
		FontStyle = Constants.ReportMenuFontStyle,
		ButtonSize = Constants.ReportMenuButtonSizeConsole,
		ButtonInsideVerticalPadding = style.Tokens.Size.Size_100,
	}
end

return getMenuItemSizings