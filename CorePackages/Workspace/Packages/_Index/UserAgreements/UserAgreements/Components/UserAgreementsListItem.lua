local parent = script.Parent.Parent
local parent2 = parent.Parent
local dependencies = require(parent.dependencies)

local TextService = game:GetService("TextService")

local Roact = dependencies.Roact
local RoactRodux = dependencies.RoactRodux
local UIBlox = dependencies.UIBlox
local Foundation = dependencies.Foundation
local Text = Foundation.Text
local Icon = Foundation.Icon
local Enums = Foundation.Enums
local t = dependencies.t

local RobloxAppEnums = dependencies.RobloxAppEnums
local AppPage = RobloxAppEnums.AppPage
local roactServices = dependencies.RoactServices.RoactServices
local appLinking = dependencies.RoactServiceTags.AppLinking
local navigateDown = dependencies.NavigationRodux.Thunks.NavigateDown
local fFlagSignalsNavP3Dispatch = dependencies.SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if fFlagSignalsNavP3Dispatch then require(parent2.RobloxAppNavigation).NavigationCommands else nil

local NotificationType = RobloxAppEnums.NotificationType
local withStyle = UIBlox.Core.Style.withStyle
local ArgCheck = dependencies.ArgCheck
local DEPRECATED_ImageSetLabel = require(script.Parent.DEPRECATED_ImageSetLabel)

local withLocalization = dependencies.Localization.withLocalization

local fFlagEnableModularizedUserAgreementsList = dependencies.SharedFlags.FFlagEnableModularizedUserAgreementsList
local getFFlagVngTOSRevisedEnabled = dependencies.SharedFlags.GetFFlagVngTOSRevisedEnabled
local fFlagKISAUserAgreementsRedesign = dependencies.SharedFlags.FFlagKISAUserAgreementsRedesign
local defineFastFlag = game:DefineFastFlag("TrimLongTitleForTOSEnabled", false)

local roactAppPolicy = dependencies.UniversalAppPolicy.RoactAppPolicy

local FitFrame = dependencies.FitFrame
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel

local defineFastFlag2 = game:DefineFastFlag("FixLocalizationOfStudioTermsForVNGSKU", false)

local defineFastFlag3 = game:DefineFastFlag("FixLocalizationOfMissingAgreementTitles", false)

local v = if defineFastFlag2
	then {
		TermsOfService = "CommonUI.UserAgreements.Popup.Agreement.TermsOfService",
		PrivacyPolicy = "CommonUI.UserAgreements.Popup.Agreement.PrivacyPolicy",
		StudioTermsForVNGSKU = "CommonUI.UserAgreements.Popup.Agreement.StudioTermsForVNGSKU",
	}
	else {
		TermsOfService = "CommonUI.UserAgreements.Popup.Agreement.TermsOfService",
		PrivacyPolicy = "CommonUI.UserAgreements.Popup.Agreement.PrivacyPolicy",
	}

if defineFastFlag3 then
	v.PersonalInformationPolicy = "CommonUI.UserAgreements.Popup.Agreement.PersonalInformationPolicy"

	v.ThirdPartyPersonalInformationPolicy = "CommonUI.UserAgreements.Popup.Agreement.ThirdPartyPersonalInformationPolicy"

	v.TransferPersonalInformationPolicy = "CommonUI.UserAgreements.Popup.Agreement.TransferPersonalInformationPolicy"

	v.OptionalPersonalInformationPolicy = "CommonUI.UserAgreements.Popup.Agreement.OptionalPersonalInformationPolicy"
end

local UserAgreementsListItem = Roact.PureComponent:extend("UserAgreementsListItem")

local function createImageElement(p, p2, image, right: number, theme, useExternalLinkArrow, useChevronArrow)
	if useChevronArrow then
		return Roact.createElement(Icon, {
			name = Enums.IconName.ChevronLargeRight,
			size = Enums.IconSize.Medium,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -right, 0.5, 0),
		})
	end

	if fFlagKISAUserAgreementsRedesign then
		return Roact.createElement(Icon, {
			name =
				if useExternalLinkArrow then Enums.IconName.ArrowUpRightFromSquare else Enums.IconName.ArrowLargeRight,
			size = if useExternalLinkArrow then Enums.IconSize.Small else Enums.IconSize.Medium,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(
				1,
				if useExternalLinkArrow then -math.floor(right * 0.75) else -right,
				0.5,
				0
			),
		})
	end

	return Roact.createElement(p, {
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.new(0, 14 * p2, 0, 14 * p2),
		Position = UDim2.new(1, -right, 0.5, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = image,
		ImageColor3 =
			if fFlagEnableModularizedUserAgreementsList then theme.UIEmphasis.Color else theme.SecondaryDefault.Color,
		ImageTransparency = if fFlagEnableModularizedUserAgreementsList then 0 else theme.SecondaryDefault.Transparency,
	})
end

UserAgreementsListItem.validateProps = t.strictInterface({
	LayoutOrder = t.integer,
	Size = if not getFFlagVngTOSRevisedEnabled() then t.UDim2 else nil,
	agreement = t.strictInterface({
		id = t.string,
		agreementType = t.string,
		clientType = t.string,
		displayUrl = t.string,
		regulationType = t.string,

		agreementBodyText = t.optional(t.string),
	}),
	minHeight = t.optional(t.integer),
	widthOffset = t.optional(t.integer),
	agreementTitleKey = t.optional(t.string),
	margin = t.optional(t.strictInterface({
		top = t.integer,
		right = t.integer,
		bottom = t.integer,
		left = t.integer,
	})),
	navigateDown = t.callback,
	agreementTypeExists = t.optional(t.boolean),

	useExternalBrowserForDisclaimerLinks = t.optional(t.boolean),
	linking = t.optional(t.table),
	hideLink = t.optional(t.boolean),
	checkBoxPresent = t.optional(t.boolean),
	useMutedText = t.optional(t.boolean),
	useExternalLinkArrow = t.optional(t.boolean),
	useChevronArrow = t.optional(t.boolean),
	useBoldTitle = t.optional(t.boolean),
})

UserAgreementsListItem.defaultProps = {
	margin = FitFrame.Rect.square(0),
	agreementTypeExists = false,
}

function openExternalBrowser(linking, displayUrl)
	ArgCheck.isNotNil(linking, "linking")
	ArgCheck.isType(displayUrl, "string", "url")

	linking:openURL(displayUrl)
end

function UserAgreementsListItem:init()
	self.buttonPressed, self.updateButtonPressed = Roact.createBinding(false)

	function self.onButtonInputBegan(_, input)
		if
			input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1
		then
			if self.buttonPressed:getValue() then
				return
			end
			self.updateButtonPressed(true)
		end
	end

	function self.onButtonInputEnded()
		if self.buttonPressed:getValue() then
			self.updateButtonPressed(false)
		end
	end

	function self.showLinkText(): boolean
		if fFlagEnableModularizedUserAgreementsList then
			return not self.props.hideLink and not self.props.agreementTypeExists
		end
		return not self.props.agreementTypeExists
	end
end

function UserAgreementsListItem:renderWithProviders(p, data)
	local layoutOrder = self.props.LayoutOrder
	local size = self.props.Size
	local minHeight = self.props.minHeight or 55
	local widthOffset = self.props.widthOffset or 0
	local margin = self.props.margin
	local agreement = self.props.agreement
	local checkBoxPresent = self.props.checkBoxPresent or false
	local useMutedText = self.props.useMutedText or false
	local useExternalLinkArrow = self.props.useExternalLinkArrow or false
	local useChevronArrow = self.props.useChevronArrow or false
	local useBoldTitle = self.props.useBoldTitle or false

	local font = data.Font
	local theme = data.Theme
	local tokens = data.Tokens

	local xOffset = -(margin.left + margin.right + 14)

	local textSize
	if fFlagEnableModularizedUserAgreementsList and checkBoxPresent then
		textSize = tokens.FontSize.FontSize_350
	else
		textSize = font.BaseSize * font.Header2.RelativeSize
	end
	local lineHeight = 20 / textSize
	local textSize2 = font.BaseSize * font.CaptionHeader.RelativeSize
	local lineHeight2 = 14 / textSize2

	local displayUrl = agreement.displayUrl
	local agreementTitle = p.agreementTitle

	local shortTitle = p.shortTitle

	local yOffset = minHeight

	if getFFlagVngTOSRevisedEnabled() and self.state.titleTextWidth and self.state.titleTextWidth > 100 then
		local y = TextService:GetTextSize(
			agreementTitle,
			textSize,
			font.Body.Font,
			Vector2.new(self.state.titleTextWidth, math.huge)
		).Y + 20

		yOffset = math.max(minHeight, y + margin.top + margin.bottom)
	end

	local v, v2, iconsnavigationpushRight

	if fFlagEnableModularizedUserAgreementsList then
		v = ImageSetLabel
		v2 = 3
		iconsnavigationpushRight = Images["icons/navigation/pushRight"]
	else
		v = DEPRECATED_ImageSetLabel
		v2 = 1
		iconsnavigationpushRight = "LuaApp/icons/navigation/pushRight_small"
	end

	return Roact.createElement("ImageButton", {
		LayoutOrder = layoutOrder,
		Size = if getFFlagVngTOSRevisedEnabled() then UDim2.new(1, widthOffset, 0, yOffset) else size,
		AutoButtonColor = false,
		BackgroundColor3 = data.Theme.BackgroundOnPress.Color,
		BackgroundTransparency = self.buttonPressed:map(function(value)
			return value and data.Theme.BackgroundOnPress.Transparency or 1
		end),
		BorderSizePixel = 0,
		[Roact.Event.InputBegan] = self.onButtonInputBegan,
		[Roact.Event.InputEnded] = self.onButtonInputEnded,
		[Roact.Event.Activated] = function()
			if self.props.useExternalBrowserForDisclaimerLinks then
				openExternalBrowser(self.props.linking, displayUrl)
			else
				local title = agreementTitle
				if defineFastFlag and string.len(agreementTitle) > 30 then
					title = (shortTitle == nil or shortTitle == "") and "Terms" or shortTitle
				end
				self.props.navigateDown({
					name = AppPage.GenericWebPage,
					detail = displayUrl,
					extraProps = {
						title = title,
						notificationType = NotificationType.OPEN_CUSTOM_WEBVIEW,
					},
				})
			end
		end,
	}, {
		Padding = Roact.createElement("UIPadding", {
			PaddingTop = UDim.new(0, margin.top),
			PaddingBottom = UDim.new(0, margin.bottom),
			PaddingLeft = UDim.new(0, margin.left),
			PaddingRight = if fFlagEnableModularizedUserAgreementsList and checkBoxPresent
				then UDim.new(
					0,
					if useExternalLinkArrow then math.floor(margin.right * 2 * 0.75) else margin.right * 2
				)
				else UDim.new(0, 0),
		}),
		TextLayout = Roact.createElement("Frame", {
			Size = UDim2.new(1, xOffset, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			ListLayout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),

			TitleText = if useBoldTitle then Roact.createElement(Text, {
					LayoutOrder = 1,
					tag = "auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
					Size = UDim2.new(if checkBoxPresent then 0.9 else 1, 0, 0, 0),
					BackgroundTransparency = 1,
					Text = agreementTitle,
				})
				elseif fFlagKISAUserAgreementsRedesign then Roact.createElement(Text, {
					LayoutOrder = 1,
					tag = {
						["auto-y text-body-medium text-wrap text-align-x-left content-muted"] = useMutedText,
						["text-body-medium text-wrap text-align-x-left content-emphasis"] = not useMutedText,
					},
					Size = UDim2.new(if checkBoxPresent then 0.9 else 1, 0, 0, 0),
					AutomaticSize = if useMutedText then nil else Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Text = agreementTitle,
				})
				elseif getFFlagVngTOSRevisedEnabled() then Roact.createElement(StyledTextLabel, {
					layoutOrder = 1,
					size = UDim2.new(1, 0, 0, 0),
					text = agreementTitle,
					fontStyle = font.Body,
					colorStyle = theme.TextMuted,
					textXAlignment = Enum.TextXAlignment.Left,
					textYAlignment = Enum.TextYAlignment.Center,
					textTruncate = Enum.TextTruncate.None,
					automaticSize = Enum.AutomaticSize.Y,
					onAbsoluteSizeChange = function(guiObject)
						local absoluteSize = guiObject.AbsoluteSize
						if self.state.titleTextWidth ~= absoluteSize.X then
							self:setState({ titleTextWidth = absoluteSize.X })
						end
					end,
				})
				else Roact.createElement("TextLabel", {
					LayoutOrder = 1,
					Size = UDim2.new(
						if fFlagEnableModularizedUserAgreementsList and checkBoxPresent then 0.9 else 1,
						0,
						0,
						if fFlagEnableModularizedUserAgreementsList then 40 else 20
					),

					Position = UDim2.new(0, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Text = agreementTitle,
					Font = if fFlagEnableModularizedUserAgreementsList then font.Body.Font else font.Header2.Font,
					TextSize = textSize,
					LineHeight = lineHeight,
					TextColor3 = theme.TextMuted.Color,
					TextTransparency = theme.TextMuted.Transparency,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextWrapped = if fFlagEnableModularizedUserAgreementsList then true else false,
					TextYAlignment = Enum.TextYAlignment.Center,
				}),
			LinkText = self.showLinkText() and Roact.createElement("TextLabel", {
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 14),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = displayUrl,
				Font = font.Header2.Font,
				TextSize = textSize2,
				LineHeight = lineHeight2,
				TextColor3 = theme.TextEmphasis.Color,
				TextTransparency = 0.5,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}) or nil,
		}),
		RightImage = createImageElement(
			v,
			v2,
			iconsnavigationpushRight,
			margin.right,
			theme,
			useExternalLinkArrow,
			useChevronArrow
		),
	})
end

function UserAgreementsListItem:render()
	local agreement = self.props.agreement
	local agreementTitleKey = self.props.agreementTitleKey
		or v[agreement.agreementType]
		or "CommonUI.UserAgreements.Popup.DefaultAgreementTitle"

	return withLocalization({
		agreementTitle = agreementTitleKey,
		shortTitle = "CommonUI.UserAgreements.Popup.TitleOnWebview",
	})(function(p)
		return withStyle(function(data)
			return self:renderWithProviders(p, data)
		end)
	end)
end

UserAgreementsListItem = roactAppPolicy.connect(function(p)
	return {
		useExternalBrowserForDisclaimerLinks = p.shouldUseExternalBrowserForDisclaimerLinks(),
	}
end)(UserAgreementsListItem)

UserAgreementsListItem = roactServices.connect({ linking = appLinking })(UserAgreementsListItem)

UserAgreementsListItem = RoactRodux.connect(nil, function(callback)
	return {
		navigateDown = function(p)
			if fFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(p))
			else
				callback(navigateDown(p))
			end
		end,
	}
end)(UserAgreementsListItem)

return UserAgreementsListItem