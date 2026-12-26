local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent

local QRCodeDisplay = require(parent.QRCodeDisplay)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local UserLib = require(parent.UserLib)

local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local LightTheme = UIBlox.App.Style.Themes.LightTheme
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local OpenTypeSupport = UIBlox.Utility.OpenTypeSupport

local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useLocalUserInfo = require(ProfileQRCode.Utils.useLocalUserInfo)
local useStyle = UIBlox.Core.Style.useStyle

local DisplayQRCode = QRCodeDisplay.DisplayQRCode
local getStandardSizeAvatarHeadShotRbxthumb = UserLib.Utils.getStandardSizeAvatarHeadShotRbxthumb

local GetFFlagLuaAppEnableOpenTypeSupport = require(parent.SharedFlags).GetFFlagLuaAppEnableOpenTypeSupport

local component_assetsdropshadow_56_8 = Images["component_assets/dropshadow_56_8"]

local function QRCodeSucceededView(props)
	local localUserId = useLocalUserId()
	local localUserInfo = useLocalUserInfo(localUserId)
	local style = useStyle()

	local standardSizeAvatarHeadShotRbxthumb
	if localUserId then
		standardSizeAvatarHeadShotRbxthumb = getStandardSizeAvatarHeadShotRbxthumb(localUserId)
	end

	return React.createElement("Frame", {
		BorderSizePixel = 0,
		BackgroundTransparency = LightTheme.BackgroundUIDefault.Transparency,
		BackgroundColor3 = LightTheme.BackgroundUIDefault.Color,
		Size = UDim2.new(1, 0, 1, 0),
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, if props.isSmallScreen then props.padding / 2 else props.padding),
			PaddingRight = UDim.new(0, props.padding),
			PaddingBottom = UDim.new(0, if props.isSmallScreen then props.padding / 2 else props.padding),
			PaddingLeft = UDim.new(0, props.padding),
		}),
		QRCodeWrapper = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, props.qrCodeLength, 0, props.qrCodeLength),
			LayoutOrder = 1,
		}, {
			QRCode = React.createElement(DisplayQRCode, {
				toEncode = props.url,
				ecLevel = QRCodeDisplay.ECLevels.EC_LEVEL_4,
				sideLength = props.qrCodeLength,
				pixelColor = LightTheme.UIEmphasis.Color,
				qrCodeRotation = 15,
			}),
			PlayerAvatar = React.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = LightTheme.BackgroundUIDefault.Color,
				BackgroundTransparency = LightTheme.BackgroundUIDefault.Transparency,
				Position = UDim2.fromScale(0.5, 0.5),
				Rotation = 15,
				Size = UDim2.fromOffset(44, 44),
				ZIndex = 3,
			}, {
				Canvas = React.createElement("CanvasGroup", {
					BackgroundColor3 = LightTheme.BackgroundUIDefault.Color,
					BackgroundTransparency = LightTheme.BackgroundUIDefault.Transparency,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					Size = UDim2.fromScale(1, 1),
				}, {
					Avatar = React.createElement("ImageLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = LightTheme.BackgroundUIDefault.Color,
						BackgroundTransparency = LightTheme.BackgroundUIDefault.Transparency,
						BorderSizePixel = 0,
						Image = standardSizeAvatarHeadShotRbxthumb,
						Position = UDim2.fromScale(0.5, 0.5),
						Rotation = -15,
						Size = UDim2.fromOffset(60, 60),
						ZIndex = 2,
					}),
				}),
				UIStroke = React.createElement("UIStroke", {
					Color = LightTheme.BackgroundUIDefault.Color,
					Thickness = 2,
				}),
			}),
			BigShadow = React.createElement(ImageSetLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.new(0, 70, 0, 70),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 2,
				Image = component_assetsdropshadow_56_8,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(28, 28, 29, 29),
				ImageColor3 = style.Theme.DropShadow.Color,
				ImageTransparency = style.Theme.DropShadow.Transparency,
			}),
		}),
		Spacer1 = React.createElement("Frame", {
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 0, 0, 10),
			LayoutOrder = 2,
		}),
		DisplayName = React.createElement(StyledTextLabel, {
			layoutOrder = 3,
			text = localUserInfo.displayName,
			fontStyle = style.Font.SubHeader1,
			lineHeight = 1,
			colorStyle = LightTheme.TextEmphasis,
			automaticSize = Enum.AutomaticSize.Y,
			textTruncate = Enum.TextTruncate.AtEnd,
			textXAlignment = Enum.TextXAlignment.Center,
			textYAlignment = Enum.TextYAlignment.Center,
			fluidSizing = false,
			richText = false,
			size = UDim2.new(1, 0, 0, 0),
		}),
		Username = React.createElement(StyledTextLabel, {
			size = UDim2.new(1, 0, 0, 0),
			layoutOrder = 4,
			text = "@" .. localUserInfo.username or "",
			fontStyle = style.Font.CaptionBody,
			lineHeight = 1,
			automaticSize = Enum.AutomaticSize.Y,
			colorStyle = LightTheme.TextEmphasis,
			textTruncate = Enum.TextTruncate.AtEnd,
			textXAlignment = Enum.TextXAlignment.Center,
			textYAlignment = Enum.TextYAlignment.Center,
			fluidSizing = false,
			richText = false,
			openTypeFeatures =
				if GetFFlagLuaAppEnableOpenTypeSupport() then OpenTypeSupport:getUserNameStylisticAlternative() else nil,
		}),

		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) }),
	})
end

return QRCodeSucceededView