local DsaIllegalContentReporting = script:FindFirstAncestor("DsaIllegalContentReporting")

local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local Constants = require(DsaIllegalContentReporting.Utility.Constants)

local parent = DsaIllegalContentReporting.Parent
local UIBlox = require(parent.UIBlox)
local React = require(parent.React)
local StyleProviderWithDefaultTheme = require(parent.Style).StyleProviderWithDefaultTheme
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput
local isInExperienceUIVREnabled = require(parent.SharedExperimentDefinition).isInExperienceUIVREnabled
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local LinkButton = UIBlox.App.Button.LinkButton
local useStyle = UIBlox.Core.Style.useStyle

local _ = { OPEN_CUSTOM_WEBVIEW = 20 }

function DSAReportLink()
	local style = useStyle()
	local isDirectional = usePreferredInput() == Responsive.Input.Directional
	local isSpatial = false
	if isInExperienceUIVREnabled then
		isSpatial = Responsive.useIsSpatial()
	end

	local v = isDirectional or (if isInExperienceUIVREnabled then isSpatial else false)
	local localization = useLocalization({
		reportLinkText = "Feature.ReportAbuse.DSAIllegal.ReportLink",
		readonlyLinkText = "Feature.DynamicUI.Translation.Reporting.IllegalContentEUBody",
	})

	local link = if v
		then React.createElement(StyledTextLabel, {
			layoutOrder = 2,
			size = UDim2.new(0, 500, 0, 60),
			lineHeight = 1,
			text = localization.readonlyLinkText,
			textXAlignment = Enum.TextXAlignment.Center,
			textYAlignment = Enum.TextYAlignment.Center,
			fontStyle = style.Font.Body,
			colorStyle = style.Theme.TextEmphasis,
			fluidSizing = true,
			richText = false,
		})
		else React.createElement(LinkButton, {
			fontStyle = isDirectional and "CaptionBody" or "Footer",
			size = UDim2.new(0, 100, 0, 20),
			text = localization.reportLinkText,
			layoutOrder = 2,
			onActivated = function()
				local json = HttpService:JSONEncode({
					title = Constants.HELP_PAGE_TITLE,
					presentationStyle = nil,
					visible = true,
					url = Constants.DSA_REPORT_LINK,
				})

				GuiService:BroadcastNotification(json, 20)
			end,
		})

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, {
		Layout = React.createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Padding = React.createElement("UIPadding", { PaddingTop = UDim.new(0, 16) }),
		Divider = React.createElement("Frame", {
			BackgroundColor3 = style.Theme.Divider.Color,
			BackgroundTransparency = style.Theme.Divider.Transparency,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			AnchorPoint = Vector2.new(0, 1),
			LayoutOrder = 0,
		}),
		Link = link,
	})
end

function WrapperContainer()
	return React.createElement(
		StyleProviderWithDefaultTheme,
		{ withDarkTheme = true },
		{
			Button = React.createElement(DSAReportLink),
		}
	)
end

return WrapperContainer