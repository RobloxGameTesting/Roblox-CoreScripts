local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local AnalyticsService = require(AmpUpsell.Analytics.AnalyticsService)
local sendButtonClickEvent = require(AmpUpsell.Analytics.sendButtonClickEvent)
local AppScreens = require(AmpUpsell.Common.AppScreens)
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local useStyle = UIBlox.Core.Style.useStyle
local LinkButton = UIBlox.App.Button.LinkButton
local DirectionsTile = require(script.Parent.DirectionsTile)
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local QRCodeDisplay = require(parent.QRCodeDisplay)
local DisplayQRCode = QRCodeDisplay.DisplayQRCode
local ECLevels = QRCodeDisplay.ECLevels

local ProgressChecklist = require(script.Parent.ProgressChecklist)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local idvWithQRCodeUpsellStrings = require(AmpUpsell.Common.LocalizationStrings).idvWithQRCodeUpsellStrings

local function IDVWithQRCodeUpsell(props)
	local featureName = props.featureName
	local qrCodeLink = props.qrCodeLink
	local localization = useLocalization(idvWithQRCodeUpsellStrings)
	local style = useStyle()
	local onClose = props.onClose
	local openPrivacyPolicyLink = props.openPrivacyPolicyLink
	local baseSize = style.Font.BaseSize
	local transparency = style.Theme.TextEmphasis.Transparency
	local textSize = baseSize * style.Font.CaptionBody.RelativeSize
	local v = if props.analyticsService then props.analyticsService else AnalyticsService.EventStream
	local udim = UDim2.fromOffset(153, 153)
	local latestStepCompleted = props.latestStepCompleted
	local flag = latestStepCompleted > 0
	local screenSize = useSelector(function(p)
		return p.ScreenSize
	end)

	return React.createElement(PartialPageModal, {
		title = localization.title,
		screenSize = screenSize,
		onCloseClicked = function()
			sendButtonClickEvent(v, AppScreens.IDVWithQRCodeUpsell, featureName, "CloseModal")
			onClose()
		end,
		bottomPadding = 0,
	}, {
		QRCodeViewFrame = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 24),
				PaddingBottom = UDim.new(0, 24),
			}),
			UIListLayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 24),
			}),

			HeaderText = React.createElement(StyledTextLabel, {
				text = if flag then localization.verifyInBrowser else localization.ageVerifyPrompt,
				fontStyle = style.Font.Header2,
				colorStyle = style.Theme.TextEmphasis,
				size = UDim2.new(1, 0, 0, 0),
				lineHeight = 1,
				textTruncate = Enum.TextTruncate.AtEnd,
				textXAlignment = Enum.TextXAlignment.Center,
				textYAlignment = Enum.TextYAlignment.Center,
				automaticSize = Enum.AutomaticSize.XY,
				layoutOrder = 0,
			}),

			DirectionsFrame = if not flag
				then React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 144),
					BackgroundColor3 = style.Theme.BackgroundContrast.Color,
					BackgroundTransparency = 0,
					LayoutOrder = 1,
				}, {
					UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
					UIPadding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, 12),
						PaddingBottom = UDim.new(0, 12),
						PaddingLeft = UDim.new(0, 12),
						PaddingRight = UDim.new(0, 12),
					}),
					UIListLayout = React.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 24),
					}),
					IDDirection = React.createElement(DirectionsTile, {
						imagePath = "icons/menu/document",
						headerText = localization.idDirectionsHeader,
						descriptionText = localization.idDirectionsBody,
						frameHeight = 48,
						layoutOrder = 1,
					}),
					PhoneDirection = React.createElement(DirectionsTile, {
						imagePath = "icons/menu/mobile",
						headerText = localization.phoneDirectionsHeader,
						descriptionText = localization.phoneDirectionsBody,
						frameHeight = 48,
						layoutOrder = 2,
					}),
				})
				else nil,

			Checklist = if flag
				then React.createElement(ProgressChecklist, {
					entryHeight = 18,
					layoutOrder = 1,
					latestStepCompleted = latestStepCompleted,
				})
				else nil,

			BeginText = if not flag
				then React.createElement(StyledTextLabel, {
					text = localization.beginText,
					fontStyle = style.Font.Header1,
					colorStyle = style.Theme.TextEmphasis,
					size = UDim2.new(1, 0, 0, 0),
					lineHeight = 1,
					textTruncate = Enum.TextTruncate.AtEnd,
					textXAlignment = Enum.TextXAlignment.Center,
					textYAlignment = Enum.TextYAlignment.Center,
					automaticSize = Enum.AutomaticSize.XY,
					layoutOrder = 2,
				})
				else nil,

			QRCodeWrapper = React.createElement("Frame", {
				Size = udim,
				BackgroundColor3 = Color3.fromHex("#FFFFFF"),
				BackgroundTransparency = 0,
				LayoutOrder = 3,
			}, {
				QrCode = if qrCodeLink ~= nil
					then React.createElement(DisplayQRCode, {
						ecLevel = ECLevels.EC_LEVEL_1,
						sideLength = 150,
						backgroundTransparency = 1,
						toEncode = qrCodeLink,
					})
					else React.createElement(Loading, { size = IconSize.Medium }),
				UIListLayout = React.createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
				UIPadding = React.createElement("UIPadding", {
					PaddingBottom = UDim.new(0, 4),
					PaddingLeft = UDim.new(0, 4),
					PaddingRight = UDim.new(0, 4),
					PaddingTop = UDim.new(0, 4),
				}),
			}),

			DisclaimerFrame = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 100),
				BackgroundTransparency = 1,
				LayoutOrder = 4,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Top,
				}),
				Disclaimer = if not flag
					then React.createElement("TextLabel", {
						Text = localization.disclaimer,
						FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
						TextSize = textSize,
						TextColor3 = style.Theme.TextDefault.Color,
						TextTransparency = transparency,
						TextXAlignment = Enum.TextXAlignment.Center,
						TextWrapped = true,
						AutomaticSize = Enum.AutomaticSize.XY,
						Size = UDim2.new(1, 0, 0, 24),
						BackgroundTransparency = 1,
						LayoutOrder = 1,
					})
					else nil,

				PrivacyPolicy = if not flag
					then React.createElement(LinkButton, {
						text = localization.privacyLinkText,
						layoutOrder = 2,
						fontStyle = "CaptionBody",
						underlineAlwaysEnabled = true,
						onActivated = function()
							sendButtonClickEvent(
								v,
								AppScreens.IDVWithQRCodeUpsell,
								featureName,
								"OpenPrivacyPolicy"
							)
							openPrivacyPolicyLink()
						end,
					})
					else nil,

				HavingTroubleInfoText = if flag
					then React.createElement(StyledTextLabel, {
						text = localization.havingTroubleInfoText,
						size = UDim2.new(1, 0, 0.5, 0),
						fontStyle = style.Font.CaptionBody,
						colorStyle = style.Theme.TextEmphasis,
						lineHeight = 1,
						textTruncate = Enum.TextTruncate.AtEnd,
						textXAlignment = Enum.TextXAlignment.Center,
						textYAlignment = Enum.TextYAlignment.Center,
						layoutOrder = 1,
					})
					else nil,

				DontCloseWindowDisclaimer = if flag
					then React.createElement(StyledTextLabel, {
						text = localization.dontCloseWindowDisclaimer,
						fontStyle = style.Font.CaptionBody,
						size = UDim2.new(1, 0, 0.5, 0),
						colorStyle = style.Theme.TextEmphasis,
						lineHeight = 1,
						textTruncate = Enum.TextTruncate.AtEnd,
						textXAlignment = Enum.TextXAlignment.Center,
						textYAlignment = Enum.TextYAlignment.Center,
						layoutOrder = 2,
					})
					else nil,
			}),
		}),
	})
end

return IDVWithQRCodeUpsell